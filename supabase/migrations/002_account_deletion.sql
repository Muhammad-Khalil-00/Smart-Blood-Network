-- ============================================================
-- Migration 002: Account deletion request flag
-- ============================================================
-- Run this AFTER 001_initial_schema.sql
-- Supports the "Delete Account" flow in Settings. A hard delete
-- of the auth.users row requires the service_role key, which
-- must never live in the mobile app — that step should run in a
-- server-side job (e.g. a scheduled Supabase Edge Function) that
-- periodically purges profiles where deletion_requested = true.
-- ============================================================

alter table public.profiles
  add column if not exists deletion_requested boolean not null default false;

alter table public.profiles
  add column if not exists deletion_requested_at timestamptz;

-- Keep the requested_at timestamp in sync automatically
create or replace function public.set_deletion_requested_at()
returns trigger as $$
begin
  if new.deletion_requested = true and old.deletion_requested = false then
    new.deletion_requested_at = now();
  end if;
  return new;
end;
$$ language plpgsql;

drop trigger if exists on_deletion_requested on public.profiles;
create trigger on_deletion_requested
  before update on public.profiles
  for each row execute procedure public.set_deletion_requested_at();
