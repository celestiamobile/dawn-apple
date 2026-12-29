# Dawn for Apple platforms

Build Dawn's native WebGPU C and C++ APIs with the Metal backend only.
The build uses ANGLE's pinned Dawn dependency, Chromium toolchain and Apple
framework rules. It does not build or link EGL or GLES.

Pushes to `main` or `master` build `libDawn.xcframework.zip` for macOS,
Mac Catalyst, iOS, visionOS and their simulators. Run **Dawn XCFramework**
manually with a version to create a release, or leave the version blank
for an artifact-only build. The `xcode-27` runners use the
`XCODE_VERSION` repository variable.

For a manual run on `main`, select `local_mac` to build and package on a
`local-xcode-27` runner. It uses `/Applications/Xcode_27.3.app` by default;
set `LOCAL_XCODE_VERSION` to select another installed version.

## Swift Package

The `Dawn` library product contains the prebuilt `libDawn` XCFramework:

```swift
dependencies: [
    .package(url: "https://github.com/celestiamobile/dawn-apple", from: "1.0.3"),
],
// In your target:
dependencies: [
    .product(name: "Dawn", package: "dawn-apple"),
],
```

Swift package support starts with tag `1.0.3`, using the binaries from release
`1.0.2` with corrected framework module maps. The package supports macOS 13+,
Mac Catalyst/iOS 16+, and visionOS 1+.
It downloads binaries rather than building Dawn from source.

Release workflow runs append the run number to the version prefix, update the
package's archive URL and checksum, and push a manifest commit with `[skip ci]`
before pushing its version tag and publishing the release. Artifact-only runs
do not update the package or create a release.

## Building from source

For a local build, select Xcode and start from a clean checkout:

```sh
./build.sh Mac arm64
```

The framework is in `angle/out/Mac/arm64/libDawn.framework`. To reuse the
prepared checkout for another slice, run `zsh build_slice.sh iOS arm64`.
After building all the platform and architecture pairs listed in the workflow,
copy `build_xcframework.sh` into `angle/out/` and run
`zsh angle/out/build_xcframework.sh`.

Link, embed and sign `libDawn` in the consuming app. Include
`<libDawn/webgpu.h>` for C or `<libDawn/webgpu_cpp.h>` for C++20.
