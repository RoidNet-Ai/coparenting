# Co-Parent Calendar & Costs

A record of parenting time, handovers, shared expenses and receipts between two homes, kept in one timeline you can export if a dispute needs it.

تقويم الحضانة والمصاريف

## What it is

Two homes need one shared record. This keeps the days, the handover times, the swaps that were agreed, and every shared cost with its receipt, so a conversation about money or time starts from a list instead of a memory. It is a record, not a legal agreement.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.coparenting`
- Repo: `coparenting`
- Version 1.1.0+2. All five ad formats are wired (banner above the bottom
  bar, interstitial after a saved record, app-open on return from
  background, native in the records list labelled as an ad, rewarded for
  5 extra free records); Pro removes all ads. One-time Pro
  `pro_lifetime` 9.99 USD, discount `pro_lifetime_discount`
  6.99 USD shown when the first paywall is closed. Free
  limit 20 records, visible in the app. AdMob ids are pinned
  by CI from the live records named `coparenting`; no store submission before
  Muhammad's APK test.
