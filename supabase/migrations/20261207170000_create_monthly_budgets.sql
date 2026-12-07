
-- =====================================================
-- OurBudget: monthly household budgets
-- =====================================================

CREATE TABLE public.monthly_budgets (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    household_id uuid NOT NULL
        REFERENCES public.households(id) ON DELETE CASCADE,
    month date NOT NULL,
    amount numeric(14,2) NOT NULL DEFAULT 0
        CHECK (amount >= 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT monthly_budgets_month_start_check
        CHECK (EXTRACT(DAY FROM month) = 1),

    CONSTRAINT monthly_budgets_household_month_unique
        UNIQUE (household_id, month),

    CONSTRAINT monthly_budgets_id_household_unique
        UNIQUE (id, household_id)
);

CREATE TABLE public.monthly_budget_categories (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    budget_id uuid NOT NULL,
    household_id uuid NOT NULL,
    category text NOT NULL,
    amount numeric(14,2) NOT NULL DEFAULT 0
        CHECK (amount >= 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT monthly_budget_categories_category_check
        CHECK (length(trim(category)) > 0),

    CONSTRAINT monthly_budget_categories_budget_category_unique
        UNIQUE (budget_id, category),

    CONSTRAINT monthly_budget_categories_budget_household_fkey
        FOREIGN KEY (budget_id, household_id)
        REFERENCES public.monthly_budgets(id, household_id)
        ON DELETE CASCADE
);

CREATE INDEX monthly_budgets_household_month_idx
    ON public.monthly_budgets(household_id, month DESC);

CREATE INDEX monthly_budget_categories_household_idx
    ON public.monthly_budget_categories(household_id);

ALTER TABLE public.monthly_budgets
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.monthly_budget_categories
    ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE
    ON public.monthly_budgets TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE
    ON public.monthly_budget_categories TO authenticated;

CREATE POLICY "Members can view monthly budgets"
    ON public.monthly_budgets
    FOR SELECT TO authenticated
    USING (public.is_household_member(household_id));

CREATE POLICY "Members can insert monthly budgets"
    ON public.monthly_budgets
    FOR INSERT TO authenticated
    WITH CHECK (public.is_household_member(household_id));

CREATE POLICY "Members can update monthly budgets"
    ON public.monthly_budgets
    FOR UPDATE TO authenticated
    USING (public.is_household_member(household_id))
    WITH CHECK (public.is_household_member(household_id));

CREATE POLICY "Members can delete monthly budgets"
    ON public.monthly_budgets
    FOR DELETE TO authenticated
    USING (public.is_household_member(household_id));

CREATE POLICY "Members can view monthly budget categories"
    ON public.monthly_budget_categories
    FOR SELECT TO authenticated
    USING (public.is_household_member(household_id));

CREATE POLICY "Members can insert monthly budget categories"
    ON public.monthly_budget_categories
    FOR INSERT TO authenticated
    WITH CHECK (
        public.is_household_member(household_id)
        AND EXISTS (
            SELECT 1
            FROM public.monthly_budgets b
            WHERE b.id = budget_id
              AND b.household_id = monthly_budget_categories.household_id
        )
    );

CREATE POLICY "Members can update monthly budget categories"
    ON public.monthly_budget_categories
    FOR UPDATE TO authenticated
    USING (public.is_household_member(household_id))
    WITH CHECK (
        public.is_household_member(household_id)
        AND EXISTS (
            SELECT 1
            FROM public.monthly_budgets b
            WHERE b.id = budget_id
              AND b.household_id = monthly_budget_categories.household_id
        )
    );

CREATE POLICY "Members can delete monthly budget categories"
    ON public.monthly_budget_categories
    FOR DELETE TO authenticated
    USING (public.is_household_member(household_id));
