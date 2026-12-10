
import { createClient, type SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "../../database.types.ts";
import { JWT } from "google-auth-library";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-operation-notification-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  const jsonResponse = (data: unknown, status = 200) =>
    new Response(JSON.stringify(data), {
      status,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    });

  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  let admin: SupabaseClient<Database> | null = null;
  let eventId: string | null = null;

  try {
    // 1. Проверяем секретный заголовок
    const expectedSecret = Deno.env.get(
      "OPERATION_NOTIFICATION_SECRET",
    );

    const receivedSecret = req.headers.get(
      "x-operation-notification-secret",
    );

    if (!expectedSecret || receivedSecret !== expectedSecret) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    // 2. Получаем ID события
    const payload = await req.json();
    eventId = payload.event_id;

    if (
      typeof eventId !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
        .test(eventId)
    ) {
      return jsonResponse({ error: "Invalid event ID" }, 400);
    }

    // 3. Создаём административный клиент
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

    const serviceRoleKey =
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
      Deno.env.get("SUPABASE_SECRET_KEY");

    if (!serviceRoleKey) {
      throw new Error("Supabase service key is missing");
    }

    admin = createClient<Database>(supabaseUrl, serviceRoleKey, {
      auth: {
        persistSession: false,
        autoRefreshToken: false,
      },
    });

    // 4. Атомарно захватываем событие.
    // Повторный запрос не обработает уже отправленное событие.
    // Зависшее событие можно повторить через 5 минут.
    const now = new Date();
    const staleBefore = new Date(
      now.getTime() - 5 * 60 * 1000,
    ).toISOString();

    const { data: event, error: claimError } = await admin
      .from("operation_notification_events")
      .update({
        processing_at: now.toISOString(),
        error: null,
      })
      .eq("id", eventId)
      .is("sent_at", null)
      .or(
        `processing_at.is.null,processing_at.lt.${staleBefore}`,
      )
      .select(
        "id, household_id, operation_id, actor_id, action, operation_type, title, amount",
      )
      .maybeSingle();

    if (claimError) {
      throw claimError;
    }

    if (!event) {
      return jsonResponse({
        success: true,
        skipped: true,
        message: "Event already processed or being processed",
      });
    }

    // 5. Получаем остальных участников семьи
    const { data: members, error: membersError } = await admin
      .from("household_members")
      .select("user_id")
      .eq("household_id", event.household_id)
      .neq("user_id", event.actor_id);

    if (membersError) {
      throw membersError;
    }

    const recipientIds = (members ?? []).map(
      (member) => member.user_id,
    );

    if (recipientIds.length === 0) {
      await admin
        .from("operation_notification_events")
        .update({
          sent_at: new Date().toISOString(),
          processing_at: null,
          error: null,
        })
        .eq("id", eventId);

      return jsonResponse({
        success: true,
        sent: 0,
        message: "No other household members",
      });
    }

    // 6. Получаем устройства только остальных участников
    const { data: devices, error: devicesError } = await admin
      .from("device_tokens")
      .select("firebase_installation_id, user_id")
      .eq("household_id", event.household_id)
      .in("user_id", recipientIds);

    if (devicesError) {
      throw devicesError;
    }

    if (!devices || devices.length === 0) {
      throw new Error("No registered devices for recipients");
    }

    // 7. Формируем текст уведомления на сервере
    const actionLabels: Record<string, string> = {
      created: "добавил",
      updated: "изменил",
      deleted: "удалил",
    };

    const typeLabels: Record<string, string> = {
  expense: "расход",
  income: "доход",
  transfer: "перевод",
};

    const actionLabel = actionLabels[event.action];
    const typeLabel = typeLabels[event.operation_type];

    if (!actionLabel || !typeLabel) {
      throw new Error("Unsupported operation event");
    }

    const amount = new Intl.NumberFormat("ru-RU", {
      maximumFractionDigits: 2,
    }).format(Number(event.amount));

    const title = `Изменение бюджета: ${typeLabel}`;

    const body =
      `${actionLabel} ${typeLabel}: ${event.title} — ${amount} ₽`;

    // 8. Получаем Firebase Service Account
    const serviceAccountJson = Deno.env.get(
      "FIREBASE_SERVICE_ACCOUNT",
    );

    if (!serviceAccountJson) {
      throw new Error("Firebase service account is missing");
    }

    const serviceAccount = JSON.parse(serviceAccountJson);

    const jwtClient = new JWT({
      email: serviceAccount.client_email,
      key: serviceAccount.private_key,
      scopes: [
        "https://www.googleapis.com/auth/firebase.messaging",
      ],
    });

    const tokenResponse = await jwtClient.getAccessToken();

    const accessToken =
      typeof tokenResponse === "string"
        ? tokenResponse
        : tokenResponse.token;

    if (!accessToken) {
      throw new Error("Firebase access token unavailable");
    }

    // 9. Отправляем уведомления на устройства получателей
    const results = await Promise.all(
      devices.map(async (device) => {
        const response = await fetch(
          `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`,
          {
            method: "POST",
            headers: {
              Authorization: `Bearer ${accessToken}`,
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
  message: {
    fid: device.firebase_installation_id,
    notification: {
      title,
      body,
    },
    data: {
      operation_id: event.operation_id,
      household_id: event.household_id,
      operation_type: event.operation_type,
      action: event.action,
    },
  },
}),
          },
        );

        const responseText = await response.text();

        return {
          success: response.ok,
          user_id: device.user_id,
          status: response.status,
          response: response.ok ? undefined : responseText,
        };
      }),
    );

    const successful = results.filter(
      (result) => result.success,
    ).length;

    if (successful === 0) {
      throw new Error(
        "Firebase rejected all notifications: " +
          JSON.stringify(results),
      );
    }

    // 10. Отмечаем событие обработанным
    const { error: updateError } = await admin
      .from("operation_notification_events")
      .update({
        sent_at: new Date().toISOString(),
        processing_at: null,
        error: null,
      })
      .eq("id", eventId);

    if (updateError) {
      throw updateError;
    }

    return jsonResponse({
      success: true,
      sent: successful,
      total: devices.length,
      results,
    });
  } catch (error) {
    console.error("Operation notification error:", error);

    // Освобождаем событие, если обработка завершилась ошибкой
    if (admin && eventId) {
      await admin
        .from("operation_notification_events")
        .update({
          processing_at: null,
          error: String(error).slice(0, 1000),
        })
        .eq("id", eventId)
        .is("sent_at", null);
    }

    return jsonResponse({
      error: "Notification processing failed",
    }, 500);
  }
});
