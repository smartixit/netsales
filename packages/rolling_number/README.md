# rolling_number

A reusable Flutter widget for vertically rolling, odometer-style digits.

The package is intentionally independent from NetSales, GetX, ScreenUtil,
localization libraries, and business or currency formatters. It receives an
already-formatted string and only animates its digit glyphs.

## Usage

Add the package to a Flutter application's dependencies and point the path to
this package directory.

    dependencies:
      rolling_number:
        path: ../rolling_number

Set application-wide defaults once:

    RollingNumberScope(
      config: const RollingNumberConfig(
        enabled: true,
        duration: Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      ),
      child: const MyApplication(),
    )

Use the widget only for values where a changing counter is meaningful:

    RollingNumber(
      value: formattedAmount,
      style: Theme.of(context).textTheme.headlineMedium,
    )

A value can override the global settings:

    RollingNumber(
      value: formattedAmount,
      enabled: false,
    )

## Behavior

- Each supported digit rolls vertically on its own.
- Digit transitions use the shortest circular path, including 9 to 0.
- Group separators, decimal marks, signs, currency symbols, suffixes, and other
  non-digit characters remain static.
- The first rendered value is shown without an entrance animation.
- Repeated updates retarget the current transition rather than queueing a long
  sequence of stale values.
- Latin, Arabic-Indic, and Eastern Arabic-Indic decimal digits are supported.
- Tabular figures and measured digit bounds reduce layout movement.
- One complete value is exposed to screen readers; individual digit wheels are
  excluded from the semantics tree.
- The widget respects the platform's reduced-animation accessibility setting.
- No financial value is parsed, calculated, rounded, or reformatted.

## Deliberate exclusions

Do not animate invoice references, phone numbers, dates, OTPs, identifiers,
serials, or numbers that do not represent a changing quantity. The package is
opt-in at each display point.
