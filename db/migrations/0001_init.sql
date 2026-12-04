-- TCX v1 schema (free launch; paid checkout gated by feature_settings)
create type role as enum ('buyer','creator','admin');
create type listing_status as enum ('draft','pending','changes_requested','live','held','unpublished','rejected');
create type scan_state as enum ('pending','clean','infected','failed');
create type file_kind as enum ('full','preview','cover');

create table users(id uuid primary key, email text unique not null, email_verified_at timestamptz, role role not null default 'buyer', created_at timestamptz default now());
create table creator_profiles(user_id uuid primary key references users, handle text unique not null check (handle ~ '^[a-z0-9_-]{3,30}$'), display_name text not null, business_name text, bio text, instagram text, website text, rights_attested_at timestamptz, public boolean default false);
create table categories(id serial primary key, name text unique not null);
create table license_versions(id uuid primary key, name text, summary text, body text, created_at timestamptz default now());
create table listings(id uuid primary key, creator_id uuid references creator_profiles(user_id), slug text unique not null, status listing_status not null default 'draft', free_now boolean not null, intended_price_cents int check (intended_price_cents >= 0), current_version_id uuid, category_id int references categories, created_at timestamptz default now());
create table listing_versions(id uuid primary key, listing_id uuid references listings, version int not null, title text, short_desc text, full_desc text, formats text[], license_version_id uuid references license_versions, created_at timestamptz default now(), unique(listing_id, version));
alter table listings add constraint listings_current_version_fk foreign key (current_version_id) references listing_versions(id);
create table files(id uuid primary key, version_id uuid references listing_versions, kind file_kind, visibility text check (visibility in ('private','public')), storage_key text not null, mime text, size_bytes bigint, sha256 text, scan scan_state default 'pending');
create table orders(id uuid primary key, buyer_id uuid references users, status text, currency text default 'usd', total_cents int, provider_session_id text unique, created_at timestamptz default now());
create table order_items(id uuid primary key, order_id uuid references orders, listing_id uuid references listings, version_id uuid references listing_versions, license_version_id uuid references license_versions, price_cents int, platform_fee_cents int, processor_fee_cents int, creator_cents int);
create table entitlements(id uuid primary key, user_id uuid references users, listing_id uuid references listings, version_id uuid references listing_versions, license_version_id uuid references license_versions, source text check (source in ('free_claim','purchase')), order_item_id uuid references order_items, created_at timestamptz default now(), unique(user_id, listing_id));
create table seller_accounts(user_id uuid primary key references users, provider_account_id text unique, status text, updated_at timestamptz);
create table provider_events(event_id text primary key, type text, received_at timestamptz default now(), processed_at timestamptz);
create table moderation_events(id uuid primary key, listing_id uuid references listings, actor_id uuid references users, action text, reason text, created_at timestamptz default now());
create table feature_settings(key text primary key, value jsonb);
insert into feature_settings values ('paid_checkout_enabled','false'),('platform_fee_bps','1500');

-- Row-level security: deny by default; anonymous reads limited to live/held listings and public data.
alter table users enable row level security;
alter table creator_profiles enable row level security;
alter table listings enable row level security;
alter table listing_versions enable row level security;
alter table files enable row level security;
alter table entitlements enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table seller_accounts enable row level security;
alter table provider_events enable row level security;
alter table moderation_events enable row level security;

-- app.user_id / app.role are set per request by the server (or map to auth.uid() on Supabase).
create function app_uid() returns uuid language sql stable as $$ select nullif(current_setting('app.user_id', true), '')::uuid $$;
create function app_is_admin() returns boolean language sql stable as $$ select coalesce(current_setting('app.role', true), '') = 'admin' $$;

create policy profiles_public_read on creator_profiles for select using (public or user_id = app_uid() or app_is_admin());
create policy profiles_own_write on creator_profiles for all using (user_id = app_uid()) with check (user_id = app_uid());
create policy listings_public_read on listings for select using (status in ('live','held') or creator_id = app_uid() or app_is_admin());
create policy listings_own_draft_write on listings for all using (creator_id = app_uid() and status in ('draft','changes_requested')) with check (creator_id = app_uid() and status in ('draft','pending','changes_requested'));
create policy versions_read on listing_versions for select using (exists (select 1 from listings l where l.id = listing_id and (l.status in ('live','held') or l.creator_id = app_uid() or app_is_admin())));
create policy versions_own_write on listing_versions for all using (exists (select 1 from listings l where l.id = listing_id and l.creator_id = app_uid() and l.status in ('draft','changes_requested'))) with check (exists (select 1 from listings l where l.id = listing_id and l.creator_id = app_uid()));
-- Anonymous: public preview files of live/held listings only. Full files are never exposed here; downloads use signed URLs after an entitlement check.
create policy files_public_preview on files for select using (visibility = 'public' and kind in ('preview','cover') and scan = 'clean');
create policy files_owner_read on files for select using (exists (select 1 from listing_versions v join listings l on l.id = v.listing_id where v.id = version_id and (l.creator_id = app_uid() or app_is_admin())));
create policy entitlements_own_read on entitlements for select using (user_id = app_uid());
create policy orders_own_read on orders for select using (buyer_id = app_uid() or app_is_admin());
create policy order_items_own_read on order_items for select using (exists (select 1 from orders o where o.id = order_id and (o.buyer_id = app_uid() or app_is_admin())));
create policy seller_accounts_own_read on seller_accounts for select using (user_id = app_uid());
create policy moderation_admin_read on moderation_events for select using (app_is_admin());
create policy users_self_read on users for select using (id = app_uid() or app_is_admin());
