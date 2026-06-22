-- ─── 1. Add missing columns ───────────────────────────────────────────────

alter table public.users
  add column if not exists avatar_url text;

alter table public.rides
  add column if not exists riders_count integer default 1,
  add column if not exists driver_notes text;

alter table public.ratings
  add column if not exists tags text[];

-- ─── 2. Create missing tables ─────────────────────────────────────────────

create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references public.users(id) on delete cascade,
  title       text not null,
  body        text not null,
  type        text not null default 'general',
  is_read     boolean not null default false,
  created_at  timestamp without time zone default now()
);

create table if not exists public.chat_messages (
  id          uuid primary key default gen_random_uuid(),
  ride_id     uuid references public.rides(id) on delete cascade,
  sender_id   uuid references public.users(id) on delete cascade,
  receiver_id uuid references public.users(id) on delete cascade,
  message     text not null,
  is_read     boolean not null default false,
  created_at  timestamp without time zone default now()
);

-- ─── 3. Enable RLS on every table ─────────────────────────────────────────

alter table public.users          enable row level security;
alter table public.riders         enable row level security;
alter table public.drivers        enable row level security;
alter table public.rides          enable row level security;
alter table public.ratings        enable row level security;
alter table public.payments       enable row level security;
alter table public.notifications  enable row level security;
alter table public.chat_messages  enable row level security;

-- ─── 4. Drop old policies to avoid conflicts ──────────────────────────────

drop policy if exists "users_select_own"  on public.users;
drop policy if exists "users_update_own"  on public.users;
drop policy if exists "users_insert_own"  on public.users;

-- ─── 5. users ─────────────────────────────────────────────────────────────

create policy "users_select_own" on public.users
  for select to authenticated using (auth.uid() = id);

create policy "users_insert_own" on public.users
  for insert to authenticated with check (auth.uid() = id);

create policy "users_update_own" on public.users
  for update to authenticated using (auth.uid() = id);

-- ─── 6. riders ────────────────────────────────────────────────────────────

create policy "riders_select_own" on public.riders
  for select to authenticated using (auth.uid() = id);

create policy "riders_insert_own" on public.riders
  for insert to authenticated with check (auth.uid() = id);

create policy "riders_update_own" on public.riders
  for update to authenticated using (auth.uid() = id);

-- ─── 7. drivers ───────────────────────────────────────────────────────────

create policy "drivers_select_own" on public.drivers
  for select to authenticated using (auth.uid() = id);

create policy "drivers_insert_own" on public.drivers
  for insert to authenticated with check (auth.uid() = id);

create policy "drivers_update_own" on public.drivers
  for update to authenticated using (auth.uid() = id);

-- ─── 8. rides ─────────────────────────────────────────────────────────────

create policy "rides_select_participant" on public.rides
  for select to authenticated
  using (auth.uid() = rider_id or auth.uid() = driver_id);

create policy "rides_insert_rider" on public.rides
  for insert to authenticated
  with check (auth.uid() = rider_id);

create policy "rides_update_participant" on public.rides
  for update to authenticated
  using (auth.uid() = rider_id or auth.uid() = driver_id);

-- ─── 9. ratings ───────────────────────────────────────────────────────────

create policy "ratings_select_all" on public.ratings
  for select to authenticated using (true);

create policy "ratings_insert_own" on public.ratings
  for insert to authenticated
  with check (auth.uid() = from_user);

-- ─── 10. payments ─────────────────────────────────────────────────────────

create policy "payments_select_own" on public.payments
  for select to authenticated
  using (auth.uid() = user_id);

create policy "payments_insert_own" on public.payments
  for insert to authenticated
  with check (auth.uid() = user_id);

-- ─── 11. notifications ────────────────────────────────────────────────────

create policy "notifications_select_own" on public.notifications
  for select to authenticated
  using (auth.uid() = user_id);

create policy "notifications_update_own" on public.notifications
  for update to authenticated
  using (auth.uid() = user_id);

-- ─── 12. chat_messages ────────────────────────────────────────────────────

create policy "chat_select_participant" on public.chat_messages
  for select to authenticated
  using (auth.uid() = sender_id or auth.uid() = receiver_id);

create policy "chat_insert_own" on public.chat_messages
  for insert to authenticated
  with check (auth.uid() = sender_id);

-- ─── 13. Driver live location columns ────────────────────────────────────

alter table public.rides
  add column if not exists driver_lat double precision,
  add column if not exists driver_lng double precision;

-- Allow riders to read driver_lat/lng on their own rides
drop policy if exists "rides_select_driver_location" on public.rides;

-- Enable Realtime on rides so clients receive live updates
alter publication supabase_realtime add table public.rides;

-- ─── 14. Storage: avatars bucket ──────────────────────────────────────────

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Drop old policies to avoid conflicts on re-run
drop policy if exists "avatars_insert_own"    on storage.objects;
drop policy if exists "avatars_select_public" on storage.objects;
drop policy if exists "avatars_update_own"    on storage.objects;
drop policy if exists "avatars_delete_own"    on storage.objects;

create policy "avatars_insert_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars');

create policy "avatars_select_public" on storage.objects
  for select to public
  using (bucket_id = 'avatars');

create policy "avatars_update_own" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars');

create policy "avatars_delete_own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars');
