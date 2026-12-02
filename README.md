# Sweet Factory

Universal native iPhone and iPad game. Open `PetalWorks.xcodeproj` and select the **PetalWorks** scheme. Requires Xcode with iOS 17.5+ SDK support. No packages or downloads are needed.

## Implemented product

- An immediately working candy workshop with a conveyor illustration, independent production lines and visible mixing, baking and cooling phases.
- Eight discoverable recipes. Merge two matching sweets to create the next recipe and unlock it for production. Inventory persists and is consumed by merges and packing.
- Timestamp-based offline production and continuous factory income. Reopening reconciles saved state once; repeat reconciliation is idempotent. Backward device clock changes pause progress until the saved timestamp is reached.
- Three upgrade branches: faster recipe cycles, up to four independent conveyors and quicker packing for future orders. Earned game coins also buy three workshop colors. No real currency, payments, advertising or external exchange.
- The first launch follows a jelly from the mold to the rollers and into its first order. The artwork follows finger movement in either direction. Back, Next and Skip work without a swipe, and Reduce Motion switches to still scenes. Completing or skipping the introduction marks it as seen.
- The order desk presents a physical-style ticket with samples and per-flavor targets. The editable diorama shows individual rollers, moving batches, an active packing press and separate trays for wrapped packs and rejects. Two saved lines open in a full-screen blueprint comparison.
- The active line has original mechanical effects and an optional music loop. Settings controls them separately. Silent simulator QA disables playback.
- Workshop → Jelly contracts opens 100 contracts in ten workshops and a weekly shared floor plan, refreshed on Mondays at 00:00 UTC. Each contract has three fruit targets, a floor-area limit, a required ingredient order and a production window.
- Tap a direction, then a floor tile to lay a belt. Step through production one second at a time or simulate the full window. The results show packs per minute, idle time, blocked time and rejected batches. Save two line layouts per contract to compare their floor plans and results. Meeting all three targets earns factory coins. A shipment without rejects earns a star and a one-time bonus.
- Shop order board, daily orders and one serial packing queue. Orders reserve inventory, become ready at their packing timestamps and require delivery before a deadline. Expired parcels return reserved sweets exactly once. Daily offers refresh at midnight UTC.
- Sweet Week collection challenge during days 1–7 of each month, with a scheduled next start date and a single completion claim. Calendar, progress and outcomes are local.
- Atomic versioned local JSON ledger in Application Support, previous-save backup, validation and recovery notices. Optional private CloudKit snapshots include explicit selection when devices diverge; currencies are never added across saves.
- Small, medium and large Home Screen widgets plus rectangular, circular and inline Lock Screen widgets. Shared App Group snapshots, offline projections, event timelines, system timer progress and deep links to the order board. No Live Activity, following the individual specification.
- Explained opt-in local notifications for parcel readiness and the next Sweet Week. Denied permission leaves every game function usable and offers a Settings link.
- The app and widget cover US, UK, Canadian and Australian English, French (France and Canada), German, Italian, Dutch, Japanese, Korean, Swedish, Danish, Norwegian Bokmål, Finnish and Spanish. The app follows the device or per-app language and falls back to US English. Dynamic text styles, adaptive grids, scrollable content, meaningful icon labels, high-contrast plum controls and native VoiceOver semantics.
- Original generated 1024px app icon. One combined model/UI test file and no third-party frameworks.

## Identity and signing

Application: `com.sweetfactory.app`  
Widget: `com.sweetfactory.app.glance`  
App Group: `group.com.sweetfactory.app`  
CloudKit: `iCloud.com.sweetfactory.app`  
Version: 1.2.3 (17), configurations Sketch / Glaze.

Local simulator builds can use `CODE_SIGNING_ALLOWED=NO`. To install on physical devices, choose a development team, provision the identifiers and App Group/CloudKit container, and enable its production schema before distribution. No publishing or paid action has been performed. Simulator Settings honestly reports that iCloud requires a signed device build.

The widget extension is required by WidgetKit and is the Apple SDK exception to the brief's one-target wording. The only additional target is the QA test runner. APNs and `remote-notification` are declared as requested; no remote sender or realtime delivery promise exists. No unused camera, microphone, photo, health, location or calendar permission is declared. See `QA/APPLE-SERVICES.md` for primary Apple references and limitations.

## Artifacts and evidence

Builds and test result bundles are under `Build/` and `QA/`, isolated to this product. `REPORT.md` records final verified results. `STORE-METADATA.json` contains localized store copy and keywords. `QA/ICON.md` records the generated icon prompt and asset path. The portable source delivery excludes DerivedData, user data and machine-specific build logs.

Run UI QA only by passing `QA/foreground.sh` to the factory's `gf/genesis/simulator_pool.py` with an available template UDID. The script uses `GF_SIMULATOR_UDID` for device commands, disables parallel testing and exports screenshots/save evidence before the disposable simulator is released. Never run the foreground script directly against a shared simulator.


For contract acceptance, run `QA/contracts-qa.sh` through the same simulator pool, once per device family. Pass an evidence label such as `iPhone` or `iPad` as the script’s argument. This suite checks the campaign and weekly rollover, edits a jelly line and ships its contract, and repeats packing and delivery of a regular order. Evidence goes to `QA/contracts/`.


Run the diorama and onboarding suite with `QA/diorama-qa.sh` through the same simulator pool. The script accepts an evidence label and, optionally, the companion template UDID and its label. It runs the legacy checks and the contract journey, records the iPhone onboarding, and exports attachments to `QA/diorama/`.
