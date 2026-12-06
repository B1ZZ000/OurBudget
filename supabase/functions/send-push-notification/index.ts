
import { createClient } from "npm:@supabase/supabase-js@2";
import { JWT } from "npm:google-auth-library@9";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const jsonResponse = (data: unknown, status = 200) =>
    new Response(JSON.stringify(data), {
      status,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    });

  try {
    if (req.method !== "POST") {
      return jsonResponse({ error: "Method not allowed" }, 405);
    }

    const authorization = req.headers.get("Authorization");

    if (!authorization) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey =
      Deno.env.get("SUPABASE_ANON_KEY") ??
      Deno.env.get("SUPABASE_PUBLISHABLE_KEY");

    const serviceRoleKey =
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
      Deno.env.get("SUPABASE_SECRET_KEY");

    if (!anonKey || !serviceRoleKey) {
      throw new Error("Supabase environment variables are missing");
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: {
        headers: { Authorization: authorization },
      },
    });

    const {
      data: { user },
      error: authError,
    } = await userClient.auth.getUser();

    if (authError || !user) {
      return jsonResponse({ error: "Invalid user session" }, 401);
    }

    const { household_id, title, body } = await req.json();

    if (
      typeof household_id !== "string" ||
      typeof title !== "string" ||
      typeof body !== "string" ||
      !title.trim() ||
      !body.trim()
    ) {
      return jsonResponse({ error: "Invalid request data" }, 400);
    }

    const adminClient = createClient(
      supabaseUrl,
      serviceRoleKey,
      {
        auth: {
          persistSession: false,
          autoRefreshToken: false,
        },
      },
    );

    const { data: membership, error: membershipError } =
      await adminClient
        .from("household_members")
        .select("user_id")
        .eq("household_id", household_id)
        .eq("user_id", user.id)
        .maybeSingle();

    if (membershipError) {
      throw membershipError;
    }

    if (!membership) {
      return jsonResponse({ error: "Access denied" }, 403);
    }

    const { data: otherMembers, error: membersError } =
      await adminClient
        .from("household_members")
        .select("user_id")
        .eq("household_id", household_id)
        .neq("user_id", user.id);

    if (membersError) {
      throw membersError;
    }

    const recipientIds =
      (otherMembers ?? []).map((member) => member.user_id);

    if (recipientIds.length === 0) {
      return jsonResponse({ error: "No other household members" }, 404);
    }

    const { data: devices, error: devicesError } =
      await adminClient
        .from("device_tokens")
        .select("firebase_installation_id, user_id")
        .eq("household_id", household_id)
        .in("user_id", recipientIds);

    if (devicesError) {
      throw devicesError;
    }

    if (!devices || devices.length === 0) {
      return jsonResponse({ error: "No registered devices" }, 404);
    }

    const serviceAccountJson =
      Deno.env.get("FIREBASE_SERVICE_ACCOUNT");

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
      throw new Error("Firebase access token could not be obtained");
    }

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
                  title: title.trim(),
                  body: body.trim(),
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

    const successful = results.filter((result) => result.success).length;

    return jsonResponse({
      success: successful > 0,
      sent: successful,
      total: devices.length,
      results,
    });
  } catch (error) {
    console.error("Push notification error:", error);

    return jsonResponse({
      error: "Notification sending failed",
    }, 500);
  }
});
