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
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
