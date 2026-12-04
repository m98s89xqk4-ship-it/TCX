drop table if exists feature_settings, moderation_events, provider_events, seller_accounts, entitlements, order_items, orders, files cascade;
alter table if exists listings drop constraint if exists listings_current_version_fk;
drop table if exists listing_versions, listings, license_versions, categories, creator_profiles, users cascade;
drop function if exists app_uid(), app_is_admin();
drop type if exists file_kind, scan_state, listing_status, role;
