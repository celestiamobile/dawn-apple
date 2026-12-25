# Dawn for Apple platforms

Build Dawn's native WebGPU C and C++ APIs with the Metal backend only.
The build uses ANGLE's pinned Dawn dependency, Chromium toolchain and Apple
framework rules. It does not build or link EGL or GLES.

Pushes to `main` or `master` build `libDawn.xcframework.zip` for macOS,
Mac Catalyst, iOS, visionOS and their simulators. Run **Dawn XCFramework**
manually with a version to create a release, or leave the version blank
for an artifact-only build. The `xcode-27` runners use the
`XCODE_VERSION` repository variable.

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
