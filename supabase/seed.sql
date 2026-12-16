-- Sample catalogue for the dev project (T-039): 5 weavers, 15 categories, 24
-- products, 3 seasonal edits and 3 banners, the same as the app's built-in
-- sample data. The shops, ratings and products are illustrative, not real
-- listings. Never run this on the production project.
--
-- Safe to run again: rows that already exist are left as they are.

-- Every shop needs an owner. The sample shops go to the first account that
-- signed in to this project.
do $$
begin
  if not exists (select 1 from public.profiles) then
    raise exception 'No accounts yet: sign in to the app once, then run this again.';
  end if;
end;
$$;

insert into public.vendors
  (owner_id, name, slug, tagline, description, city, state, rating, review_count, weaving_since, is_featured, status)
select
  (select id from public.profiles order by created_at, id limit 1),
  s.name, s.slug, s.tagline, s.description, s.city, s.state, s.rating,
  s.review_count, s.weaving_since, s.is_featured, 'approved'
from (values
  ('Bargarh Handloom Collective', 'bargarh-handloom-collective', 'Cotton bandha from forty family looms', 'A cooperative of forty weaving families from villages around Bargarh. Each saree is tie-dyed thread by thread before it reaches the loom, so the motif appears on both sides of the fabric.', 'Bargarh', 'Odisha', 4.8, 412, 1962, true),
  ('Sonepur Silk Looms', 'sonepur-silk-looms', 'Temple-border silks from Subarnapur', 'Third-generation silk weavers known for kumbha temple borders and Bomkai pallus. A single silk saree takes two weavers up to three weeks on a pit loom.', 'Sonepur', 'Odisha', 4.9, 268, 1948, true),
  ('Barpali Ikat House', 'barpali-ikat-house', 'Pasapalli checks and fine cotton ikat', 'A small studio of master weavers keeping the Pasapalli chessboard pattern alive, alongside lighter cottons for everyday wear.', 'Barpali', 'Odisha', 4.7, 189, 1975, true),
  ('Nuapatna Weaves Studio', 'nuapatna-weaves-studio', 'Khandua silk and soft ikat dupattas', 'Weavers from Nuapatna in Cuttack district, working in Khandua silk with verses and motifs drawn from Odisha''s temple traditions.', 'Nuapatna', 'Odisha', 4.6, 97, 1984, false),
  ('Koshal Kala Studio', 'koshal-kala-studio', 'Modern cuts in handwoven Sambalpuri cotton', 'A Sambalpur design studio that tailors handloom yardage from local weavers into kurtis, shirts and home linen for everyday use.', 'Sambalpur', 'Odisha', 4.5, 156, 2016, true)
) as s (name, slug, tagline, description, city, state, rating, review_count, weaving_since, is_featured)
on conflict (slug) do nothing;

-- Top-level categories first, so sub-categories can find their parent.
insert into public.categories (name, slug, description, sort_order) values
  ('Sarees', 'sarees', 'Bandha, Bomkai and Pasapalli, in cotton and silk', 1),
  ('Dress Materials', 'dress-materials', 'Unstitched three-piece sets', 2),
  ('Kurtis', 'kurtis', 'Ready-to-wear handloom kurtis', 3),
  ('Dupattas', 'dupattas', 'Ikat dupattas and stoles', 4),
  ('Menswear', 'menswear', 'Kurtas, shirts and stoles', 5),
  ('Home & Living', 'home-living', 'Cushion covers and bed linen', 6)
on conflict (slug) do nothing;

insert into public.categories (parent_id, name, slug, sort_order)
select parent.id, s.name, s.slug, s.sort_order
from (values
  ('sarees', 'Cotton Sarees', 'cotton-sarees', 1),
  ('sarees', 'Silk (Pata) Sarees', 'silk-sarees', 2),
  ('sarees', 'Bomkai Sarees', 'bomkai-sarees', 3),
  ('sarees', 'Pasapalli Sarees', 'pasapalli-sarees', 4),
  ('menswear', 'Kurtas', 'men-kurtas', 1),
  ('menswear', 'Shirts', 'men-shirts', 2),
  ('menswear', 'Stoles', 'men-stoles', 3),
  ('home-living', 'Cushion Covers', 'cushion-covers', 1),
  ('home-living', 'Bed Linen', 'bed-linen', 2)
) as s (parent_slug, name, slug, sort_order)
join public.categories parent on parent.slug = s.parent_slug::extensions.citext
on conflict (slug) do nothing;

insert into public.seasonal_edits (slug, title, description, sort_order) values
  ('festive', 'The Festive Edit', 'Rich silks and deep reds for Nuakhai and Diwali', 1),
  ('wedding', 'Wedding Trousseau', 'Heirloom Bomkai and Pasapalli silks', 2),
  ('everyday', 'Everyday Handloom', 'Breathable cottons for work and weekends', 3)
on conflict (slug) do nothing;

insert into public.products
  (vendor_id, category_id, name, slug, description, fabric, weave, origin, base_price, mrp, popularity, created_at, care_instructions, status)
select
  v.id, c.id, s.name, s.slug, s.description, s.fabric, s.weave,
  v.city || ', ' || v.state, s.base_price, s.mrp, s.popularity,
  s.listed_on::timestamptz,
  case when s.is_silk then array[
    'Dry clean only.',
    'Store wrapped in soft cotton cloth, away from damp.',
    'Refold every few months to protect the creases.'
  ] else array[
    'Dry clean for the first wash.',
    'Then hand wash separately in cold water with mild detergent.',
    'Dry in shade and iron on medium heat.'
  ] end,
  'active'
from (values
  ('bargarh-handloom-collective', 'cotton-sarees', 'Maroon Bandha Cotton Saree', 'maroon-bandha-cotton-saree', 'A classic Sambalpuri bandha saree in deep maroon, with a tie-dyed shankha (conch) border and a phula (flower) pallu.', 'Cotton', 'Bandha (ikat)', 4250, 4900, 98, '2026-12-13', false),
  ('sonepur-silk-looms', 'silk-sarees', 'Kumbha Border Pata Saree', 'kumbha-border-pata-saree', 'Mulberry silk saree with the temple-spire kumbha border and a densely woven ikat body. Comes with an unstitched blouse piece.', 'Mulberry Silk', 'Bandha (ikat)', 18500, 21000, 92, '2026-12-10', true),
  ('sonepur-silk-looms', 'bomkai-sarees', 'Sonepuri Bomkai Silk Saree', 'sonepuri-bomkai-silk-saree', 'Bomkai silk saree with a woven fish and rudraksha motif pallu, finished with a contrast temple border.', 'Mulberry Silk', 'Bomkai', 24800, null::numeric, 88, '2026-12-14', true),
  ('barpali-ikat-house', 'pasapalli-sarees', 'Black and White Pasapalli Saree', 'black-and-white-pasapalli-saree', 'The iconic Pasapalli chessboard in black and white cotton, named after the pasa dice game.', 'Cotton', 'Pasapalli', 5600, 6200, 95, '2026-12-06', false),
  ('barpali-ikat-house', 'pasapalli-sarees', 'Pasapalli Silk Saree in Indigo', 'pasapalli-silk-saree-in-indigo', 'Indigo silk with a gold-toned Pasapalli body and a broad woven border, an heirloom for weddings.', 'Mulberry Silk', 'Pasapalli', 21500, null::numeric, 80, '2026-12-01', true),
  ('bargarh-handloom-collective', 'cotton-sarees', 'Mustard Sachipar Cotton Saree', 'mustard-sachipar-cotton-saree', 'Light cotton saree with a sachipar (diamond lattice) border in mustard and maroon, made for all-day comfort.', 'Cotton', 'Sachipar', 3650, null::numeric, 70, '2026-12-11', false),
  ('nuapatna-weaves-studio', 'silk-sarees', 'Khandua Silk Saree', 'khandua-silk-saree', 'Soft Khandua silk with a nabakothi (nine-square) border, woven in Nuapatna.', 'Mulberry Silk', 'Khandua', 16200, 17500, 76, '2026-11-25', true),
  ('sonepur-silk-looms', 'silk-sarees', 'Tussar Ikat Saree', 'tussar-ikat-saree', 'Textured tussar silk with an ikat body in natural gold, light enough for day functions.', 'Tussar Silk', 'Bandha (ikat)', 12900, null::numeric, 60, '2026-11-15', true),
  ('bargarh-handloom-collective', 'dress-materials', 'Bandha Cotton Dress Material', 'bandha-cotton-dress-material', 'Unstitched three-piece set: 2.5 m ikat top fabric, 2.5 m plain bottom and a matching 2.25 m dupatta.', 'Cotton', 'Bandha (ikat)', 2450, 2800, 84, '2026-12-09', false),
  ('nuapatna-weaves-studio', 'dress-materials', 'Silk Cotton Dress Material', 'silk-cotton-dress-material', 'Unstitched silk-cotton set with a woven border on the top fabric and an ikat dupatta.', 'Silk Cotton', 'Bandha (ikat)', 3900, null::numeric, 58, '2026-12-04', false),
  ('koshal-kala-studio', 'kurtis', 'Straight Ikat Kurti', 'straight-ikat-kurti', 'Straight-cut kurti in handwoven Sambalpuri cotton, with a mandarin collar and three-quarter sleeves.', 'Cotton', 'Bandha (ikat)', 1650, 1950, 90, '2026-12-12', false),
  ('koshal-kala-studio', 'kurtis', 'A-line Pasapalli Kurti', 'a-line-pasapalli-kurti', 'A-line kurti with a Pasapalli yoke and side pockets, cut from Barpali cotton.', 'Cotton', 'Pasapalli', 1890, null::numeric, 74, '2026-12-07', false),
  ('koshal-kala-studio', 'kurtis', 'Festive Silk Cotton Kurti', 'festive-silk-cotton-kurti', 'Silk-cotton kurti with an ikat panel and gold-toned border at the hem, for festive evenings.', 'Silk Cotton', 'Bandha (ikat)', 2350, 2600, 66, '2026-12-14', false),
  ('nuapatna-weaves-studio', 'dupattas', 'Ikat Silk Dupatta', 'ikat-silk-dupatta', 'Lightweight silk dupatta with an all-over ikat pattern and tasselled ends.', 'Mulberry Silk', 'Bandha (ikat)', 2950, null::numeric, 72, '2026-12-08', true),
  ('bargarh-handloom-collective', 'dupattas', 'Cotton Bandha Dupatta', 'cotton-bandha-dupatta', 'Soft cotton dupatta with a bandha body and woven border.', 'Cotton', 'Bandha (ikat)', 1150, 1300, 68, '2026-12-03', false),
  ('koshal-kala-studio', 'men-kurtas', 'Men''s Ikat Cotton Kurta', 'mens-ikat-cotton-kurta', 'Regular-fit kurta in handwoven cotton with an ikat placket, for festivals and family functions.', 'Cotton', 'Bandha (ikat)', 2250, null::numeric, 78, '2026-12-10', false),
  ('koshal-kala-studio', 'men-shirts', 'Sambalpuri Half-sleeve Shirt', 'sambalpuri-half-sleeve-shirt', 'Half-sleeve shirt in breathable Sambalpuri cotton with a subtle ikat weave.', 'Cotton', 'Bandha (ikat)', 1450, 1700, 82, '2026-12-05', false),
  ('barpali-ikat-house', 'men-stoles', 'Pasapalli Cotton Stole', 'pasapalli-cotton-stole', 'A Pasapalli stole that pairs with kurtas and jackets.', 'Cotton', 'Pasapalli', 850, null::numeric, 55, '2026-11-29', false),
  ('koshal-kala-studio', 'cushion-covers', 'Ikat Cushion Covers, Set of Two', 'ikat-cushion-covers-set-of-two', '16 x 16 inch cushion covers in handwoven ikat cotton with a concealed zip.', 'Cotton', 'Bandha (ikat)', 1200, null::numeric, 50, '2026-11-27', false),
  ('barpali-ikat-house', 'bed-linen', 'Sambalpuri Double Bedsheet', 'sambalpuri-double-bedsheet', 'Double bedsheet in heavy handloom cotton with two matching pillow covers.', 'Cotton', 'Bandha (ikat)', 3400, 3800, 52, '2026-11-23', false),
  ('bargarh-handloom-collective', 'cotton-sarees', 'Indigo Tribal Motif Saree', 'indigo-tribal-motif-saree', 'Indigo cotton saree with tribal figures in the pallu, tied and dyed by hand before weaving.', 'Cotton', 'Bandha (ikat)', 4600, null::numeric, 62, '2026-11-20', false),
  ('sonepur-silk-looms', 'bomkai-sarees', 'Cotton Bomkai Saree', 'cotton-bomkai-saree', 'Everyday Bomkai in fine cotton, with a woven border and a contrasting pallu.', 'Cotton', 'Bomkai', 5900, 6500, 64, '2026-12-02', false),
  ('nuapatna-weaves-studio', 'men-stoles', 'Khandua Silk Stole', 'khandua-silk-stole', 'Khandua silk stole with a fine temple border.', 'Mulberry Silk', 'Khandua', 1850, null::numeric, 45, '2026-11-18', true),
  ('barpali-ikat-house', 'dress-materials', 'Pasapalli Dress Material', 'pasapalli-dress-material', 'Unstitched set with a Pasapalli top fabric, a plain bottom and an ikat dupatta.', 'Cotton', 'Pasapalli', 2650, null::numeric, 57, '2026-11-30', false)
) as s (vendor_slug, category_slug, name, slug, description, fabric, weave, base_price, mrp, popularity, listed_on, is_silk)
join public.vendors v on v.slug = s.vendor_slug::extensions.citext
join public.categories c on c.slug = s.category_slug::extensions.citext
on conflict (vendor_id, slug) do nothing;

-- One variant per colour, or per colour and size for stitched garments.
insert into public.product_variants (product_id, sku, colour, size, price, stock, sort_order)
select p.id, s.sku, s.colour, s.size, p.base_price, s.stock, s.sort_order
from (values
  ('bargarh-handloom-collective', 'maroon-bandha-cotton-saree', 'SBP-001-MAROON', 'Maroon', null::text, 6, 1),
  ('bargarh-handloom-collective', 'maroon-bandha-cotton-saree', 'SBP-001-BLACK', 'Black', null::text, 3, 2),
  ('sonepur-silk-looms', 'kumbha-border-pata-saree', 'SBP-002-RED', 'Red', null::text, 2, 1),
  ('sonepur-silk-looms', 'kumbha-border-pata-saree', 'SBP-002-MUSTARD', 'Mustard', null::text, 1, 2),
  ('sonepur-silk-looms', 'sonepuri-bomkai-silk-saree', 'SBP-003-MAROON', 'Maroon', null::text, 1, 1),
  ('sonepur-silk-looms', 'sonepuri-bomkai-silk-saree', 'SBP-003-GREEN', 'Green', null::text, 2, 2),
  ('barpali-ikat-house', 'black-and-white-pasapalli-saree', 'SBP-004-BLACK', 'Black', null::text, 5, 1),
  ('barpali-ikat-house', 'pasapalli-silk-saree-in-indigo', 'SBP-005-INDIGO', 'Indigo', null::text, 2, 1),
  ('bargarh-handloom-collective', 'mustard-sachipar-cotton-saree', 'SBP-006-MUSTARD', 'Mustard', null::text, 4, 1),
  ('bargarh-handloom-collective', 'mustard-sachipar-cotton-saree', 'SBP-006-PINK', 'Pink', null::text, 3, 2),
  ('nuapatna-weaves-studio', 'khandua-silk-saree', 'SBP-007-RED', 'Red', null::text, 2, 1),
  ('nuapatna-weaves-studio', 'khandua-silk-saree', 'SBP-007-IVORY', 'Ivory', null::text, 1, 2),
  ('sonepur-silk-looms', 'tussar-ikat-saree', 'SBP-008-IVORY', 'Ivory', null::text, 0, 1),
  ('bargarh-handloom-collective', 'bandha-cotton-dress-material', 'SBP-009-MAROON', 'Maroon', null::text, 5, 1),
  ('bargarh-handloom-collective', 'bandha-cotton-dress-material', 'SBP-009-INDIGO', 'Indigo', null::text, 4, 2),
  ('bargarh-handloom-collective', 'bandha-cotton-dress-material', 'SBP-009-GREEN', 'Green', null::text, 2, 3),
  ('nuapatna-weaves-studio', 'silk-cotton-dress-material', 'SBP-010-PINK', 'Pink', null::text, 3, 1),
  ('nuapatna-weaves-studio', 'silk-cotton-dress-material', 'SBP-010-MUSTARD', 'Mustard', null::text, 2, 2),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-MAROON-S', 'Maroon', 'S', 4, 1),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-MAROON-M', 'Maroon', 'M', 4, 2),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-MAROON-L', 'Maroon', 'L', 4, 3),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-MAROON-XL', 'Maroon', 'XL', 0, 4),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-INDIGO-S', 'Indigo', 'S', 4, 5),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-INDIGO-M', 'Indigo', 'M', 4, 6),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-INDIGO-L', 'Indigo', 'L', 4, 7),
  ('koshal-kala-studio', 'straight-ikat-kurti', 'SBP-011-INDIGO-XL', 'Indigo', 'XL', 0, 8),
  ('koshal-kala-studio', 'a-line-pasapalli-kurti', 'SBP-012-BLACK-S', 'Black', 'S', 3, 1),
  ('koshal-kala-studio', 'a-line-pasapalli-kurti', 'SBP-012-BLACK-M', 'Black', 'M', 3, 2),
  ('koshal-kala-studio', 'a-line-pasapalli-kurti', 'SBP-012-BLACK-L', 'Black', 'L', 3, 3),
  ('koshal-kala-studio', 'a-line-pasapalli-kurti', 'SBP-012-BLACK-XL', 'Black', 'XL', 0, 4),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-RED-S', 'Red', 'S', 2, 1),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-RED-M', 'Red', 'M', 2, 2),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-RED-L', 'Red', 'L', 2, 3),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-RED-XL', 'Red', 'XL', 0, 4),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-GREEN-S', 'Green', 'S', 2, 5),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-GREEN-M', 'Green', 'M', 2, 6),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-GREEN-L', 'Green', 'L', 2, 7),
  ('koshal-kala-studio', 'festive-silk-cotton-kurti', 'SBP-013-GREEN-XL', 'Green', 'XL', 0, 8),
  ('nuapatna-weaves-studio', 'ikat-silk-dupatta', 'SBP-014-PINK', 'Pink', null::text, 4, 1),
  ('nuapatna-weaves-studio', 'ikat-silk-dupatta', 'SBP-014-MAROON', 'Maroon', null::text, 2, 2),
  ('bargarh-handloom-collective', 'cotton-bandha-dupatta', 'SBP-015-INDIGO', 'Indigo', null::text, 6, 1),
  ('bargarh-handloom-collective', 'cotton-bandha-dupatta', 'SBP-015-MUSTARD', 'Mustard', null::text, 5, 2),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-IVORY-S', 'Ivory', 'S', 3, 1),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-IVORY-M', 'Ivory', 'M', 3, 2),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-IVORY-L', 'Ivory', 'L', 3, 3),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-IVORY-XL', 'Ivory', 'XL', 0, 4),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-INDIGO-S', 'Indigo', 'S', 3, 5),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-INDIGO-M', 'Indigo', 'M', 3, 6),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-INDIGO-L', 'Indigo', 'L', 3, 7),
  ('koshal-kala-studio', 'mens-ikat-cotton-kurta', 'SBP-016-INDIGO-XL', 'Indigo', 'XL', 0, 8),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-MAROON-S', 'Maroon', 'S', 4, 1),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-MAROON-M', 'Maroon', 'M', 4, 2),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-MAROON-L', 'Maroon', 'L', 4, 3),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-MAROON-XL', 'Maroon', 'XL', 0, 4),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-BLACK-S', 'Black', 'S', 4, 5),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-BLACK-M', 'Black', 'M', 4, 6),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-BLACK-L', 'Black', 'L', 4, 7),
  ('koshal-kala-studio', 'sambalpuri-half-sleeve-shirt', 'SBP-017-BLACK-XL', 'Black', 'XL', 0, 8),
  ('barpali-ikat-house', 'pasapalli-cotton-stole', 'SBP-018-BLACK', 'Black', null::text, 6, 1),
  ('barpali-ikat-house', 'pasapalli-cotton-stole', 'SBP-018-MAROON', 'Maroon', null::text, 2, 2),
  ('koshal-kala-studio', 'ikat-cushion-covers-set-of-two', 'SBP-019-MAROON', 'Maroon', null::text, 8, 1),
  ('koshal-kala-studio', 'ikat-cushion-covers-set-of-two', 'SBP-019-INDIGO', 'Indigo', null::text, 6, 2),
  ('barpali-ikat-house', 'sambalpuri-double-bedsheet', 'SBP-020-GREEN', 'Green', null::text, 3, 1),
  ('barpali-ikat-house', 'sambalpuri-double-bedsheet', 'SBP-020-MUSTARD', 'Mustard', null::text, 2, 2),
  ('bargarh-handloom-collective', 'indigo-tribal-motif-saree', 'SBP-021-INDIGO', 'Indigo', null::text, 3, 1),
  ('sonepur-silk-looms', 'cotton-bomkai-saree', 'SBP-022-PINK', 'Pink', null::text, 2, 1),
  ('sonepur-silk-looms', 'cotton-bomkai-saree', 'SBP-022-BLACK', 'Black', null::text, 2, 2),
  ('nuapatna-weaves-studio', 'khandua-silk-stole', 'SBP-023-MUSTARD', 'Mustard', null::text, 3, 1),
  ('barpali-ikat-house', 'pasapalli-dress-material', 'SBP-024-MAROON', 'Maroon', null::text, 3, 1),
  ('barpali-ikat-house', 'pasapalli-dress-material', 'SBP-024-BLACK', 'Black', null::text, 2, 2)
) as s (vendor_slug, product_slug, sku, colour, size, stock, sort_order)
join public.vendors v on v.slug = s.vendor_slug::extensions.citext
join public.products p on p.vendor_id = v.id and p.slug = s.product_slug::extensions.citext
on conflict (sku) do nothing;

insert into public.seasonal_edit_products (edit_id, product_id)
select e.id, p.id
from (values
  ('festive', 'bargarh-handloom-collective', 'maroon-bandha-cotton-saree'),
  ('everyday', 'bargarh-handloom-collective', 'maroon-bandha-cotton-saree'),
  ('festive', 'sonepur-silk-looms', 'kumbha-border-pata-saree'),
  ('wedding', 'sonepur-silk-looms', 'kumbha-border-pata-saree'),
  ('wedding', 'sonepur-silk-looms', 'sonepuri-bomkai-silk-saree'),
  ('everyday', 'barpali-ikat-house', 'black-and-white-pasapalli-saree'),
  ('wedding', 'barpali-ikat-house', 'pasapalli-silk-saree-in-indigo'),
  ('festive', 'barpali-ikat-house', 'pasapalli-silk-saree-in-indigo'),
  ('everyday', 'bargarh-handloom-collective', 'mustard-sachipar-cotton-saree'),
  ('festive', 'nuapatna-weaves-studio', 'khandua-silk-saree'),
  ('everyday', 'bargarh-handloom-collective', 'bandha-cotton-dress-material'),
  ('festive', 'nuapatna-weaves-studio', 'silk-cotton-dress-material'),
  ('everyday', 'koshal-kala-studio', 'straight-ikat-kurti'),
  ('festive', 'koshal-kala-studio', 'festive-silk-cotton-kurti'),
  ('festive', 'nuapatna-weaves-studio', 'ikat-silk-dupatta'),
  ('everyday', 'bargarh-handloom-collective', 'cotton-bandha-dupatta'),
  ('festive', 'koshal-kala-studio', 'mens-ikat-cotton-kurta'),
  ('everyday', 'koshal-kala-studio', 'sambalpuri-half-sleeve-shirt'),
  ('everyday', 'sonepur-silk-looms', 'cotton-bomkai-saree')
) as s (edit_slug, vendor_slug, product_slug)
join public.seasonal_edits e on e.slug = s.edit_slug::extensions.citext
join public.vendors v on v.slug = s.vendor_slug::extensions.citext
join public.products p on p.vendor_id = v.id and p.slug = s.product_slug::extensions.citext
on conflict do nothing;

insert into public.promo_banners
  (slug, eyebrow, title, subtitle, cta_label, target_type, target_id, sort_order)
values
  ('festive', 'Festive edit', 'Woven for the festive season', 'Silk Bomkai and bandha sarees from Sonepur and Bargarh', 'Shop the edit', 'edit',
   (select id from public.seasonal_edits where slug = 'festive'), 1),
  ('pasapalli', 'Heritage weave', 'The Pasapalli chessboard', 'A dice-game motif, tie-dyed by hand', 'Explore Pasapalli', 'category',
   (select id from public.categories where slug = 'pasapalli-sarees'), 2),
  ('sonepur', 'Meet the weavers', 'Sonepur Silk Looms', 'Temple borders, three generations on the pit loom', 'Visit storefront', 'vendor',
   (select id from public.vendors where slug = 'sonepur-silk-looms'), 3)
on conflict (slug) do nothing;
