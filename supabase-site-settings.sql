-- Migration for Maral & Nafiseh portfolio (review before running)
-- Adds designer attribution and shared theme support.
alter table public.portfolio_items
  add column if not exists designer_names text[] not null default '{}';

create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.site_settings enable row level security;
alter table public.portfolio_items enable row level security;

grant select on public.site_settings to anon, authenticated;
grant insert, update on public.site_settings to authenticated;
grant select on public.portfolio_items to anon, authenticated;
grant insert, update, delete on public.portfolio_items to authenticated;

-- Remove known earlier policies; also inspect and remove any older broad policies manually.
drop policy if exists "site_settings_signed_in_read" on public.site_settings;
drop policy if exists "site_settings_public_read" on public.site_settings;
drop policy if exists "site_settings_admin_insert" on public.site_settings;
drop policy if exists "site_settings_admin_update" on public.site_settings;
create policy "site_settings_public_read" on public.site_settings
 for select to anon, authenticated using (true);
create policy "site_settings_admin_insert" on public.site_settings
 for insert to authenticated with check (
 lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com')
);
create policy "site_settings_admin_update" on public.site_settings
 for update to authenticated
 using (lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com'))
 with check (lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com'));

drop policy if exists "portfolio_public_read_published" on public.portfolio_items;
drop policy if exists "portfolio_admin_read_all" on public.portfolio_items;
drop policy if exists "portfolio_admin_insert_own" on public.portfolio_items;
drop policy if exists "portfolio_admin_update_own" on public.portfolio_items;
drop policy if exists "portfolio_admin_delete_own" on public.portfolio_items;
create policy "portfolio_public_read_published" on public.portfolio_items
 for select to anon, authenticated using (status='published');
create policy "portfolio_admin_read_all" on public.portfolio_items
 for select to authenticated using (
 lower(coalesce(auth.jwt()->>'email',''))='maralsalehi8391@gmail.com'
 or (lower(coalesce(auth.jwt()->>'email',''))='nafisazadi8@gmail.com' and owner_name='Nafiseh Azadi')
);
create policy "portfolio_admin_insert" on public.portfolio_items
 for insert to authenticated with check (
 (lower(coalesce(auth.jwt()->>'email',''))='maralsalehi8391@gmail.com'
  and owner_name in ('Maral Salehi','Nafiseh Azadi'))
 or
 (lower(coalesce(auth.jwt()->>'email',''))='nafisazadi8@gmail.com'
  and owner_name='Nafiseh Azadi')
);
create policy "portfolio_admin_update" on public.portfolio_items
 for update to authenticated
 using (
 (lower(coalesce(auth.jwt()->>'email',''))='maralsalehi8391@gmail.com')
 or (lower(coalesce(auth.jwt()->>'email',''))='nafisazadi8@gmail.com' and owner_name='Nafiseh Azadi')
 )
 with check (
 (lower(coalesce(auth.jwt()->>'email',''))='maralsalehi8391@gmail.com'
  and owner_name in ('Maral Salehi','Nafiseh Azadi'))
 or (lower(coalesce(auth.jwt()->>'email',''))='nafisazadi8@gmail.com'
  and owner_name='Nafiseh Azadi')
 );
create policy "portfolio_admin_delete" on public.portfolio_items
 for delete to authenticated using (
 lower(coalesce(auth.jwt()->>'email',''))='maralsalehi8391@gmail.com'
 or (lower(coalesce(auth.jwt()->>'email',''))='nafisazadi8@gmail.com' and owner_name='Nafiseh Azadi')
);

insert into storage.buckets (id,name,public,file_size_limit)
values ('portfolio-assets','portfolio-assets',true,52428800)
on conflict (id) do update set public=true,file_size_limit=52428800;
drop policy if exists "portfolio_assets_public_read" on storage.objects;
drop policy if exists "portfolio_assets_admin_upload" on storage.objects;
drop policy if exists "portfolio_assets_admin_update" on storage.objects;
drop policy if exists "portfolio_assets_admin_delete" on storage.objects;
create policy "portfolio_assets_public_read" on storage.objects
 for select to anon,authenticated using (bucket_id='portfolio-assets');
create policy "portfolio_assets_admin_upload" on storage.objects
 for insert to authenticated with check (
 bucket_id='portfolio-assets' and lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com')
);
create policy "portfolio_assets_admin_update" on storage.objects
 for update to authenticated using (
 bucket_id='portfolio-assets' and lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com')
) with check (
 bucket_id='portfolio-assets' and lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com')
);
create policy "portfolio_assets_admin_delete" on storage.objects
 for delete to authenticated using (
 bucket_id='portfolio-assets' and lower(coalesce(auth.jwt()->>'email','')) in ('maralsalehi8391@gmail.com','nafisazadi8@gmail.com')
);
