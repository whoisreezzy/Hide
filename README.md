<div align="center">
    <img src="Hide/Resources/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" height="128" alt="">
    <h1>Hide</h1>
    <p>A tidy menu bar for macOS. One dot, everything else out of sight.</p>
    <p><a href="https://github.com/whoisreezzy/Hide/releases/latest/download/Hide.dmg"><b>Download Hide</b></a></p>
    <img src="Resources/Screenshots/menu-bar.png" width="500" alt="Hidden icons in a small bar below the menu bar">
</div>

## What it does

Click the dot, and the hidden icons appear in a small bar below the menu bar. Click an icon to use it, click anywhere else, and they are gone again.

- **Three sections.** Visible, hidden and always hidden. Drag icons between them.
- **Hides by itself.** On a click outside, after a delay, when you switch apps, or only by hand.
- **Small settings.** Two tabs and nothing you don't need.
- **Quiet.** Its timers stop while the screen is locked.
- **Up to date.** New versions install from this page with one click.
- English and Russian.

<img src="Resources/Screenshots/windows.png" width="740" alt="Hide's settings: general options and icon layout">

## Install

Requires macOS 14 or later on a Mac with Apple silicon. Tested on macOS 15.

1. Download [Hide.dmg](https://github.com/whoisreezzy/Hide/releases/latest/download/Hide.dmg), open it and drag Hide to Applications.
2. Open Hide. It is not notarized by Apple, so macOS blocks it the first time. If you trust it, go to System Settings → Privacy & Security and click **Open Anyway**.
3. Allow Accessibility, which Hide needs to find and move icons, and Screen Recording, which it needs to show them. No personal information is collected.

## По-русски

Hide убирает лишние значки из строки меню macOS. Нажмите на точку, и они появятся в небольшой панели под ней.

1. Скачайте [Hide.dmg](https://github.com/whoisreezzy/Hide/releases/latest/download/Hide.dmg), откройте и перетащите Hide в «Программы».
2. При первом запуске macOS остановит программу, потому что она не заверена в Apple. Если доверяете ей, откройте «Системные настройки» → «Конфиденциальность и безопасность» и нажмите «Все равно открыть».
3. Выдайте «Универсальный доступ» и «Запись экрана». Личные данные не собираются.

Нужны macOS 14 или новее и Mac с Apple silicon.

## Build

With Xcode installed, `./build.sh` makes `build/Hide.app`.

## License and credits

Hide is free software under the [GNU General Public License v3.0](LICENSE).

It grew out of [Ice](https://github.com/jordanbaird/Ice) by Jordan Baird and still uses much of its code. Since December 2026 Hide has its own name, icon and interface, a Russian translation, a fix for moving icons and its own updates. Menu bar appearance, search, hotkeys and item spacing were removed. Hide is a separate project, so please report its problems here.
