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

### ios download_meta

```sh
[bundle exec] fastlane ios download_meta
```

Download current metadata from App Store Connect via Spaceship

### ios validate

```sh
[bundle exec] fastlane ios validate
```

Validate metadata locally (dry run, no upload)

### ios deploy_metadata

```sh
[bundle exec] fastlane ios deploy_metadata
```

Push metadata to App Store Connect (no binary, no submit). Pass app_version:<x.y.z> to create or target that version

### ios upload_screenshots

```sh
[bundle exec] fastlane ios upload_screenshots
```

Replace App Store screenshots with ~/Development/AppStoreScreenshots/MachX/final

### ios submit_for_review

```sh
[bundle exec] fastlane ios submit_for_review
```

Push metadata and submit the latest build for review

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
