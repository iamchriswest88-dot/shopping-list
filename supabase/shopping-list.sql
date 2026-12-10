-- Shared family shopping list (shopping/index.html).
-- Run this once in Supabase: SQL Editor > New query > paste > Run.
-- It creates two tables for the list.
-- Anyone with the page link can read, add, tick and remove items (no sign-in).

create table if not exists public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  note text not null default '' check (char_length(note) <= 120),
  price numeric(7,2) not null default 0 check (price >= 0 and price < 1000),
  aisle text not null default 'Cupboard' check (char_length(aisle) <= 60),
  ticked boolean not null default false,
  have boolean not null default false,
  sort bigint not null default 0,
  week text not null default '' check (char_length(week) <= 60),
  created_at timestamptz not null default now()
);

-- Remembers which week's meal items have already been added, so the button shows once per week.
create table if not exists public.shopping_meta (
  key text primary key check (char_length(key) <= 60),
  value text not null default '' check (char_length(value) <= 200)
);

alter table public.shopping_items enable row level security;
alter table public.shopping_meta enable row level security;

grant select, insert, update, delete on public.shopping_items to anon, authenticated;
grant select, insert, update on public.shopping_meta to anon, authenticated;

drop policy if exists "shopping items open to link holders" on public.shopping_items;
create policy "shopping items open to link holders" on public.shopping_items
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "shopping meta open to link holders" on public.shopping_meta;
create policy "shopping meta open to link holders" on public.shopping_meta
  for all to anon, authenticated using (true) with check (true);

-- Live updates, so a tick on one phone shows on the others straight away.
do $$
begin
  alter publication supabase_realtime add table public.shopping_items;
exception when duplicate_object then null;
end $$;

-- Added later: 'already have it at home' tick for the pre-shop check (safe to run again).
alter table public.shopping_items add column if not exists have boolean not null default false;
