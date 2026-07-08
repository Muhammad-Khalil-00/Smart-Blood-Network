-- ============================================================
-- Smart Blood & Emergency Donor Network — Supabase Schema
-- ============================================================
-- Run this in: Supabase Dashboard -> SQL Editor -> New query
-- (or via `supabase db push` if using the Supabase CLI)
-- ============================================================

-- Enable UUID generation
create extension if not exists "uuid-ossp";

-- ------------------------------------------------------------
-- 1. PROFILES  (extends auth.users)
-- ------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  phone text,
  role text not null default 'patient' check (role in ('donor','patient','hospital','admin')),
  avatar_url text,
  created_at timestamptz not null default now()
);

-- Auto-create a profile row whenever a new auth user signs up
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    coalesce(new.raw_user_meta_data->>'role', 'patient')
  )
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ------------------------------------------------------------
-- 2. DONORS
-- ------------------------------------------------------------
create table if not exists public.donors (
  id uuid primary key references public.profiles(id) on delete cascade,
  blood_group text not null check (blood_group in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  age int not null check (age between 18 and 65),
  gender text not null,
  city text not null,
  latitude double precision,
  longitude double precision,
  contact_number text not null,
  last_donation_date date,
  is_available boolean not null default true,
  medically_eligible boolean not null default true,
  total_donations int not null default 0,
  updated_at timestamptz not null default now()
);

create index if not exists idx_donors_blood_group on public.donors(blood_group);
create index if not exists idx_donors_available on public.donors(is_available);
create index if not exists idx_donors_location on public.donors(latitude, longitude);

-- ------------------------------------------------------------
-- 3. BLOOD REQUESTS (emergency requests)
-- ------------------------------------------------------------
create table if not exists public.blood_requests (
  id uuid primary key default uuid_generate_v4(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  blood_group text not null check (blood_group in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  units_required int not null check (units_required > 0),
  hospital_name text not null,
  hospital_address text not null,
  notes text,
  urgency text not null default 'normal' check (urgency in ('critical','high','normal')),
  status text not null default 'pending' check (status in ('pending','accepted','fulfilled','expired','cancelled')),
  latitude double precision not null,
  longitude double precision not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_requests_status on public.blood_requests(status);
create index if not exists idx_requests_blood_group on public.blood_requests(blood_group);

-- ------------------------------------------------------------
-- 4. REQUEST RESPONSES (which donor accepted which request)
-- ------------------------------------------------------------
create table if not exists public.request_responses (
  id uuid primary key default uuid_generate_v4(),
  request_id uuid not null references public.blood_requests(id) on delete cascade,
  donor_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'accepted' check (status in ('accepted','declined','completed')),
  created_at timestamptz not null default now(),
  unique (request_id, donor_id)
);

-- ------------------------------------------------------------
-- 5. DONATIONS (donation history)
-- ------------------------------------------------------------
create table if not exists public.donations (
  id uuid primary key default uuid_generate_v4(),
  donor_id uuid not null references public.profiles(id) on delete cascade,
  donation_date date not null,
  location text,
  units int not null default 1,
  created_at timestamptz not null default now()
);

create index if not exists idx_donations_donor on public.donations(donor_id);

-- ------------------------------------------------------------
-- 6. HOSPITALS
-- ------------------------------------------------------------
create table if not exists public.hospitals (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  type text not null default 'hospital' check (type in ('hospital','blood_bank')),
  address text not null,
  contact_number text,
  latitude double precision not null,
  longitude double precision not null,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- 7. BLOOD BANKS (kept separate for clarity; same shape as hospitals)
-- ------------------------------------------------------------
create table if not exists public.blood_banks (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  type text not null default 'blood_bank',
  address text not null,
  contact_number text,
  latitude double precision not null,
  longitude double precision not null,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- 8. FAVORITES (saved hospitals / blood banks)
-- ------------------------------------------------------------
create table if not exists public.favorites (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  place_id uuid not null,
  place_type text not null check (place_type in ('hospital','blood_bank')),
  created_at timestamptz not null default now(),
  unique (user_id, place_id, place_type)
);

-- ------------------------------------------------------------
-- 9. NOTIFICATIONS
-- ------------------------------------------------------------
create table if not exists public.notifications (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  type text not null default 'reminder' check (type in ('new_request','accepted','urgent','reminder')),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user on public.notifications(user_id, is_read);

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================
-- RLS is mandatory: the Flutter app only ever uses the public
-- anon/publishable key, so every table MUST be locked down here.

alter table public.profiles           enable row level security;
alter table public.donors             enable row level security;
alter table public.blood_requests     enable row level security;
alter table public.request_responses  enable row level security;
alter table public.donations          enable row level security;
alter table public.hospitals          enable row level security;
alter table public.blood_banks        enable row level security;
alter table public.favorites          enable row level security;
alter table public.notifications      enable row level security;

-- ---- profiles ----
create policy "Profiles are viewable by authenticated users"
  on public.profiles for select
  to authenticated
  using (true);

create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id);

-- ---- donors ----
-- Any authenticated user can browse donors (needed for search),
-- but only the donor themself can create/update/delete their row.
create policy "Donors are viewable by authenticated users"
  on public.donors for select
  to authenticated
  using (true);

create policy "Users can insert their own donor profile"
  on public.donors for insert
  to authenticated
  with check (auth.uid() = id);

create policy "Users can update their own donor profile"
  on public.donors for update
  to authenticated
  using (auth.uid() = id);

create policy "Users can delete their own donor profile"
  on public.donors for delete
  to authenticated
  using (auth.uid() = id);

-- ---- blood_requests ----
create policy "Requests are viewable by authenticated users"
  on public.blood_requests for select
  to authenticated
  using (true);

create policy "Users can create their own requests"
  on public.blood_requests for insert
  to authenticated
  with check (auth.uid() = requester_id);

create policy "Requesters can update their own requests"
  on public.blood_requests for update
  to authenticated
  using (auth.uid() = requester_id);

-- ---- request_responses ----
create policy "Responses viewable by authenticated users"
  on public.request_responses for select
  to authenticated
  using (true);

create policy "Donors can respond to requests"
  on public.request_responses for insert
  to authenticated
  with check (auth.uid() = donor_id);

create policy "Donors can update their own response"
  on public.request_responses for update
  to authenticated
  using (auth.uid() = donor_id);

-- ---- donations ----
create policy "Users can view their own donations"
  on public.donations for select
  to authenticated
  using (auth.uid() = donor_id);

create policy "Users can insert their own donations"
  on public.donations for insert
  to authenticated
  with check (auth.uid() = donor_id);

-- ---- hospitals / blood_banks (read-only reference data) ----
create policy "Hospitals viewable by everyone authenticated"
  on public.hospitals for select
  to authenticated
  using (true);

create policy "Blood banks viewable by everyone authenticated"
  on public.blood_banks for select
  to authenticated
  using (true);

-- ---- favorites ----
create policy "Users can view their own favorites"
  on public.favorites for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Users can add their own favorites"
  on public.favorites for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "Users can remove their own favorites"
  on public.favorites for delete
  to authenticated
  using (auth.uid() = user_id);

-- ---- notifications ----
create policy "Users can view their own notifications"
  on public.notifications for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Users can update their own notifications"
  on public.notifications for update
  to authenticated
  using (auth.uid() = user_id);

-- ============================================================
-- REALTIME
-- ============================================================
-- Enable realtime so the app can subscribe to new emergency
-- requests as they're inserted (used by RequestRepository.watchNewRequests()).
alter publication supabase_realtime add table public.blood_requests;
alter publication supabase_realtime add table public.notifications;

-- ============================================================
-- OPTIONAL: seed a couple of hospitals for local testing
-- ============================================================
-- insert into public.hospitals (name, address, contact_number, latitude, longitude)
-- values ('City General Hospital', 'Main Boulevard, Karachi', '021-1234567', 24.8607, 67.0011);
