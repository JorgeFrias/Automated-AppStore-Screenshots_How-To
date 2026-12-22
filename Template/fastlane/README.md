fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios screenshots

```sh
[bundle exec] fastlane ios screenshots
```

Capture the app's screens and frame them, in every language

Option: style (sober, human or bold; default bold)

### ios capture

```sh
[bundle exec] fastlane ios capture
```

1. Capture the app's screens with the snapshot UI tests (settings in the Snapfile)

### ios frame

```sh
[bundle exec] fastlane ios frame
```

2. Render the App Store pages from the raw captures, at their exact pixel sizes

Options: style (sober, human or bold; default bold), languages (comma separated, default every captured one)

### ios upload

```sh
[bundle exec] fastlane ios upload
```

3. Upload the framed screenshots to App Store Connect, replacing the ones there

Needs App Store Connect credentials: https://docs.fastlane.tools/app-store-connect-api/

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
