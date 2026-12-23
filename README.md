<div align="center">
    <img src="Hide/Resources/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="160" height="160" alt="Hide">
    <h1>Hide</h1>
</div>

Hide keeps the macOS menu bar tidy: it hides app icons and shows them in a small bar below the menu bar when you click its icon.

Hide прячет значки программ в строке меню macOS и показывает их в отдельной панели по нажатию на свой значок.

- Three sections: visible, hidden and always hidden. Drag icons between them in the settings.
- Icons hide again on an outside click, after a delay, on app switch or manually.
- Interface in English and Russian.
- Requires macOS 14 or later. Tested on macOS 15 with Apple silicon.

## Build

Requires Xcode. The app appears in `build/Hide.app`.

```sh
./build.sh
```

## Origin and license

Hide is a modified version of [Ice](https://github.com/jordanbaird/Ice) by Jordan Baird, based on its unreleased `macos-26` branch. Changed since December 2026: the name, icon and settings were redesigned, a Russian translation was added, moving icons was fixed, and menu bar appearance, search, hotkeys and item spacing were removed.

Hide is not affiliated with the original project. Please report problems with Hide here, not to the author of Ice.

Licensed under the [GNU General Public License v3.0](LICENSE), the same as Ice.
