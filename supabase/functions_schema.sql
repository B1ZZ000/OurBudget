
-- =====================================================
-- СТАРАЯ ВЕРСИЯ: 10 параметров
-- =====================================================

CREATE OR REPLACE FUNCTION public.save_household_operation(
    p_id uuid,
    p_household_id uuid,
    p_created_by uuid,
    p_type text,
    p_title text,
    p_category text,
    p_amount numeric,
    p_owner text,
    p_owner_id uuid,
    p_operation_date date
)
RETURNS operations
LANGUAGE plpgsql
SET search_path TO 'public'
AS $function$
DECLARE
    saved_operation public.operations;
BEGIN
    INSERT INTO public.operations (
        id,
        household_id,
        created_by,
        type,
        title,
        category,
        amount,
        owner,
        owner_id,
        operation_date,
        updated_at
    )
    VALUES (
        p_id,
        p_household_id,
        p_created_by,
        p_type,
        p_title,
        p_category,
        p_amount,
        p_owner,
        p_owner_id,
        p_operation_date,
        clock_timestamp()
    )
    ON CONFLICT (id)
    DO UPDATE SET
        title = EXCLUDED.title,
        type = EXCLUDED.type,
        category = EXCLUDED.category,
        amount = EXCLUDED.amount,
        owner = EXCLUDED.owner,
        owner_id = EXCLUDED.owner_id,
        operation_date = EXCLUDED.operation_date,
        updated_at = clock_timestamp()
    WHERE operations.household_id = EXCLUDED.household_id
      AND operations.deleted_at IS NULL
      AND ROW(
          operations.type,
          operations.title,
          operations.category,
          operations.amount,
          operations.owner,
          operations.owner_id,
          operations.operation_date
      ) IS DISTINCT FROM ROW(
          EXCLUDED.type,
          EXCLUDED.title,
          EXCLUDED.category,
          EXCLUDED.amount,
          EXCLUDED.owner,
          EXCLUDED.owner_id,
          EXCLUDED.operation_date
      )
    RETURNING * INTO saved_operation;

    IF saved_operation.id IS NULL THEN
        SELECT *
        INTO saved_operation
        FROM public.operations
        WHERE id = p_id
          AND household_id = p_household_id
          AND deleted_at IS NULL;

        IF saved_operation.id IS NULL THEN
            RAISE EXCEPTION 'Операция не сохранена: запись отсутствует, удалена или принадлежит другому бюджету';
        END IF;
    END IF;

    RETURN saved_operation;
END;
$function$;


-- =====================================================
-- НОВАЯ ВЕРСИЯ: 11 параметров, с p_updated_at
-- =====================================================

CREATE OR REPLACE FUNCTION public.save_household_operation(
    p_id uuid,
    p_household_id uuid,
    p_created_by uuid,
    p_type text,
    p_title text,
    p_category text,
    p_amount numeric,
    p_owner text,
    p_owner_id uuid,
    p_operation_date date,
    p_updated_at timestamp with time zone,
    p_transfer_from_id uuid DEFAULT NULL,
    p_transfer_to_id uuid DEFAULT NULL
)
RETURNS operations
LANGUAGE plpgsql
SET search_path TO 'public'
AS $function$
DECLARE
    saved_operation public.operations;
BEGIN
    INSERT INTO public.operations (
        id,
        household_id,
        created_by,
        type,
        title,
        category,
        amount,
        owner,
        owner_id,
        operation_date,
        updated_at,
        transfer_from_id,
        transfer_to_id
    )
    VALUES (
        p_id,
        p_household_id,
        p_created_by,
        p_type,
        p_title,
        p_category,
        p_amount,
        p_owner,
        p_owner_id,
        p_operation_date,
        p_updated_at,
        p_transfer_from_id,
        p_transfer_to_id
    )
    ON CONFLICT (id)
    DO UPDATE SET
        title = EXCLUDED.title,
        type = EXCLUDED.type,
        category = EXCLUDED.category,
        amount = EXCLUDED.amount,
        owner = EXCLUDED.owner,
        owner_id = EXCLUDED.owner_id,
        operation_date = EXCLUDED.operation_date,
        updated_at = EXCLUDED.updated_at,
        transfer_from_id = EXCLUDED.transfer_from_id,
        transfer_to_id = EXCLUDED.transfer_to_id
    WHERE operations.household_id = EXCLUDED.household_id
      AND operations.deleted_at IS NULL
      AND operations.updated_at < EXCLUDED.updated_at
    RETURNING * INTO saved_operation;

    IF saved_operation.id IS NULL THEN
        SELECT *
        INTO saved_operation
        FROM public.operations
        WHERE id = p_id
          AND household_id = p_household_id
          AND deleted_at IS NULL;

        IF saved_operation.id IS NULL THEN
            RAISE EXCEPTION 'Операция не сохранена: запись отсутствует, удалена или принадлежит другому бюджету';
        END IF;
    END IF;

    RETURN saved_operation;
END;
$function$;
