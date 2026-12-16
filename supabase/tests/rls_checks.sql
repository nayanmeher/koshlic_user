-- Row Level Security checks for signed-in users (T-036), with addresses and
-- orders (T-044, T-061).
--
-- Paste into the Supabase SQL editor and run. It creates four throwaway
-- users (two customers, a vendor and an admin) plus sample catalogue rows,
-- acts as each of them, and records what the rules allowed. Every change is
-- rolled back at the end, so nothing is left in the database.
--
-- Result: one row per check. Every row should say passed = true.

drop table if exists pg_temp.rls_results;
create temp table rls_results (n serial, check_name text, passed boolean);

do $test$
declare
  cust_a  uuid := gen_random_uuid();
  cust_b  uuid := gen_random_uuid();
  vend_u  uuid := gen_random_uuid();
  admin_u uuid := gen_random_uuid();
  vendor_id uuid;
  other_vendor_id uuid;
  cat_id uuid;
  live_product uuid;
  draft_product uuid;
  other_product uuid;
  variant_id uuid;
  cheap_variant_id uuid;
  address_1 uuid;
  address_2 uuid;
  request uuid := gen_random_uuid();
  placed uuid;
  n integer;
  ok boolean;
  txt text;
  results text[] := '{}';
begin
  begin -- everything in here is rolled back by the exception at the end
    -- ---------------------------------------------------------------- setup
    insert into auth.users (id, instance_id, aud, role, email, raw_user_meta_data, created_at, updated_at)
    values
      (cust_a,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-a@test.koshalic', '{"full_name":"Customer A"}', now(), now()),
      (cust_b,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-b@test.koshalic', '{}', now(), now()),
      (vend_u,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-v@test.koshalic', '{}', now(), now()),
      (admin_u, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-admin@test.koshalic', '{}', now(), now());

    select count(*) into n from public.profiles where id in (cust_a, cust_b, vend_u, admin_u);
    results := results || format('signup trigger creates a profile per user|%s', n = 4);

    update public.profiles set role = 'admin' where id = admin_u;
    update public.profiles set role = 'vendor' where id = vend_u;

    insert into public.vendors (owner_id, name, slug, status)
      values (vend_u, 'RLS Weaves', 'rls-weaves-' || left(vend_u::text, 8), 'approved')
      returning id into vendor_id;
    insert into public.vendors (owner_id, name, slug, status)
      values (cust_b, 'Other Shop', 'rls-other-' || left(cust_b::text, 8), 'approved')
      returning id into other_vendor_id;
    insert into public.categories (name, slug)
      values ('RLS Sarees', 'rls-sarees-' || left(vend_u::text, 8))
      returning id into cat_id;
    insert into public.products (vendor_id, category_id, name, slug, base_price, status)
      values (vendor_id, cat_id, 'Live Saree', 'live', 4999, 'active') returning id into live_product;
    insert into public.products (vendor_id, category_id, name, slug, base_price, status)
      values (vendor_id, cat_id, 'Draft Saree', 'draft', 3999, 'draft') returning id into draft_product;
    insert into public.products (vendor_id, category_id, name, slug, base_price, status)
      values (other_vendor_id, cat_id, 'Other Saree', 'other', 2999, 'active') returning id into other_product;
    insert into public.product_variants (product_id, sku, price, stock)
      values (live_product, 'RLS-' || left(vend_u::text, 8), 4999, 5) returning id into variant_id;
    insert into public.product_variants (product_id, sku, price, stock)
      values (other_product, 'RLS-LOW-' || left(vend_u::text, 8), 500, 1) returning id into cheap_variant_id;

    -- ------------------------------------------------------------- anon
    perform set_config('request.jwt.claims', '{"role":"anon"}', true);
    execute 'set local role anon';
    select count(*) into n from public.products where id in (live_product, draft_product);
    results := results || format('guest sees live products but not drafts|%s', n = 1);
    select count(*) into n from public.profiles;
    results := results || format('guest sees no profiles|%s', n = 0);
    ok := false;
    begin
      perform public.place_order(gen_random_uuid(), 100, gen_random_uuid());
    exception when insufficient_privilege then ok := true;
    end;
    results := results || format('guest cannot place an order|%s', ok);
    execute 'reset role';

    -- -------------------------------------------------------- customer A
    perform set_config('request.jwt.claims', json_build_object('sub', cust_a, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';

    select count(*) into n from public.profiles;
    results := results || format('customer sees only their own profile|%s', n = 1);

    update public.profiles set full_name = 'Asha' where id = cust_a;
    get diagnostics n = row_count;
    results := results || format('customer can edit their own name|%s', n = 1);

    update public.profiles set full_name = 'Hacked' where id = cust_b;
    get diagnostics n = row_count;
    results := results || format('customer cannot edit another profile|%s', n = 0);

    ok := false;
    begin
      update public.profiles set role = 'admin' where id = cust_a;
    exception when others then ok := true;
    end;
    results := results || format('customer cannot make themselves admin|%s', ok);

    select count(*) into n from public.products where id in (live_product, draft_product);
    results := results || format('customer sees live products but not drafts|%s', n = 1);

    insert into public.wishlist_items (user_id, product_id) values (cust_a, live_product);
    insert into public.cart_items (user_id, variant_id, quantity) values (cust_a, variant_id, 1);
    insert into public.addresses (user_id, full_name, phone, line1, city, state, postal_code, is_default)
      values (cust_a, 'Asha', '9999999999', 'Main Road', 'Sambalpur', 'Odisha', '768001', true);
    results := results || 'customer can add to wishlist, bag and addresses|true'::text;

    select id into address_1 from public.addresses where user_id = cust_a;
    insert into public.addresses (user_id, full_name, phone, line1, city, state, postal_code, is_default)
      values (cust_a, 'Asha', '9999999999', 'Office', 'Cuttack', 'Odisha', '753001', true)
      returning id into address_2;
    select count(*) into n from public.addresses where user_id = cust_a and is_default and id = address_2;
    results := results || format('a new default address replaces the old one|%s', n = 1);
    delete from public.addresses where id = address_2;
    select count(*) into n from public.addresses where user_id = cust_a and is_default and id = address_1;
    results := results || format('deleting the default address makes another one default|%s', n = 1);

    ok := false;
    begin
      insert into public.wishlist_items (user_id, product_id) values (cust_b, live_product);
    exception when others then ok := true;
    end;
    results := results || format('customer cannot write into someone else''s wishlist|%s', ok);

    ok := false;
    begin
      insert into public.categories (name, slug) values ('Hack', 'hack-' || left(cust_a::text, 8));
    exception when others then ok := true;
    end;
    results := results || format('customer cannot add categories|%s', ok);

    ok := false;
    begin
      insert into public.orders (order_number, user_id, shipping_address, subtotal, total)
        values ('HACK-1', cust_a, '{}', 1, 1);
    exception when others then ok := true;
    end;
    results := results || format('customer cannot create orders directly|%s', ok);

    -- The bag holds 2 of a piece with 1 in stock (Rs 500) and 1 at Rs 4,999.
    insert into public.cart_items (user_id, variant_id, quantity) values (cust_a, cheap_variant_id, 2);
    ok := false;
    begin
      perform public.place_order(address_1, 100, request);
    exception when others then ok := sqlerrm = 'total_changed';
    end;
    results := results || format('an order at a made-up price is refused|%s', ok);
    select count(*) into n from public.orders where user_id = cust_a;
    results := results || format('a refused order leaves nothing behind|%s', n = 0);

    placed := public.place_order(address_1, 549900, request);
    select count(*) into n from public.orders
      where id = placed and user_id = cust_a and total = 5499 and shipping_fee = 0
        and status = 'pending' and shipping_address ->> 'city' = 'Sambalpur';
    results := results || format('customer can order their bag and read the order|%s', n = 1);
    select count(*) into n from public.order_items where order_id = placed and quantity = 1;
    results := results || format('order lines are saved and limited to stock|%s', n = 2);
    select count(*) into n from public.cart_items where user_id = cust_a;
    results := results || format('ordering empties the bag|%s', n = 0);
    results := results || format('sending the same order twice saves it once|%s',
      public.place_order(address_1, 549900, request) = placed);
    update public.orders set total = 1 where id = placed;
    get diagnostics n = row_count;
    results := results || format('customer cannot change an order|%s', n = 0);
    -- Something for the bag checks below.
    insert into public.cart_items (user_id, variant_id, quantity) values (cust_a, variant_id, 1);

    insert into public.vendors (owner_id, name, slug, status)
      values (cust_a, 'My New Shop', 'rls-new-' || left(cust_a::text, 8), 'approved');
    select status::text into txt from public.vendors where owner_id = cust_a;
    results := results || format('a new shop starts pending even if it asks to be approved|%s', txt = 'pending');

    ok := false;
    begin
      update public.vendors set status = 'approved' where owner_id = cust_a;
    exception when others then ok := true;
    end;
    results := results || format('customer cannot approve their own shop|%s', ok);

    update public.products set base_price = 1 where id = live_product;
    get diagnostics n = row_count;
    results := results || format('customer cannot change a vendor''s product|%s', n = 0);
    execute 'reset role';

    -- -------------------------------------------------------- customer B
    perform set_config('request.jwt.claims', json_build_object('sub', cust_b, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    select count(*) into n from public.wishlist_items where user_id = cust_a;
    results := results || format('another customer cannot see A''s wishlist|%s', n = 0);
    select count(*) into n from public.cart_items where user_id = cust_a;
    results := results || format('another customer cannot see A''s bag|%s', n = 0);
    select count(*) into n from public.addresses where user_id = cust_a;
    results := results || format('another customer cannot see A''s addresses|%s', n = 0);
    select count(*) into n from public.order_items oi where oi.order_id = placed and oi.vendor_id <> other_vendor_id;
    results := results || format('another customer cannot see A''s order lines|%s', n = 0);
    ok := false;
    begin
      perform public.place_order(address_1, 499900, gen_random_uuid());
    exception when others then ok := sqlerrm = 'address_not_found';
    end;
    results := results || format('another customer cannot order to A''s address|%s', ok);
    delete from public.cart_items where user_id = cust_a;
    get diagnostics n = row_count;
    results := results || format('another customer cannot empty A''s bag|%s', n = 0);
    execute 'reset role';

    -- ------------------------------------------------------------- vendor
    perform set_config('request.jwt.claims', json_build_object('sub', vend_u, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    select count(*) into n from public.products where id = draft_product;
    results := results || format('vendor sees their own draft product|%s', n = 1);
    update public.products set base_price = 4599 where id = live_product;
    get diagnostics n = row_count;
    results := results || format('vendor can edit their own product|%s', n = 1);
    update public.products set base_price = 1 where id = other_product;
    get diagnostics n = row_count;
    results := results || format('vendor cannot edit another vendor''s product|%s', n = 0);
    ok := false;
    begin
      insert into public.products (vendor_id, name, slug, base_price)
        values (other_vendor_id, 'Sneaky', 'sneaky', 10);
    exception when others then ok := true;
    end;
    results := results || format('vendor cannot add products to another shop|%s', ok);
    select count(*) into n from public.wishlist_items where user_id = cust_a;
    results := results || format('vendor cannot see customers'' wishlists|%s', n = 0);
    execute 'reset role';

    -- -------------------------------------------------------------- admin
    perform set_config('request.jwt.claims', json_build_object('sub', admin_u, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    select count(*) into n from public.profiles where id in (cust_a, cust_b, vend_u, admin_u);
    results := results || format('admin sees every profile|%s', n = 4);
    insert into public.categories (name, slug) values ('Admin Cat', 'rls-admin-' || left(admin_u::text, 8));
    results := results || 'admin can add categories|true'::text;
    update public.vendors set status = 'approved' where owner_id = cust_a;
    get diagnostics n = row_count;
    results := results || format('admin can approve a shop|%s', n = 1);
    execute 'reset role';

    raise exception 'rls_checks_rollback';
  exception
    when others then
      execute 'reset role';
      if sqlerrm <> 'rls_checks_rollback' then
        results := results || format('script error: %s|false', sqlerrm);
      end if;
  end;

  insert into rls_results (check_name, passed)
  select split_part(r, '|', 1), split_part(r, '|', 2)::boolean
  from unnest(results) as r;
end
$test$;

select n as "#", check_name, passed from rls_results order by n;
