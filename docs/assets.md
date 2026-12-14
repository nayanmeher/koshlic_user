# Koshalic customer app: assets

Where bundled files live, how they are named, and how to add one.
`test/assets/asset_conventions_test.dart` checks the folders, the registration in
`pubspec.yaml` and the file names below, so a misnamed file fails `flutter test`.

## 1. Folders

| Folder | Contains | Registered in `pubspec.yaml` as |
|---|---|---|
| `assets/fonts/` | Bundled font files and their licences | `flutter: fonts:` (one entry per file) |
| `assets/images/` | Photography and illustrations: onboarding, placeholders, brand imagery | `assets/images/` |
| `assets/icons/` | Raster icons the Material icon set doesn't cover, such as brand marks | `assets/icons/` |
| `assets/patterns/` | Textile textures and motifs (Ikat, Sambalpuri borders) used as decoration | `assets/patterns/` |

The image, icon and pattern folders are registered as whole folders, so a new file is bundled
without editing `pubspec.yaml`. Subfolders are **not** included automatically, except the density
folders `2.0x/` and `3.0x/`. Keep each folder flat.

Product and vendor photos are not bundled. They will come from the backend by URL
(`ProductImage(imageUrl: ...)`); only images that ship with the app go in `assets/`.

## 2. Required fonts

The design system (`lib/core/theme/app_typography.dart`) uses two families, bundled so text looks
the same offline and in tests:

| Family (`fontFamily`) | Use | Files | Licence |
|---|---|---|---|
| `PlayfairDisplay` | Headings and display text | `PlayfairDisplay-Variable.ttf`, `PlayfairDisplay-Italic-Variable.ttf` | `OFL-PlayfairDisplay.txt` |
| `Inter` | Body text, labels, buttons | `Inter-Variable.ttf` | `OFL-Inter.txt` |

These are variable fonts: one file covers every weight, selected with `FontVariation.weight(...)`
in `AppTypography`. Don't add static per-weight files alongside them.

Rules for fonts:

- Only fonts under an open licence (SIL OFL or Apache 2.0) from the official source, with the licence
  file committed next to the font as `OFL-<Family>.txt` (or `LICENSE-<Family>.txt`).
- Font file names keep the upstream PascalCase form: `<Family>[-<Style>]-Variable.ttf`,
  for example `Inter-Variable.ttf`. This is the one exception to the lowercase rule below.
- Every font file must be listed under `flutter: fonts:` in `pubspec.yaml`, and the family name there
  must match the constant in `AppTypography`.

## 3. Naming images, icons and patterns

File names are lowercase `snake_case`: letters, digits and underscores, starting with a letter.
The first word says what the file is for, so related files sort together:

```
<context>_<subject>[_<variant>].<ext>
```

| Folder | Pattern | Examples |
|---|---|---|
| `images/` | `<screen or context>_<subject>` | `onboarding_heritage.webp`, `onboarding_vendors.webp`, `placeholder_product.webp`, `brand_logo_full.png` |
| `icons/` | `icon_<name>` | `icon_handloom.png`, `icon_gi_tag.png` |
| `patterns/` | `pattern_<motif>[_<variant>]` | `pattern_ikat_border.png`, `pattern_kumbha_motif.png` |

Avoid spaces, hyphens, capitals, dates and words like `final` or `new` in file names.

## 4. Formats and sizes

- **Photography:** WebP (quality about 80). JPEG only if WebP isn't available from the source.
- **Icons, logos and patterns:** PNG with transparency. Patterns that tile should be seamless.
- **SVG** needs the `flutter_svg` package, which isn't a dependency yet. Ask before adding it.
- **Density variants:** put the 1x file in the folder and the larger versions in `2.0x/` and `3.0x/`
  with the **same name**. Flutter picks the right one for the screen:

  ```
  assets/icons/icon_handloom.png        (24 × 24)
  assets/icons/2.0x/icon_handloom.png   (48 × 48)
  assets/icons/3.0x/icon_handloom.png   (72 × 72)
  ```

- Full-screen photos: at most 1440 px on the long edge and under 300 KB each. Most Android
  phones are about 1080 px wide, so larger files only make the APK bigger.

## 5. Adding an asset

1. Check the licence: owner-provided, commissioned, or openly licensed for commercial use. Record
   the source of anything that isn't the owner's in the pull request.
2. Name it as in section 3 and put it in the right folder (and the density folders if needed).
3. Reference it by its path string, for example `ProductImage(assetPath: 'assets/images/onboarding_heritage.webp')`.
   If a path is used in more than one place, add a constant for it in `lib/core/constants/`.
4. Give meaningful images a `semanticLabel`. Pass `excludeFromSemantics: true` for decoration.
5. Run `flutter test`: the asset conventions test checks the name and folder.
6. When a folder gets its first real file, delete its `.gitkeep`: registered folders are bundled
   whole, so the placeholder ships in the APK until then (0 bytes).
