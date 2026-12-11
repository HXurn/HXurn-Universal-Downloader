# HXurn Universal Downloader (HXUD)

A modular command-line media downloader for Termux and Android.

**Version:** v0.1.0  
**Author:** HXurn  
**License:** GPL-3.0

## Features

- Download videos using yt-dlp.
- Download images using gallery-dl.
- Capture supported live streams using Streamlink.
- Direct downloads using aria2c.
- Convert media using FFmpeg.
- Automatically organize downloads by platform.
- Keep download history and execution logs.
- Configurable download engines.

## Supported Platforms

- YouTube
- Facebook
- Instagram
- TikTok
- Twitter / X
- Reddit
- Other direct URLs supported by the selected engine

Platform support depends on the capabilities and availability of each engine.

## Requirements

- Android with Termux
- Bash
- yt-dlp
- gallery-dl
- Streamlink
- aria2
- FFmpeg

Install the required packages:

```bash
pkg update && pkg upgrade
pkg install yt-dlp gallery-dl streamlink aria2 ffmpeg
```

## Installation

Clone the repository:

```bash
git clone https://github.com/HXurn/HXurn-Universal-Downloader.git
cd HXurn-Universal-Downloader
```

Make the launcher executable:

```bash
chmod +x hxud.sh
```

Run HXUD:

```bash
bash hxud.sh
```

## Menu

| Option | Function |
|---|---|
| 01 | Download Video |
| 02 | Download Images |
| 03 | Live Stream |
| 04 | Direct Download |
| 05 | Convert Media |
| 06 | Download History |
| 00 | Exit |

## Download Location

Downloads are organized under:

```text
~/storage/downloads/HXUD/
```

Platform folders are created automatically.

## Configuration

Engine configuration files are located in:

```text
engines/
```

Engine availability and settings can be adjusted through their respective `.conf` files.

## Logs and History

HXUD stores its configuration, logs, and download history under:

```text
~/.config/hxurn/hxud/
```

## License

HXUD is distributed under the GNU General Public License v3.0.
See [LICENSE](LICENSE).

Use this software only to download content you are authorized to access and save.
Respect copyright and the terms of the platforms you use.
