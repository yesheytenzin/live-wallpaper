# Omarchy Live Wallpaper

Play fast, muted, looping video wallpapers through Omarchy's familiar
**Style → Background** picker. The plugin keeps the stock background service
and adds video support without starting another Quickshell process.

## Quick start

1. Copy an MP4, MKV, WebM, MOV, or M4V file into your current theme's folder:

   ```text
   ~/.config/omarchy/backgrounds/<theme-name>/
   ```

2. Open **Style → Background**.
3. Select the video's generated preview.

Playback starts automatically with no shell restart. To stop the video, open
the picker again and select a normal image. You can also double-click an empty
part of the desktop to open the picker, or click the bar icon (if enabled).

## Features

- Lists images and videos together from the active theme's wallpaper folders
- Supports MP4, MKV, WebM, MOV, and M4V
- Starts cached videos in about 100 ms with Qt Multimedia
- Runs one muted, looping player per connected monitor
- Transcodes heavier sources once, in the background, into cached 1080p proxies;
  the original plays until its proxy is ready
- Shows a bar icon that opens the picker and shows live/static state in its tooltip
- Reveals video only after the first valid frame, preventing black flashes
- Generates picker previews with Omarchy's existing `ffmpeg` installation
- Keeps a static poster as the lock-screen and transition fallback
- Stops playback when a static wallpaper or another theme is selected
- Resumes the selected video after the Omarchy shell restarts
- Preserves desktop double-click behavior through the video/input surface

## Demo videos

### Select and apply a video wallpaper

[![Select and apply a video wallpaper](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/select-video-wallpaper-preview.gif)](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/select-video-wallpaper.mp4)

[Watch the full 1080p video](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/select-video-wallpaper.mp4)

### Add wallpaper files and select a video

[![Add wallpaper files and select a video](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/add-and-select-video-wallpaper-preview.gif)](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/add-and-select-video-wallpaper.mp4)

[Watch the full 1080p video](https://github.com/yesheytenzin/live-wallpaper/releases/download/v3.0.2/add-and-select-video-wallpaper.mp4)

Both demonstrations show the plugin running on Omarchy.

## Compatibility

Works on all Omarchy channels: stable, rc, edge, and dev. It needs the Omarchy
Quickshell shell with third-party `service` plugin support, the `omarchy-shell`
CLI, and the shell's stable `image-selector` IPC target. Those are present and
unchanged from Omarchy v4.0.6 onward through the latest dev build, so no
channel-specific setup is required.

The service (`Service.qml`) depends only on core Quickshell and Qt Multimedia,
not on any shell-internal QML module, so the shell's third-party plugin
capability restrictions do not affect it. The optional bar widget
(`BarWidget.qml`) uses the shell's own `qs.Commons` and `qs.Ui` bar components.

## Install

```bash
omarchy plugin add https://github.com/yesheytenzin/live-wallpaper.git --enable
```

No additional packages or privileged installation steps are required. Playback
uses Qt Multimedia from Omarchy's existing Qt runtime, and previews use the
existing `ffmpeg` command. The plugin does not start another Quickshell process.

## Use

Place videos beside image wallpapers in either location:

- `~/.config/omarchy/backgrounds/<theme-slug>/`
- `<theme>/backgrounds/`

Open **Style → Background** or double-click an empty part of the desktop. Video
entries use a generated frame in the picker and start moving after selection.

### Menu integration

Enabling the plugin updates the `style.background` action in
`~/.config/omarchy/extensions/omarchy-menu.jsonc`. The stock **Background**
name, icon, and aliases are preserved; only its picker action changes.

Disabling or removing the plugin through Omarchy unloads the service and removes
the menu override. It can also be removed manually without disabling playback:

```bash
~/.config/omarchy/plugins/tenzin.live-wallpaper/live-wallpaper.sh --unwire-menu
```

## Update

```bash
omarchy plugin update tenzin.live-wallpaper
```

## Remove

Standard removal performs complete cleanup before deleting the plugin. It stops
playback, restores the last static wallpaper, deletes generated state/cache,
and removes the **Style → Background** integration:

```bash
omarchy plugin remove tenzin.live-wallpaper
```

## Development

```bash
PLUGIN_DIR="$HOME/.config/omarchy/plugins/tenzin.live-wallpaper"
omarchy plugin validate "$PLUGIN_DIR"
/usr/lib/qt6/bin/qmllint -I "${OMARCHY_PATH:-/usr/share/omarchy}/shell" "$PLUGIN_DIR/Service.qml"
bash -n "$PLUGIN_DIR/live-wallpaper.sh"
```

The repository root is the plugin folder:

- `manifest.json` declares the service and bar widget entry points
- `Service.qml` owns per-screen players, IPC, desktop input, and resume
- `BarWidget.qml` opens the picker and shows the current wallpaper in its tooltip
- `live-wallpaper.sh` owns media discovery, `ffmpeg` previews, state, and cleanup

Runtime state is stored under `~/.local/state/omarchy/live-wallpaper/`; generated
previews and proxies are cached under `~/.cache/omarchy/live-wallpaper/`.

## License

Licensed under the MIT License. See [`LICENSE`](LICENSE).
