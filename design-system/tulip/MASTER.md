# Tulip design system (master) - v2 "Vibrant Market"

Source of truth for UI decisions. Tokens live in code; this file explains the rules.

- Colors: `lib/utils/theme/color_manager.dart`
- Spacing, radius, motion, surfaces, gradients: `lib/core/widgets/app_design.dart`
- Motion building blocks: `lib/core/widgets/motion.dart`
- Material theme (light + dark): `lib/utils/theme/theme_manager.dart`

## Direction

E-commerce storefront for shoppers in Kuwait. Arabic-first (RTL), vibrant and block-based, rich motion.
Dials: variance 7, motion 8, density 4.

## Color

- `ColorManager.primaryColor` is the brand accent, set at runtime from SystemSettings. Use it for
  indicators, focus rings, icons, tints and glows.
- `ColorManager.primaryStrong` is derived automatically: the brand darkened until white text reaches
  4.5:1. Use it for every filled surface that carries text (buttons, hero headers, nav indicator,
  selected chips), with `ColorManager.onPrimary` (white) on top.
- `AppDesign.brandGradient()` provides hero headers and primary CTAs. Both gradient stops keep white text readable.
- Brand-colored text on a surface: `AppDesign.accentText(context)`.
- Neutrals: `strongText`, `mutedText`, `surface`, `surfaceMuted`, `borderColor`, `softSurface` (brand tint).
- Sale uses a red-to-rose gradient (`SaleTag`), success is green, rating is amber.
- Shadows are two-layer (slate contact plus faint brand ambient). CTAs use `brandShadow()`.

## Shape lock

| Token | Value | Use |
|---|---|---|
| `radiusSm` | 12 | images inside cards, badges, icon tiles |
| `radiusMd` | 16 | inputs, chips, product images |
| `radiusLg` | 22 | cards |
| `radiusXl` | 28 | sheets, dialogs, banners, hero bottoms |
| `radiusPill` | 999 | all buttons, floating nav, search |

## Type (Tajawal)

- Minimum 12px (count badges excepted). Body text is 14–16px.
- Hero titles: 27–30px, w900, white on gradient. Section titles: 19px, w900, with a gradient accent bar.
- Prices: w900 with tabular figures. Totals animate with `AnimatedNumber`.

## Layout

- 16px gutter. Touch targets are at least 44px. Controls are 54px.
- Screens with `AppBarWidget` must not add an AppBar: the header draws under the status bar.
- The search pill overlaps the header's bottom edge.
- Products appear in two-column grids (`kProductGridCellHeight`) and horizontal rails (`kProductRailCardWidth`).
- If the same product can appear twice on one screen, pass `ItemProduct(hero: false)` on one of them.

## Motion

- Durations: `fast` 150, `normal` 280, `slow` 450, `stagger` 55ms. Curves: `curve` (easeOutCubic) and `spring` (easeOutBack).
- Every widget in `motion.dart` respects reduce-motion. Wrap custom durations in `AppDesign.motion()`.
- Use `Reveal` for staggered entrances, `FloatingBob` for gentle floats, `ShineSweep` on key CTAs,
  `CountBadge` for counters, `AnimatedNumber` for prices, `BurstOnActivate` for celebrations and favorites,
  and `HeroOrbs` behind gradient heroes.
- Route transitions: fade + rise + slight scale (`control_route.dart`).

## Signature components

`AppBarWidget` (gradient hero + search), `BottomBarWidget` (floating pill, sliding indicator, cart badge),
`ItemProduct` (`FavoriteBubble`, `QuickAddButton`, `SaleTag`), `SectionHeader`, `ListingHeader`,
`EmptyState`, `ErrorRetryState`, `OrderStatusBadge`, `ButtonWidget(shine:, icon:)`, `AppTitleBar`,
`AccountHeaderShell`, `AccountSection`/`AccountTile`, `showAppConfirmDialog`, `SheetHandle`.
