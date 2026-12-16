-- Saving addresses and orders from the app (T-044, T-061).
--   * the database keeps exactly one default address per customer
--   * place_order() turns the signed-in customer's bag into an order
-- The tables and their read policies come from the first two migrations.

-- ---------------------------------------------------------------------------
-- Default address. These run with the caller's own rights, so Row Level
-- Security still limits them to the customer's own rows.
-- ---------------------------------------------------------------------------
create or replace function public.keep_one_default_address()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.is_default then
    update public.addresses
    set is_default = false
    where user_id = new.user_id and id <> new.id and is_default;
  elsif tg_op = 'INSERT' and not exists (
    select 1 from public.addresses where user_id = new.user_id
  ) then
    -- The first address is the default.
    new.is_default = true;
  end if;
  return new;
end;
$$;

create trigger addresses_keep_one_default
before insert or update of is_default on public.addresses
for each row execute function public.keep_one_default_address();

create or replace function public.replace_deleted_default_address()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if old.is_default then
    update public.addresses
    set is_default = true
    where id = (
      select id from public.addresses
      where user_id = old.user_id
      order by created_at desc, id
      limit 1
    );
  end if;
  return null;
end;
$$;

create trigger addresses_replace_deleted_default
after delete on public.addresses
for each row execute function public.replace_deleted_default_address();

-- ---------------------------------------------------------------------------
-- Orders: what the order keeps about itself
-- ---------------------------------------------------------------------------
-- Made by the app once per checkout, so a retry after a lost reply returns
-- the order already placed instead of placing a second one.
alter table public.orders add column request_id uuid;
create unique index orders_user_id_request_id_idx
  on public.orders (user_id, request_id);

-- Snapshot: the shop may be renamed, or suspended and no longer readable.
alter table public.order_items add column vendor_name text not null;

-- Readable order numbers: KSH-100001, KSH-100002, ...
create sequence public.order_number_seq start with 100001;
revoke all on sequence public.order_number_seq from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- place_order: the only way the app creates an order. It reads the customer's
-- saved bag and today's prices itself, so the app can't set a price. Quantity
-- limits and the delivery fee follow CartItem and Cart in the app.
--
-- The order starts as 'pending': no payment is taken and stock is not reduced
-- until the payment step (Phase 6) confirms it.
--
-- Raises P0001 with one of these messages: address_not_found, bag_empty,
-- total_changed (price or stock moved since the customer saw the total).
-- ---------------------------------------------------------------------------
create or replace function public.place_order(
  p_address_id uuid,
  p_expected_total_paise bigint,
  p_request_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_order_id uuid;
  v_address jsonb;
  v_subtotal numeric(12, 2);
  v_shipping_fee numeric(12, 2);
begin
  if v_user_id is null then
    raise exception 'Sign in to place an order' using errcode = '42501';
  end if;
  if p_request_id is null then
    raise exception 'request_id_missing';
  end if;

  -- One order at a time per customer, so a double tap waits here and then
  -- finds the first order.
  perform 1 from public.profiles where id = v_user_id for update;

  select id into v_order_id
  from public.orders
  where user_id = v_user_id and request_id = p_request_id;
  if found then
    return v_order_id;
  end if;

  select jsonb_build_object(
    'label', label, 'full_name', full_name, 'phone', phone,
    'line1', line1, 'line2', line2, 'landmark', landmark,
    'city', city, 'state', state, 'postal_code', postal_code,
    'country', country
  ) into v_address
  from public.addresses
  where id = p_address_id and user_id = v_user_id;
  if not found then
    raise exception 'address_not_found';
  end if;

  insert into public.orders (
    order_number, user_id, request_id, shipping_address, subtotal, total
  )
  values (
    'KSH-' || nextval('public.order_number_seq'),
    v_user_id, p_request_id, v_address, 0, 0
  )
  returning id into v_order_id;

  -- Pieces that sold out or went off sale stay in the bag.
  insert into public.order_items (
    order_id, vendor_id, vendor_name, product_id, variant_id,
    product_name, variant_label, unit_price, quantity, line_total
  )
  select
    v_order_id, v.id, v.name, p.id, pv.id,
    p.name, nullif(concat_ws(' · ', pv.colour, pv.size), ''),
    pv.price, q.quantity, pv.price * q.quantity
  from public.cart_items ci
  join public.product_variants pv on pv.id = ci.variant_id
  join public.products p on p.id = pv.product_id
  join public.vendors v on v.id = p.vendor_id
  cross join lateral (
    select least(ci.quantity, pv.stock, 10) as quantity
  ) q
  where ci.user_id = v_user_id
    and pv.is_active
    and pv.stock > 0
    and p.status = 'active'
    and v.status = 'approved'
  order by ci.created_at, ci.id;
  if not found then
    raise exception 'bag_empty';
  end if;

  select sum(line_total) into v_subtotal
  from public.order_items
  where order_id = v_order_id;
  v_shipping_fee := case when v_subtotal >= 999 then 0 else 79 end;

  if (v_subtotal + v_shipping_fee) * 100
     is distinct from p_expected_total_paise then
    raise exception 'total_changed';
  end if;

  update public.orders
  set subtotal = v_subtotal,
      shipping_fee = v_shipping_fee,
      total = v_subtotal + v_shipping_fee
  where id = v_order_id;

  delete from public.cart_items ci
  using public.order_items oi
  where oi.order_id = v_order_id
    and ci.user_id = v_user_id
    and ci.variant_id = oi.variant_id;

  return v_order_id;
end;
$$;

revoke execute on function public.place_order(uuid, bigint, uuid)
  from public, anon;
grant execute on function public.place_order(uuid, bigint, uuid)
  to authenticated;

-- Do not expose the trigger functions as RPC endpoints.
revoke execute on function
  public.keep_one_default_address(),
  public.replace_deleted_default_address()
from public, anon, authenticated;

-- Let the API see the new function straight away.
notify pgrst, 'reload schema';
