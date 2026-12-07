DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime'
          AND schemaname = 'public'
          AND tablename = 'monthly_budgets'
    ) THEN
        ALTER PUBLICATION supabase_realtime
            ADD TABLE public.monthly_budgets;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime'
          AND schemaname = 'public'
          AND tablename = 'monthly_budget_categories'
    ) THEN
        ALTER PUBLICATION supabase_realtime
            ADD TABLE public.monthly_budget_categories;
    END IF;
END
$$;