-- Черновая схема OurBudget. Перед публикацией обязательно добавить
-- проверенные RLS-политики и тесты доступа для участников одной семьи.

create extension if not exists pgcrypto;

create table public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Наша семья',
  currency text not null default 'RUB',
  created_at timestamptz not null default now()
);

create table public.household_members (
  household_id uuid not null references public.households(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','member')),
  joined_at timestamptz not null default now(),
  primary key (household_id, user_id)
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  icon text,
  kind text not null default 'expense' check (kind in ('expense','income'))
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  category_id uuid references public.categories(id) on delete set null,
  kind text not null check (kind in ('expense','income')),
  amount numeric(14,2) not null check (amount > 0),
  title text not null,
  note text,
  occurred_on date not null,
  created_at timestamptz not null default now()
);

create index transactions_household_date_idx
  on public.transactions(household_id, occurred_on desc);

create table public.monthly_budgets (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  month date not null,
  amount numeric(14,2) not null check (amount >= 0),
  unique (household_id, month)
);

create table public.recurring_transactions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  title text not null,
  amount numeric(14,2) not null check (amount > 0),
  frequency text not null check (frequency in ('weekly','monthly','yearly')),
  next_date date not null,
  is_active boolean not null default true
);

create table public.debts (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  creditor_user_id uuid not null references auth.users(id),
  debtor_user_id uuid not null references auth.users(id),
  amount numeric(14,2) not null check (amount > 0),
  note text,
  is_settled boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.monthly_budgets enable row level security;
alter table public.recurring_transactions enable row level security;
alter table public.debts enable row level security;

-- RLS включён намеренно без permissive policies: доступ закрыт до настройки
-- безопасных политик членства. Не публикуйте проект до их реализации.
