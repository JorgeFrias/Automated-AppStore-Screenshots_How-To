# Automated App Store Screenshots

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**App Store screenshots written in SwiftUI.** You design them as views, translate them with your app's own
translations, and render them at the exact App Store sizes, in every language, with one command. No Photoshop, no
Figma, no online tool.

I build every App Store screenshot of [Pocket Pass Manager](https://apps.apple.com/us/app/pocket-pass-manager/id1563839314)
this way: **14 languages, 3 device sizes, 10 pages each. That's 420 screenshots per release, and none of them made by
hand.** Oh boy, it's the best thing I have ever built.

![Pocket Pass Manager App Store screenshots](img/ppm-scrrenshots-hero.jpg)

This repo has two things:

- **This guide:** the idea, how the pipeline works, and the weird problems I had to solve along the way.
- **[A template](Template/) you can clone:** a small sample app plus the whole pipeline. Run one command and you
  get framed screenshots in English and Spanish. Then swap in your own app.

```sh
git clone https://github.com/JorgeFrias/Automated-AppStore-Screenshots_How-To.git
cd Automated-AppStore-Screenshots_How-To/Template
bundle install
bundle exec fastlane screenshots
```

![What the template renders, in English and Spanish](img/template-output.jpg)

### Three styles, same captures

The design is just code, so a new look is a new view, not a new set of files. The template has three, all made from
the same captures and the same translations. Pick one with `bundle exec fastlane frame style:sober` (or `human`,
`bold`).

**Sober**, in the spirit of Linear and Notion: one phone, two sentences, nothing else.

![The sober style](img/style-sober.jpg)

**Human**, in the spirit of Atoms: serif type, soft shapes, and a phone sitting across two pages.

![The human style](img/style-human.jpg)

**Bold** is the one at the top: one landscape across every page, tilted phones, and the app's views popping out.

If human and bold look like one long picture, that's on purpose. **Each is drawn as one wide scene and cut into four
screenshots.** The App Store shows your screenshots side by side, in search results and on your product page. When a
shape or a phone runs off the edge of one, people swipe to see where it goes, and the four read as one story instead
of four separate ads. You still upload four normal PNGs; they just line up. Sober is the opposite on purpose: every
page stands alone, which suits a quiet, product-first look.

## The idea

**Screenshots are just another view.** I already build complex interfaces in SwiftUI that adapt to every language
and every screen size. So why was I designing screenshots in a completely different tool, one language at a time?

So I used SwiftUI to lay out the screenshots too, and made the pipeline do the rest:

```mermaid
flowchart LR
    A[Your app] -->|"1. capture<br/>snapshot UI tests"| B["raw-screenshots/<br/>one folder per language"]
    B -->|"2. frame<br/>Frames app, SwiftUI"| C["screenshots/<br/>App Store pages"]
    C -->|"3. upload<br/>fastlane deliver"| D[App Store Connect]
```

1. **Capture.** `fastlane snapshot` runs a UI test that walks through the app and takes the plain screens, in every
   language.
2. **Frame.** A second app, *Frames*, places those screens inside a device frame, with a background and a
   headline. It's plain SwiftUI, and its captions are translated in a String Catalog like any other app.
3. **Upload.** `fastlane deliver` sends the finished pages to App Store Connect.

When the app changes, I run one command again. When the design changes, I edit a SwiftUI view and run it again. That's
the whole workflow.

## Why I did it

**A tweet took me down a rabbit hole for a week.** A developer posted their very impressive new screenshots, made
with a free online tool. I tried the tool, and I hit the same wall as always.

**My problem with screenshots has always been quality vs. time.** I know how to make impressive ones, but it takes me
ages. I also know how to make fast ones, but the result is crappy at best. These are the options I had used:

| | Quality | Time | The catch |
| :--- | :---: | :---: | :--- |
| **Illustrator / Figma** | High | High | Every language is another copy of the file. Every new feature, layout change or renamed button means updating all of them by hand. |
| **fastlane frameit** | Low | Low | Fully automated and localized, but the design options leave a lot to be desired. |
| **Online tools** | Medium | Medium | Lovely for one language. Then localization turns into clicking through duplicated projects again, inside someone else's templates. |
| **SwiftUI (this)** | High | Low | The setup takes an afternoon. After that, it's one command. |

With Illustrator, screenshots were always out of date, because updating them in every language was never worth it.
Only big teams with designers on hand (or poor interns) can keep them up to date, and even they rarely do.

With frameit, I had an app I had put a lot of care into, and screenshots I couldn't make look as good, because doing
it properly would take longer than coding the app. AAAAARRRGGG! *(exhales in desperation)*

What I wanted was simple: **write a command in the terminal, and forget about it.**

## How it works

The [template](Template/) has all of this working. Here is what each piece does and why.

### 1. Capture the screens

A UI test target, `SampleAppSnapshots`, opens the app and calls `snapshot("01-List")` on each screen worth
showing. `fastlane snapshot` runs it once per language from the [`Snapfile`](Template/fastlane/Snapfile) and saves
`raw-screenshots/<language>/<device>-01-List.png`.

These raw captures are only the app's screens, so they don't go to the App Store. That's why the Snapfile writes them
to `raw-screenshots/` and not to `screenshots/`.

Two rules keep this reliable:

- **Navigate by accessibility identifier, never by text.** `app.buttons["trail.eagle-point"]` works in Spanish,
  Japanese, and any language I add next year. `app.buttons["Eagle Point Summit"]` only works until someone translates
  it.
- **Use demo data that's the same on every run.** The app shows fixed, fictional content in screenshot runs, so
  every capture looks the same and no real account or brand shows up.

### 2. Design the pages in SwiftUI

[`Frames`](Template/Frames/) is a second app in the same project. It's where the design work happens, the work you
would do in Photoshop or Figma. Each style is a file in [`Frames/Styles`](Template/Frames/Styles/). This is page 3
of the bold one:

```swift
Headline(AttributedString(localized: "Know every **climb**", table: "Frames"))
    .position(x: x(3, 660), y: 560)
Phone(screen: raw.image("03-Lake"), width: 1000)
    .position(x: x(3, 780), y: 1940)
PopOut(width: 380, scale: 2.3, angle: -3) { ElevationChart(trail: Trail.find("silverlake")) }
    .position(x: x(3, 600), y: 2330)
```

Things that are hard in a design tool and easy here:

- **One scene, cut into pages.** The pages are designed as one wide canvas: the contour map, the dotted trail and the
  sticker sitting on a page edge run on from one screenshot to the next. Each page is the same view, shifted and
  clipped. In a design tool that's a fragile row of artboards. Here it's one `offset`.
- **The app's real views, popping out of the phone.** Frames compiles the app's own SwiftUI files, so the floating
  cards are the real `TrailRow`, `StatTile` and `ElevationChart`, enlarged as vectors and translated. They never go
  stale, and they're never a blurry crop.
- **Translators choose the highlighted words.** A caption is Markdown in the String Catalog, `"Know every
  **climb**"`, and the bold words are drawn in the accent color. Spanish highlights `**subida**` on its own.
- **Long languages:** headlines wrap and shrink instead of getting cut off. German and Finnish get checked by the
  layout, not by me squinting at 14 files.
- **The device frame is drawn in code** ([`DeviceFrame.swift`](Template/Frames/DeviceFrame.swift)), so it's sharp at
  any size and there's no Apple artwork to license or keep updated.
- **Generated art.** The contour lines are computed from a few imaginary hills with marching squares
  ([`TopoMap.swift`](Template/SampleApp/TopoMap.swift)), and the app uses the same view in its headers.
- **Run the Frames app** and you get every page side by side in a gallery. That's my design canvas, with SwiftUI
  previews for free.

### 3. Render them at the exact App Store size

This is the part I'm proudest of. The obvious way to get the final PNGs is a second UI test that screenshots the Frames
app. I did that at first. But then the simulator decides the image size, and you need one simulator per App Store
size.

Instead, Frames draws each page **off screen** with SwiftUI's `ImageRenderer`, at scale 1, at exactly the pixel size
the App Store asks for, and writes the PNG itself:

```swift
let renderer = ImageRenderer(content: pages.page(number).frame(width: 1320, height: 2868))
renderer.scale = 1
renderer.isOpaque = true
renderer.proposedSize = ProposedViewSize(width: 1320, height: 2868)
// Then flattened to 8-bit sRGB with no alpha before it's written (see the weird problems below).
```

The `frame` lane launches Frames with `simctl` once per language, passing the language and two folders: where the raw
captures are and where to write the pages. Frames renders every page, prints what it wrote, and quits. Because a
Simulator app can read and write the Mac's disk, nothing is copied into the app bundle, and new captures never need
a rebuild.

**Any simulator renders every size.** In Pocket Pass Manager, that's how I make screenshots for a display size I can't
even capture from the simulator (more on that below).

### 4. Upload

`bundle exec fastlane upload` runs `deliver` with only the screenshots. It works out the device from the image size,
and the order from the file name.

## The weird problems

Most of the work was in the details. These are the ones that took me longest, and how I got past them.

**A screen the simulator can't capture.** The iPhone Duo has two displays, and the App Store wants screenshots of both.
`simctl` and XCUITest have no way to unfold the simulator, so I drive the hinge from the lane with
[hinge](https://github.com/artemnovichkov/hinge), which uses private simulator APIs. Then `fastlane snapshot` turned
out to relaunch the Simulator app, which folds the phone again, so that lane runs `xcodebuild` itself and files the
PNGs the same way snapshot does.

**XCUITest photographs the wrong display.** `XCUIScreen.main` is the outer display even while it's off. I changed the
snapshot helper to capture the screen the app's window is actually on. Landscape captures come back as portrait pixels
plus an orientation flag, so the helper redraws them upright. On top of that, the simulator renders the inner display
one pixel short, so the lane resamples to Apple's exact size.

**Sizes without a simulator.** Rendering off screen at the App Store's pixel size (step 3) means every screenshot set
comes from one simulator, whatever its own screen size.

**A 30-minute run that took hours.** Under a US-ASCII locale, xcpretty crashed on translated test output. fastlane
read that as a failed run and retried every language. Two lines at the top of the Fastfile force UTF-8 for fastlane
and every child process.

**Seams between pages.** My first panorama had a visible color step at some page edges. The gradient math was
right; `ImageRenderer` wrote some pages as 16-bit wide-color PNGs and others as 8-bit sRGB, depending on what was on
them. Every page is now redrawn into an opaque 8-bit sRGB image before it's saved, which also removes the alpha
channel App Store Connect rejects. The renderer also ignores `rotation3DEffect`, so the phones tilt in 2D.

**One broken capture shouldn't cost every language.** If a raw screen is missing, Frames falls back to the English
one, then to an obvious grey placeholder. The run finishes, and the gap is easy to spot.

## In production

[Pocket Pass Manager](https://apps.apple.com/us/app/pocket-pass-manager/id1563839314) uses this pipeline for every
release:

- **14 languages**, from English to Japanese, Simplified Chinese and Turkish
- **3 sets:** 6.9" iPhone, iPhone Duo folded, and iPhone Duo unfolded, each at Apple's exact pixel size
- **10 pages per set**, with layouts ranging from a single phone to an unfolded phone on its side, a widget on a home
  screen mock-up, and StandBy
- a seeded demo vault with a fictional person and fictional services, so no real brand ever shows up

When I tweak a button in the app, I update the App Store screenshots with a couple of commands in the terminal.
**For me this is mind-blowing, and I hope it saves you some headaches too!**

## License

[MIT](LICENSE). `SnapshotHelper.swift` comes from [fastlane](https://github.com/fastlane/fastlane), also MIT.
