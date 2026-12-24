-- LED 租賃網站：鎖住客戶預約資料（2026-12-24）
-- 用途：預約資料有姓名、電話、身分證字號。執行後只有後台名單上的信箱能看、改、刪；客戶仍可送出預約。
-- 順序：先更新網站（v1.11.0 以上），再到 Supabase「Persona Led-rental」的 SQL Editor 執行這一份。可重複執行。

begin;

-- 後台名單。要跟網站的 lib/admin-auth.ts 一致，換人時兩邊都要改。
create or replace function public.is_led_rental_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(lower(auth.jwt() ->> 'email') in (
    'persona99.ost@gmail.com',
    'jeff@persona.com.tw'
  ), false)
$$;

alter table public.bookings  enable row level security;
alter table public.inventory enable row level security;

-- 清掉這兩張表現有的全部規則（線上的規則名稱可能跟文件不同）
do $$
declare p record;
begin
  for p in
    select policyname, tablename from pg_policies
    where schemaname = 'public' and tablename in ('bookings', 'inventory')
  loop
    execute format('drop policy %I on public.%I', p.policyname, p.tablename);
  end loop;
end $$;

-- 預約：任何人可以新增，但只能是「待確認」
create policy "bookings_public_insert" on public.bookings
  for insert to anon, authenticated
  with check (status = 'pending');

-- 預約：只有後台名單能看、改、刪
create policy "bookings_admin_select" on public.bookings
  for select to authenticated using (public.is_led_rental_admin());
create policy "bookings_admin_update" on public.bookings
  for update to authenticated
  using (public.is_led_rental_admin()) with check (public.is_led_rental_admin());
create policy "bookings_admin_delete" on public.bookings
  for delete to authenticated using (public.is_led_rental_admin());

-- 庫存：可租台數本來就顯示在網站上，任何人可讀；只有後台名單能改
create policy "inventory_public_select" on public.inventory
  for select to anon, authenticated using (true);
create policy "inventory_admin_update" on public.inventory
  for update to authenticated
  using (public.is_led_rental_admin()) with check (public.is_led_rental_admin());

revoke all on public.bookings, public.inventory from anon, authenticated;
grant insert on public.bookings to anon;
grant select, insert, update, delete on public.bookings to authenticated;
grant select on public.inventory to anon;
grant select, update on public.inventory to authenticated;
grant all on public.bookings, public.inventory to service_role;

-- 前台查檔期：只回傳「已訂幾台」和「最早哪天歸還」。不可加客戶欄位，任何人都能呼叫。
create or replace function public.led_rental_availability(p_start date, p_end date, p_product text)
returns table (booked bigint, earliest_end date)
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(sum(b.quantity), 0)::bigint, min(b.end_date)
  from public.bookings b
  where b.status = 'confirmed'
    and b.product_type = p_product
    and b.start_date <= p_end
    and b.end_date >= p_start
$$;
revoke all on function public.led_rental_availability(date, date, text) from public;
grant execute on function public.led_rental_availability(date, date, text) to anon, authenticated, service_role;

commit;

-- 執行結果：列出每張表有沒有上鎖。「已上鎖」是 false 的，請截圖回報。
select c.relname as "資料表", c.relrowsecurity as "已上鎖",
       (select count(*) from pg_policies p where p.schemaname = 'public' and p.tablename = c.relname) as "規則數"
from pg_class c
where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
order by 2, 1;
