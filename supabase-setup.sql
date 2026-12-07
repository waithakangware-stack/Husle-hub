-- HustleHub Kenya: shared marketplace schema
-- Run this whole file in Supabase Dashboard > SQL Editor > New query.
create extension if not exists pgcrypto;

create table if not exists public.hh_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  created_at timestamptz not null default now()
);
create table if not exists public.hh_listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  category text not null,
  price numeric(12,2) not null default 0 check (price >= 0),
  location text not null,
  phone text not null,
  description text not null,
  emoji text default '📦',
  featured boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.hh_reviews (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.hh_listings(id) on delete cascade,
  reviewer_id uuid not null references auth.users(id) on delete cascade,
  rating int not null check (rating between 1 and 5),
  comment text not null,
  created_at timestamptz not null default now(),
  unique(listing_id, reviewer_id)
);
create table if not exists public.hh_promotions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  business_name text not null,
  promotion_type text not null,
  details text not null,
  phone text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

alter table public.hh_profiles enable row level security;
alter table public.hh_listings enable row level security;
alter table public.hh_reviews enable row level security;
alter table public.hh_promotions enable row level security;

drop policy if exists "Profiles readable by everyone" on public.hh_profiles;
create policy "Profiles readable by everyone" on public.hh_profiles for select using (true);
drop policy if exists "Users manage own profile" on public.hh_profiles;
create policy "Users manage own profile" on public.hh_profiles for all to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Listings readable by everyone" on public.hh_listings;
create policy "Listings readable by everyone" on public.hh_listings for select using (true);
drop policy if exists "Signed-in users create listings" on public.hh_listings;
create policy "Signed-in users create listings" on public.hh_listings for insert to authenticated with check (auth.uid() = seller_id);
drop policy if exists "Owners update listings" on public.hh_listings;
create policy "Owners update listings" on public.hh_listings for update to authenticated using (auth.uid() = seller_id) with check (auth.uid() = seller_id);
drop policy if exists "Owners delete listings" on public.hh_listings;
create policy "Owners delete listings" on public.hh_listings for delete to authenticated using (auth.uid() = seller_id);

drop policy if exists "Reviews readable by everyone" on public.hh_reviews;
create policy "Reviews readable by everyone" on public.hh_reviews for select using (true);
drop policy if exists "Signed-in users create own reviews" on public.hh_reviews;
create policy "Signed-in users create own reviews" on public.hh_reviews for insert to authenticated with check (auth.uid() = reviewer_id);
drop policy if exists "Review owners update reviews" on public.hh_reviews;
create policy "Review owners update reviews" on public.hh_reviews for update to authenticated using (auth.uid() = reviewer_id) with check (auth.uid() = reviewer_id);
drop policy if exists "Review owners delete reviews" on public.hh_reviews;
create policy "Review owners delete reviews" on public.hh_reviews for delete to authenticated using (auth.uid() = reviewer_id);

drop policy if exists "Users read own promotion requests" on public.hh_promotions;
create policy "Users read own promotion requests" on public.hh_promotions for select to authenticated using (auth.uid() = owner_id);
drop policy if exists "Users submit own promotion requests" on public.hh_promotions;
create policy "Users submit own promotion requests" on public.hh_promotions for insert to authenticated with check (auth.uid() = owner_id);
