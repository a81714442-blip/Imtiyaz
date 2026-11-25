-- =====================================================================
-- مركز الامتياز — قاعدة البيانات (Supabase)
-- انسخ الملف كامل والصقه في: Supabase ← SQL Editor ← New query ← Run
-- =====================================================================

-- جدول واحد يحفظ كل شي: سيارات، قطع، فواتير، مصاريف، موظفين، إعدادات...
create table if not exists public.records (
  shop        text        not null,              -- رمز المحل (كلمة سر المحل)
  kind        text        not null,              -- نوع السجل: cars / inv / sales / exp / ...
  id          text        not null,              -- رقم السجل
  data        jsonb,                             -- بيانات السجل
  deleted     boolean     not null default false,
  updated_at  timestamptz not null default clock_timestamp(),
  primary key (shop, kind, id)
);
create index if not exists records_shop_updated on public.records (shop, updated_at);

-- وقت آخر تعديل يتسجّل من السيرفر نفسه (مش من ساعة الهاتف)
create or replace function public.records_touch() returns trigger
language plpgsql as $$
begin
  new.updated_at := clock_timestamp();
  return new;
end $$;
drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
  for each row execute function public.records_touch();

-- الحماية: كل جهاز يشوف ويعدّل بس بيانات المحل اللي عنده رمزه
create or replace function public.shop_key() returns text
language sql stable as $$
  select coalesce(nullif(current_setting('request.headers', true), '')::json ->> 'x-shop-key', '')
$$;

alter table public.records enable row level security;
drop policy if exists records_rw on public.records;
create policy records_rw on public.records
  for all to anon, authenticated
  using      (shop = public.shop_key() and length(shop) >= 8)
  with check (shop = public.shop_key() and length(shop) >= 8);

grant usage on schema public to anon, authenticated;
grant select, insert, update on public.records to anon, authenticated;
