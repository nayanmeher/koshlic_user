-- Row Level Security for every public table (T-036).
--
-- Who can do what:
--   anyone (anon)  read active categories, approved vendors and their active
--                  products with variants and images
--   customer       read and edit their own profile, wishlist, bag and
--                  addresses; read their own orders
--   vendor         everything a customer can, plus manage their own vendor
--                  record, products, variants and images, and read the order
--                  lines that belong to them
--   admin          read and write everything
--
-- auth.uid() is wrapped in a sub-select so Postgres evaluates it once per
-- query rather than once per row.

-- ---------------------------------------------------------------------------
-- Helpers. SECURITY DEFINER so they can read tables without re-entering RLS
-- (which would otherwise recurse between orders and order_items).
-- ---------------------------------------------------------------------------
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin'
  );
$$;

create or replace function public.owns_vendor(target_vendor_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.vendors
    where id = target_vendor_id and owner_id = (select auth.uid())
  );
$$;

create or replace function public.owns_product(target_product_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.products p
    join public.vendors v on v.id = p.vendor_id
    where p.id = target_product_id and v.owner_id = (select auth.uid())
  );
$$;

-- True when the product is on sale: active, from an approved vendor.
create or replace function public.is_product_public(target_product_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.products p
    join public.vendors v on v.id = p.vendor_id
    where p.id = target_product_id
      and p.status = 'active'
      and v.status = 'approved'
  );
$$;

create or replace function public.owns_order(target_order_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.orders
    where id = target_order_id and user_id = (select auth.uid())
  );
$$;

create or replace function public.has_vendor_lines(target_order_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.order_items oi
    join public.vendors v on v.id = oi.vendor_id
    where oi.order_id = target_order_id and v.owner_id = (select auth.uid())
  );
$$;

revoke execute on function
  public.is_admin(),
  public.owns_vendor(uuid),
  public.owns_product(uuid),
  public.is_product_public(uuid),
  public.owns_order(uuid),
  public.has_vendor_lines(uuid)
from public;

grant execute on function
  public.is_admin(),
  public.owns_vendor(uuid),
  public.owns_product(uuid),
  public.is_product_public(uuid),
  public.owns_order(uuid),
  public.has_vendor_lines(uuid)
to anon, authenticated;

-- Do not expose the trigger functions as RPC endpoints.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Guard columns that only an admin may change. RLS works on rows, so these
-- triggers stop users raising their own role or approving their own shop.
-- auth.uid() is null for the service role and SQL editor, which may change
-- anything.
-- ---------------------------------------------------------------------------
create or replace function public.protect_profile_role()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.role is distinct from old.role
     and (select auth.uid()) is not null
     and not public.is_admin() then
    raise exception 'Only an admin can change a role'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger profiles_protect_role
before update on public.profiles
for each row execute function public.protect_profile_role();

create or replace function public.protect_vendor_admin_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (select auth.uid()) is null or public.is_admin() then
    return new;
  end if;
  if tg_op = 'INSERT' then
    -- New shops always start pending review.
    new.status = 'pending';
  elsif new.status is distinct from old.status
        or new.owner_id is distinct from old.owner_id then
    raise exception 'Only an admin can change vendor status or owner'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger vendors_protect_admin_fields
before insert or update on public.vendors
for each row execute function public.protect_vendor_admin_fields();

-- ---------------------------------------------------------------------------
-- Enable RLS everywhere
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.vendors enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_variants enable row level security;
alter table public.product_images enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.cart_items enable row level security;
alter table public.addresses enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

-- ---------------------------------------------------------------------------
-- profiles (rows are created by the signup trigger, never by the app)
-- ---------------------------------------------------------------------------
create policy "Users read their own profile"
on public.profiles for select to authenticated
using (id = (select auth.uid()) or public.is_admin());

create policy "Users update their own profile"
on public.profiles for update to authenticated
using (id = (select auth.uid()) or public.is_admin())
with check (id = (select auth.uid()) or public.is_admin());

-- ---------------------------------------------------------------------------
-- vendors
-- ---------------------------------------------------------------------------
create policy "Anyone reads approved vendors"
on public.vendors for select to anon, authenticated
using (
  status = 'approved'
  or owner_id = (select auth.uid())
  or public.is_admin()
);

create policy "Users open their own shop"
on public.vendors for insert to authenticated
with check (owner_id = (select auth.uid()) or public.is_admin());

create policy "Owners update their shop"
on public.vendors for update to authenticated
using (owner_id = (select auth.uid()) or public.is_admin())
with check (owner_id = (select auth.uid()) or public.is_admin());

create policy "Admins delete vendors"
on public.vendors for delete to authenticated
using (public.is_admin());

-- ---------------------------------------------------------------------------
-- categories (admin-managed)
-- ---------------------------------------------------------------------------
create policy "Anyone reads active categories"
on public.categories for select to anon, authenticated
using (is_active or public.is_admin());

create policy "Admins insert categories"
on public.categories for insert to authenticated
with check (public.is_admin());

create policy "Admins update categories"
on public.categories for update to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy "Admins delete categories"
on public.categories for delete to authenticated
using (public.is_admin());

-- ---------------------------------------------------------------------------
-- products
-- ---------------------------------------------------------------------------
create policy "Anyone reads products on sale"
on public.products for select to anon, authenticated
using (
  public.is_product_public(id)
  or public.owns_vendor(vendor_id)
  or public.is_admin()
);

create policy "Vendors add their products"
on public.products for insert to authenticated
with check (public.owns_vendor(vendor_id) or public.is_admin());

create policy "Vendors update their products"
on public.products for update to authenticated
using (public.owns_vendor(vendor_id) or public.is_admin())
with check (public.owns_vendor(vendor_id) or public.is_admin());

create policy "Vendors delete their products"
on public.products for delete to authenticated
using (public.owns_vendor(vendor_id) or public.is_admin());

-- ---------------------------------------------------------------------------
-- product_variants
-- ---------------------------------------------------------------------------
create policy "Anyone reads variants of products on sale"
on public.product_variants for select to anon, authenticated
using (
  public.is_product_public(product_id)
  or public.owns_product(product_id)
  or public.is_admin()
);

create policy "Vendors add variants"
on public.product_variants for insert to authenticated
with check (public.owns_product(product_id) or public.is_admin());

create policy "Vendors update variants"
on public.product_variants for update to authenticated
using (public.owns_product(product_id) or public.is_admin())
with check (public.owns_product(product_id) or public.is_admin());

create policy "Vendors delete variants"
on public.product_variants for delete to authenticated
using (public.owns_product(product_id) or public.is_admin());

-- ---------------------------------------------------------------------------
-- product_images
-- ---------------------------------------------------------------------------
create policy "Anyone reads images of products on sale"
on public.product_images for select to anon, authenticated
using (
  public.is_product_public(product_id)
  or public.owns_product(product_id)
  or public.is_admin()
);

create policy "Vendors add images"
on public.product_images for insert to authenticated
with check (public.owns_product(product_id) or public.is_admin());

create policy "Vendors update images"
on public.product_images for update to authenticated
using (public.owns_product(product_id) or public.is_admin())
with check (public.owns_product(product_id) or public.is_admin());

create policy "Vendors delete images"
on public.product_images for delete to authenticated
using (public.owns_product(product_id) or public.is_admin());

-- ---------------------------------------------------------------------------
-- wishlist_items, cart_items, addresses: private to their owner
-- ---------------------------------------------------------------------------
create policy "Users read their wishlist"
on public.wishlist_items for select to authenticated
using (user_id = (select auth.uid()));

create policy "Users add to their wishlist"
on public.wishlist_items for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "Users remove from their wishlist"
on public.wishlist_items for delete to authenticated
using (user_id = (select auth.uid()));

create policy "Users read their bag"
on public.cart_items for select to authenticated
using (user_id = (select auth.uid()));

create policy "Users add to their bag"
on public.cart_items for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "Users update their bag"
on public.cart_items for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "Users remove from their bag"
on public.cart_items for delete to authenticated
using (user_id = (select auth.uid()));

create policy "Users read their addresses"
on public.addresses for select to authenticated
using (user_id = (select auth.uid()) or public.is_admin());

create policy "Users add addresses"
on public.addresses for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "Users update their addresses"
on public.addresses for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "Users delete their addresses"
on public.addresses for delete to authenticated
using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- orders and order_items: read-only to the app. Writes go through the
-- server-side place_order function (Phase 6) and admin tools. Vendors get
-- an update policy for their own order lines in Phase 7.
-- ---------------------------------------------------------------------------
create policy "Customers read their orders"
on public.orders for select to authenticated
using (
  user_id = (select auth.uid())
  or public.has_vendor_lines(id)
  or public.is_admin()
);

create policy "Admins update orders"
on public.orders for update to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy "Order lines are visible to buyer, vendor and admin"
on public.order_items for select to authenticated
using (
  public.owns_order(order_id)
  or public.owns_vendor(vendor_id)
  or public.is_admin()
);

create policy "Admins update order lines"
on public.order_items for update to authenticated
using (public.is_admin())
with check (public.is_admin());
