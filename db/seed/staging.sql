-- Staging only. Fictional data. Moderator is created via a dev-only script, not here.
insert into categories(name) values ('Programming'),('Conditioning'),('Business') on conflict do nothing;
insert into license_versions values ('00000000-0000-0000-0000-0000000000a1','Standard v0','PLACEHOLDER: owner must supply license text','PLACEHOLDER',now());
insert into users(id,email,email_verified_at,role) values
 ('00000000-0000-0000-0000-000000000001','jordan@example.test',now(),'creator'),
 ('00000000-0000-0000-0000-000000000002','maya@example.test',now(),'creator');
insert into creator_profiles(user_id,handle,display_name,bio,public,rights_attested_at) values
 ('00000000-0000-0000-0000-000000000001','jordan-reyes','Jordan Reyes','Fictional demo coach.',true,now()),
 ('00000000-0000-0000-0000-000000000002','maya-okafor','Maya Okafor','Fictional demo coach.',true,now());
insert into listings(id,creator_id,slug,status,free_now,intended_price_cents) values
 ('00000000-0000-0000-0000-0000000000b1','00000000-0000-0000-0000-000000000001','demo-free-guide','live',true,0),
 ('00000000-0000-0000-0000-0000000000b2','00000000-0000-0000-0000-000000000001','demo-held-program','held',false,2900),
 ('00000000-0000-0000-0000-0000000000b3','00000000-0000-0000-0000-000000000002','demo-pending-plan','pending',false,1900);
insert into listing_versions(id,listing_id,version,title,short_desc,formats,license_version_id) values
 ('00000000-0000-0000-0000-0000000000c1','00000000-0000-0000-0000-0000000000b1',1,'Demo Free Guide','Fictional free guide.','{pdf}','00000000-0000-0000-0000-0000000000a1'),
 ('00000000-0000-0000-0000-0000000000c2','00000000-0000-0000-0000-0000000000b2',1,'Demo Held Program','Fictional held program.','{pdf}','00000000-0000-0000-0000-0000000000a1'),
 ('00000000-0000-0000-0000-0000000000c3','00000000-0000-0000-0000-0000000000b3',1,'Demo Pending Plan','Fictional pending plan.','{docx}','00000000-0000-0000-0000-0000000000a1');
update listings l set current_version_id = v.id from listing_versions v where v.listing_id = l.id;
