# Koshalic backend (Supabase)

## Environments and keys

Each environment (dev, staging, prod) is its own Supabase project. The app
reads its settings from `--dart-define` values, kept in one JSON file per
environment under `config/`. Those files are git-ignored; copy the template:

```sh
cp config/example.json config/dev.json   # then fill in the values
flutter run --dart-define-from-file=config/dev.json
```

| Key | Value |
|---|---|
| `APP_ENV` | `dev`, `staging` or `prod` (anything else means `dev`) |
| `SUPABASE_URL` | Project URL, `https://<ref>.supabase.co` |
| `SUPABASE_PUBLISHABLE_KEY` | Publishable key (`sb_publishable_...`) or the legacy anon key |
| `API_BASE_URL` | Optional REST endpoint; empty for now |

Never put the secret or `service_role` key in these files or in the app.
Row Level Security is what protects the data.

Without Supabase keys the app still starts and uses local data:
`SupabaseBootstrap.initialize` returns no client and nothing Supabase-related
is registered in GetIt.

## Code

- `lib/core/config/app_config.dart`: `AppEnvironment` and the Supabase settings.
- `lib/core/services/supabase_bootstrap.dart`: starts the SDK in `main`.
- `lib/app/di/injection.dart`: registers `SupabaseClient` when one exists.
  Feature data sources (`Supabase<Name>RemoteDataSource`) take the client
  from GetIt, following `docs/architecture.md`.

## Database

Migrations live in `supabase/migrations/`, applied in file-name order:

1. `20261215000100_initial_schema.sql`: tables for profiles, vendors,
   categories, products, variants, images, wishlist, bag, addresses, orders
   and order lines, plus a trigger that creates a profile on sign-up.
2. `20261215000200_row_level_security.sql`: RLS on every table. Anyone may
   read active catalogue data; customers see only their own lists and orders;
   vendors manage their own shop and products; admins manage everything.
   Triggers stop non-admins changing a role or a vendor's status.
3. `20261216000100_catalogue_content.sql`: storefront and ranking columns,
   seasonal edits, home banners, the `product-images` bucket, and the
   `catalog_products` view the app lists products from.
4. `20261216000200_addresses_and_orders.sql`: keeps one default address per
   customer, and adds `place_order`, the function that turns a bag into an
   order.

`supabase/seed.sql` adds the sample catalogue (the same 24 products as
`CatalogSampleData`). Run it on the dev project only, after signing in to the
app once: the sample shops are given to the first account. It can be run
again; existing rows are left alone.

Apply them either by pasting each file into the Supabase SQL editor, in order,
or with the Supabase CLI:

```sh
supabase link --project-ref <ref>
supabase db push
```

### Catalogue

With Supabase keys the app reads the catalogue through
`SupabaseCatalogRemoteDataSource` (`features/catalog/data`); without them, and
in tests, it uses the in-memory sample. `catalog_products` has one row per
product on sale, with its vendor name, variants, photos, edits and search text,
so lists, filters, sorting and search are each one request. Filter choices are
worked out from at most 1,000 products (the API's row limit) until T-041 moves
them to the server.

Product photos go in the public `product-images` bucket under
`<vendor id>/<product id>/`, with one `product_images` row each whose
`storage_path` is that path. A product with no photos shows the branded
placeholder.

### Wishlist and bag

With Supabase keys a signed-in customer's wishlist and bag are saved in
`wishlist_items` and `cart_items` (`WishlistRepositoryImpl`,
`CartRepositoryImpl`). Both are built on `core/utils/account_synced.dart`:

- A guest's wishlist and bag stay in memory, and are lost if the app closes.
- Signing in adds them to the account. For a piece in both bags, the larger
  quantity wins.
- Changes show at once and are saved in the background; a failed save is
  undone and the customer is told.
- Signing out clears the device, not the account.
- The account is read when the app starts and at sign-in, so a change made on
  another phone shows the next time the app is opened.

The bag stores variants and quantities only. Prices and stock come from the
catalogue, so quantities shrink to the stock, sold-out lines show "Sold out"
and cost nothing, and lines whose product is off sale are hidden.

### Addresses and orders

Both belong to a signed-in customer; a guest is asked to sign in. They are read
each time their screen opens.

`AddressRepositoryImpl` reads and writes `addresses`. Triggers keep exactly one
default: the first address becomes the default, a new default replaces the old
one, and deleting the default promotes the newest address left.

Orders can't be written from the app directly. Checkout calls the
`place_order` function with an address, the total the customer saw and a
request id. The function reads the saved bag and current prices itself, and:

- refuses with `total_changed` if its total differs from the one shown, and the
  app then reloads the bag;
- copies the address, names and prices into the order, so later changes don't
  alter it;
- removes the ordered pieces from the bag; sold-out ones stay;
- returns the same order if the same request id is sent again.

The delivery fee (Rs 79, free from Rs 999) and the limit of 10 per piece are in
both `place_order` and the app's `Cart` and `CartItem`; change them together.

Until payments exist (Phase 6) every order stays `pending`, shown as "Payment
pending": nothing is charged and stock is not reduced. Don't launch with
checkout in this state.

`supabase/tests/rls_checks.sql` checks all of this, and rolls back what it adds.

## Sign-in (email link or code)

Customers sign in from the Profile tab with their email (`features/auth`).
The first sign-in creates the account, and the session is kept on the device
until they sign out. Phone OTP comes later; it needs an SMS provider.

Supabase emails a sign-in link. Tapping it on the phone opens
`com.koshalic.customer://login-callback`, which the app claims
(`AndroidManifest.xml` on Android, `Info.plist` on iOS), and supabase_flutter completes the sign-in. The
sign-in screen also accepts a 6-digit code, for when the email template
shows one.

One-time setup in the Supabase dashboard: **Authentication → URL
Configuration → Redirect URLs**, add `com.koshalic.customer://login-callback`.

Testing on the emulator with the email open on the Mac: copy the "Sign in"
link from the email, then open it inside the emulator:

```sh
~/Library/Android/sdk/platform-tools/adb shell am start \
  -a android.intent.action.VIEW -d "<paste the link>"
```

On the iOS simulator (the scheme is registered in `ios/Runner/Info.plist`):

```sh
xcrun simctl openurl booted "<paste the link>"
```

Use the same emulator or simulator that asked for the email: the link only
works on the device that requested it. If Gmail wrapped the link as
`https://www.google.com/url?q=...`, use only the part after `q=` up to
`&source=`, and change `%3D` to `=` and `%26` to `&`.

### Before launch: custom SMTP

Supabase's built-in email sender only delivers to the project team's own
addresses, a few emails an hour, and its templates can't be edited. Before
launch, set up custom SMTP (for example Resend, with a domain such as
koshalic.in) under Authentication → Emails → SMTP settings. Then the templates
can include `{{ .Token }}` to send a 6-digit code as well as the link.
