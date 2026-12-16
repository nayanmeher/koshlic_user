-- What the customer app's catalogue needs beyond the initial schema (T-039):
-- storefront and merchandising columns, seasonal edits, home banners, the
-- product image bucket, and one read view the app lists products from.

-- ---------------------------------------------------------------------------
-- Extra columns
-- ---------------------------------------------------------------------------
alter table public.vendors
  add column tagline text,
  add column weaving_since smallint
    check (weaving_since between 1500 and 2100),
  -- Kept by the platform, never by the vendor (see the trigger below).
  add column rating numeric(2, 1) not null default 0
    check (rating between 0 and 5),
  add column review_count integer not null default 0
    check (review_count >= 0),
  add column is_featured boolean not null default false;

alter table public.categories add column description text;

alter table public.products
  add column care_instructions text[] not null default '{}',
  -- Order of the "Featured" sort, higher first. Admin only.
  add column popularity integer not null default 0;

-- Order in which the app offers colours and sizes.
alter table public.product_variants
  add column sort_order integer not null default 0;

-- ---------------------------------------------------------------------------
-- Columns a vendor may not set on their own shop or products
-- ---------------------------------------------------------------------------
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
    -- New shops always start pending review, unrated and not featured.
    new.status = 'pending';
    new.rating = 0;
    new.review_count = 0;
    new.is_featured = false;
  elsif new.status is distinct from old.status
        or new.owner_id is distinct from old.owner_id then
    raise exception 'Only an admin can change vendor status or owner'
      using errcode = '42501';
  elsif new.rating is distinct from old.rating
        or new.review_count is distinct from old.review_count
        or new.is_featured is distinct from old.is_featured then
    raise exception 'Only an admin can change a rating or feature a vendor'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create or replace function public.protect_product_admin_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (select auth.uid()) is null or public.is_admin() then
    return new;
  end if;
  if tg_op = 'INSERT' then
    new.popularity = 0;
    new.created_at = now();
  elsif new.popularity is distinct from old.popularity
        or new.created_at is distinct from old.created_at then
    raise exception 'Only an admin can change where a product is ranked'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger products_protect_admin_fields
before insert or update on public.products
for each row execute function public.protect_product_admin_fields();

-- ---------------------------------------------------------------------------
-- Seasonal edits (curated selections) and home banners, managed by admins
-- ---------------------------------------------------------------------------
create table public.seasonal_edits (
  id uuid primary key default gen_random_uuid(),
  slug extensions.citext not null unique,
  title text not null,
  description text,
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger seasonal_edits_set_updated_at
before update on public.seasonal_edits
for each row execute function public.set_updated_at();

create table public.seasonal_edit_products (
  edit_id uuid not null references public.seasonal_edits (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  primary key (edit_id, product_id)
);

create index seasonal_edit_products_product_id_idx
  on public.seasonal_edit_products (product_id);

create type public.banner_target as enum ('category', 'edit', 'vendor', 'product');

create table public.promo_banners (
  id uuid primary key default gen_random_uuid(),
  slug extensions.citext not null unique,
  eyebrow text,
  title text not null,
  subtitle text,
  cta_label text not null,
  image_url text,
  -- What a tap opens: the id of a category, edit, vendor or product.
  target_type public.banner_target not null,
  target_id uuid not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger promo_banners_set_updated_at
before update on public.promo_banners
for each row execute function public.set_updated_at();

alter table public.seasonal_edits enable row level security;
alter table public.seasonal_edit_products enable row level security;
alter table public.promo_banners enable row level security;

create policy "Anyone reads active edits"
on public.seasonal_edits for select to anon, authenticated
using (is_active or public.is_admin());

create policy "Admins insert edits"
on public.seasonal_edits for insert to authenticated
with check (public.is_admin());

create policy "Admins update edits"
on public.seasonal_edits for update to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy "Admins delete edits"
on public.seasonal_edits for delete to authenticated
using (public.is_admin());

create policy "Anyone reads edit products on sale"
on public.seasonal_edit_products for select to anon, authenticated
using (public.is_product_public(product_id) or public.is_admin());

create policy "Admins add edit products"
on public.seasonal_edit_products for insert to authenticated
with check (public.is_admin());

create policy "Admins remove edit products"
on public.seasonal_edit_products for delete to authenticated
using (public.is_admin());

create policy "Anyone reads active banners"
on public.promo_banners for select to anon, authenticated
using (is_active or public.is_admin());

create policy "Admins insert banners"
on public.promo_banners for insert to authenticated
with check (public.is_admin());

create policy "Admins update banners"
on public.promo_banners for update to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy "Admins delete banners"
on public.promo_banners for delete to authenticated
using (public.is_admin());

grant select on
  public.seasonal_edits,
  public.seasonal_edit_products,
  public.promo_banners
to anon, authenticated;

grant insert, update, delete on
  public.seasonal_edits,
  public.seasonal_edit_products,
  public.promo_banners
to authenticated;

-- ---------------------------------------------------------------------------
-- What the app lists: one row per product on sale, with everything a card or
-- the product page shows. security_invoker keeps the caller's RLS in force.
-- The explicit status checks matter for vendors and admins, whose RLS also
-- lets them read drafts: the shop must show them only what customers see.
-- ---------------------------------------------------------------------------
create view public.catalog_products
with (security_invoker = true) as
select
  p.id,
  p.slug,
  p.vendor_id,
  v.name as vendor_name,
  p.category_id,
  -- The category and all its parents, so a parent lists its whole branch.
  coalesce(cat.path, '{}') as category_path,
  p.name,
  p.description,
  p.fabric,
  p.weave,
  p.origin,
  p.base_price,
  p.mrp,
  p.care_instructions,
  p.popularity,
  p.created_at as listed_at,
  var.variants,
  var.colours,
  coalesce(img.images, '[]'::jsonb) as images,
  coalesce(ed.edit_ids, '{}') as edit_ids,
  lower(concat_ws(
    ' ', p.name, p.fabric, p.weave, v.name, c.name,
    array_to_string(var.colours, ' ')
  )) as search_text
from public.products p
join public.vendors v on v.id = p.vendor_id
left join public.categories c on c.id = p.category_id
left join lateral (
  with recursive branch as (
    select c0.id, c0.parent_id
    from public.categories c0 where c0.id = p.category_id
    union
    select parent.id, parent.parent_id
    from public.categories parent
    join branch on parent.id = branch.parent_id
  )
  select array_agg(branch.id) as path from branch
) cat on true
left join lateral (
  select
    jsonb_agg(
      jsonb_build_object(
        'id', pv.id, 'sku', pv.sku, 'colour', pv.colour, 'size', pv.size,
        'price', pv.price, 'stock', pv.stock
      ) order by pv.sort_order, pv.sku
    ) as variants,
    coalesce(
      array_agg(distinct pv.colour) filter (where pv.colour is not null), '{}'
    ) as colours
  from public.product_variants pv
  where pv.product_id = p.id and pv.is_active
) var on true
left join lateral (
  select jsonb_agg(
    jsonb_build_object('path', pi.storage_path, 'alt', pi.alt_text)
    order by pi.sort_order, pi.created_at
  ) as images
  from public.product_images pi
  where pi.product_id = p.id
) img on true
left join lateral (
  select array_agg(sep.edit_id) as edit_ids
  from public.seasonal_edit_products sep
  where sep.product_id = p.id
) ed on true
where p.status = 'active'
  and v.status = 'approved'
  -- Nothing to buy without a variant.
  and var.variants is not null;

grant select on public.catalog_products to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Product photos. Public to read by URL; a vendor writes only under
-- <vendor id>/<product id>/ for products they own. product_images.storage_path
-- holds the path inside the bucket.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images', 'product-images', true, 5242880,
  array['image/webp', 'image/jpeg', 'image/png']
)
on conflict (id) do nothing;

create or replace function public.can_manage_product_image(object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_admin() or exists (
    select 1
    from public.products p
    join public.vendors v on v.id = p.vendor_id
    where v.owner_id = (select auth.uid())
      and v.id::text = split_part(object_name, '/', 1)
      and p.id::text = split_part(object_name, '/', 2)
  );
$$;

revoke execute on function public.can_manage_product_image(text) from public, anon;
grant execute on function public.can_manage_product_image(text) to authenticated;

create policy "Vendors list their product images"
on storage.objects for select to authenticated
using (bucket_id = 'product-images' and public.can_manage_product_image(name));

create policy "Vendors upload their product images"
on storage.objects for insert to authenticated
with check (bucket_id = 'product-images' and public.can_manage_product_image(name));

create policy "Vendors replace their product images"
on storage.objects for update to authenticated
using (bucket_id = 'product-images' and public.can_manage_product_image(name))
with check (bucket_id = 'product-images' and public.can_manage_product_image(name));

create policy "Vendors delete their product images"
on storage.objects for delete to authenticated
using (bucket_id = 'product-images' and public.can_manage_product_image(name));
