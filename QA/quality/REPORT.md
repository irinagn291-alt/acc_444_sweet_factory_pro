# Sweet Factory — Quality audit

The live iPhone Workshop capture uses US English and the installed build from the previous acceptance run. The line produced a berry jelly before capture. The simulator save recorded 128.84 coins, shown as 129, and one item in stock.

- [Workshop, iPhone, en-US](iphone-workshop-en-US.png)
- [Captured state](iphone-workshop-state.txt)
- [Existing gameplay overview](../diorama/overview.png) and [reverse-swipe onboarding recording](../diorama/iPhone-verified-onboarding.mp4)
- [Existing German order desk](../diorama/screens/iphone-locale-de-DE.png) and [Japanese order desk](../diorama/screens/iphone-locale-ja-JP.png)

The quality revision added an illustrated jaw dial and a state lamp to the packer. It also adds five original mechanical cues and an optional 12-second music loop for the running line. Effects and music have separate controls. Simulator QA suppresses both and does not change the Mac's volume. The included WAV masters can be regenerated offline with `QA/generate-workshop-audio.py`.

The Tier‑1 matrix and Spanish use the same content IDs and the exact name Sweet Factory. The [source audit](source-audit.log) checks all 260 keys for locale coverage and rejects unreviewed source-equivalent strings in non-English locales. The reviewed sample covers 29 onboarding, workshop, recipe and flow labels. The import review now describes the actual file workflow and the exporter reports completion in Settings.

## Focused iPad retest

The final build ran only the export regression on the disposable iPad Pro. **1/1 test passed**. It opened the system exporter, saved the file, verified that the picker closed and Settings displayed “File exported,” reopened the same file from Files, reviewed the imported save, kept the device's existing save, and opened the editor. The foreground script independently found and decoded `Sweet Factory - Records.json`.

- [Export completed and picker dismissed](ipad-export-dismissed.png)
- [Import review and updated action label](ipad-import-reviewed.png)
- [Packer dial and full menu label](ipad-packer-label.png)
- [XCTest summary](iPad-quality-summary.json), [saved-file verification](iPad-quality-export.log) and [compiled localization audit](iPad-quality-brand.log)
- [Bundled audio master comparison](bundled-audio.log)

The previously passing gameplay, onboarding and language suites were reused. Previous limitations on Lock Screen widget placement, delivered notification banners, and signed physical-device operation still apply. The Home Screen icon artwork has the same SHA-256 as in the previous review.

## Packer label on a narrow iPhone

The focused retest passed 1/1 on a disposable iPhone 17e with iOS 27.2 and US English. The editor was 390 pt wide. Both labels fit on one line beside the tool icons in the actual editor. XCTest opened the menu and selected Rapid. The accessible name changed from “Packer: Compact” to “Packer: Rapid,” and area usage changed from 7/14 to 9/14.

- [Compact screenshot](iphone-narrow-packer-compact.png) and [Rapid screenshot](iphone-narrow-packer-rapid.png)
- [Focused XCTest summary](iPhone-narrow-restore-retest-summary.json)

## Restore from the exported JSON

The same run exported a fresh factory with one recipe, unlocked Peach drop, reopened the actual `Sweet Factory - Records.json` in the system Files picker, and chose “Use imported save.” The review showed 141 coins on the disposable device and 126 in the file. The recipe book returned to 1/8 discovered, and Peach drop stayed locked after terminating and relaunching the app. A separate check read the exported envelope and the relaunched local save and confirmed recipe ID 0 and matching production-line IDs.

The first run reached the import review but the test stopped at a status row outside the phone’s visible area. The retest scrolled the Settings review into view and exercised the actual apply action. The prior focused iPad result still covers exporting, picker dismissal and the “Keep this device” branch.

- [Peach drop unlocked before restore](iphone-restore-mutated.png), [import review](iphone-restore-apply.png), and [restored recipe book after relaunch](iphone-restore-persisted.png)
- [JSON state comparison](iPhone-narrow-restore-retest-state.log) and [focused test log](iPhone-narrow-restore-retest.log)

## Offline audio verification

A 12 ms smooth envelope on either side of the loop gives the player a zero-to-zero join. The five effects keep their short attacks and each starts and ends at digital zero. The decoder measured no clipped samples. The effects peak at −16.40 to −11.34 dBFS and their RMS is 7.46–11.65 dB above the music. The music peaks at −24.29 dBFS. The last and first milliseconds around the music seam peak at −84.29 and −90.31 dBFS respectively.

The same gate used by playback passed 12 offline assertions covering the effect switch, music switch, running and paused states, and the `-silent-qa` launch override. AVFoundation decoded all six WAVs from the rebuilt app into memory and verified that their bytes match the source masters. Mac output, physical-device listening and perceived loudness are outside this check. [Bundled audio decode and mute results](offline-audio-bundled.log).

