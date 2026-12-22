# Template

A small app, **Trailhead**, and the whole screenshot pipeline around it. Clone it, run one command, and get App Store
screenshots in English and Spanish. Then replace Trailhead with your app.

```sh
cd Template
bundle install
bundle exec fastlane screenshots
open fastlane/screenshots
```

You need Xcode 16 or later and an iPhone simulator. The default is `iPhone 18 Pro Max`. Use another one with
`SCREENSHOT_DEVICE="iPhone 16 Pro Max" bundle exec fastlane screenshots`.

## What's inside

| Path | What it is |
| :--- | :--- |
| `SampleApp/` | Trailhead, the app being screenshotted. Demo data only, translated with a String Catalog. Frames compiles these files too (all but `TrailheadApp.swift`), so its pages can show the app's real views. |
| `SampleAppSnapshots/` | The snapshot UI test: it navigates the app and calls `snapshot("01-List")`. Uses fastlane's `SnapshotHelper.swift`. |
| `Frames/` | The screenshot designer. `Styles/` holds the three looks (sober, human, bold), `Pages.swift` picks one and shares the building blocks, `Frames.xcstrings` holds the captions, and `ScreenshotRenderer.swift` turns the pages into PNGs. |
| `fastlane/` | `Snapfile` (devices and languages), `Fastfile` (the `capture`, `frame`, `screenshots` and `upload` lanes). |

## The lanes

```
capture   SampleAppSnapshots on the simulator      → fastlane/raw-screenshots/<language>/<device>-01-List.png …
frame     Frames, launched once per language       → fastlane/screenshots/<language>/iPhone 6.9-01.png
upload    upload_to_app_store, screenshots only     → App Store Connect
```

`frame` frames every language that `capture` produced. `frame languages:es-ES` does just one, and
`frame style:sober` (or `human`, `bold`, the default) picks the look. `screenshots style:human` passes it on.

## Make it yours

1. **Your app.** Add a UI test target like `SampleAppSnapshots` to your project, with `SnapshotHelper.swift`, and
   take a `snapshot("NN-Name")` of each screen. Navigate by accessibility identifier, not by text, so the same
   test works in every language. Point `project` and `scheme` in the `Snapfile` at it.
2. **Your languages.** List them in the `Snapfile`, and translate the captions in `Frames/Frames.xcstrings`. Words in
   `**bold**` are drawn in the accent color.
3. **Your design.** Start from the style closest to yours in `Frames/Styles/`. To show your app's real views in the pages, add your view files to
   the Frames target too (or import them from a Swift package). Run the Frames scheme to see every page in a gallery. Add
   `-RawScreenshots /path/to/Template/fastlane/raw-screenshots` to the scheme's launch arguments to design with
   your real captures.
4. **More sizes.** Add a case to `ScreenshotSet` (an iPad, say) with its pixel size. The renderer draws every set
   on any simulator.
5. **Upload.** Set your bundle ID in `fastlane/Appfile`, set up
   [App Store Connect API keys](https://docs.fastlane.tools/app-store-connect-api/), then run `bundle exec fastlane upload`.
