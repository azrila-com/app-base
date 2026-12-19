# AppBase

Shared parts for Mac apps: global shortcuts, a search panel, an actions menu, messages, a settings window and a welcome window.

[Clipboard](https://github.com/devalirzayev/clipboard), [Window Manager](https://github.com/devalirzayev/window-manager) and [Screen Recorder](https://github.com/devalirzayev/screen-recorder) use it.

The apps look and behave the same because they use the same parts. Each app keeps its own start code and its own core.

## Use it

AppBase 2 requires a Mac with Apple silicon, macOS 26 or later and Xcode 27 or later.

1. In Xcode, choose **File > Add Package Dependencies** and add this repository starting at version `2.0.0`.
2. Add the `AppBase` library to the app target and set **Architectures** to `arm64` for Debug and Release.
3. Write `import AppBase` in the files that use it.

[AGENTS.md](AGENTS.md) lists the parts.

## Change it together with an app

Add your local copy of this folder to the Xcode project or workspace of the app: **File > Add Package Dependencies > Add Local**. Xcode then uses the local copy and not the tagged version. Remove the local copy to use the tagged version again.

Apple describes this in [Editing a package dependency as a local package](https://developer.apple.com/documentation/xcode/editing-a-package-dependency-as-a-local-package).

## Release an app

The app repository calls the workflow in this repository. The workflow checks that the build contains only `arm64` code, signs the app, submits it to Apple for notarization and publishes a GitHub release.

- Use the [Clipboard workflow](https://github.com/devalirzayev/clipboard/blob/master/.github/workflows/release.yml) as the example.
- Give the Xcode scheme the name of the app without spaces.
- Add the five secrets that the workflow lists to the app repository.

The [Screen Recorder workflow](https://github.com/devalirzayev/screen-recorder/blob/master/.github/workflows/release.yml) uses two optional inputs.

- Set `entitlements` to the path of the distribution entitlements file in the app repository. Leave it out for apps that need no entitlements.
- Set `build-offset` once if you published builds before using Actions. The workflow adds it to the run number for both the build and the release tag. An offset of `1` gives the first run build `2` and tag `v1.0.2`. The default is `0`.

## License

[MIT](LICENSE)
