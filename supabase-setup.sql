-- Run in Supabase SQL Editor before using cloud sync.
create table if not exists public.user_training_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"sessions":[],"checkins":[]}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.user_training_data enable row level security;
drop policy if exists "Training select own" on public.user_training_data;
create policy "Training select own" on public.user_training_data for select to authenticated using (auth.uid()=user_id);
drop policy if exists "Training insert own" on public.user_training_data;
create policy "Training insert own" on public.user_training_data for insert to authenticated with check (auth.uid()=user_id);
drop policy if exists "Training update own" on public.user_training_data;
create policy "Training update own" on public.user_training_data for update to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Training delete own" on public.user_training_data;
create policy "Training delete own" on public.user_training_data for delete to authenticated using (auth.uid()=user_id);
grant select,insert,update,delete on public.user_training_data to authenticated;
