# 🎬 ytdown

**A friendly, interactive YouTube downloader for your terminal.**

No browser extensions. No bloated apps. No ads. Just a clean, guided CLI flow — paste a link (or a whole list of them), pick audio or video, pick a quality, and let it run.

```
  ╭──────────────────────────────╮
  │   🎬  y t d o w n   🎵       │
  │   your terminal downloader   │
  ╰──────────────────────────────╯

📋 How do you want to give the link(s)?
1) 🔗 Paste a single link
2) 📁 Load links from a .txt file
```

![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux-blue?logo=linux&logoColor=white)
![Powered by](https://img.shields.io/badge/Powered%20by-yt--dlp-FF0000?logo=youtube&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

- 🔗 **Single link or batch mode** — paste one URL, or point it at a `.txt` file with a list of links (one per line)
- 📁 **Built-in file picker** — automatically scans `~/Downloads` and your current folder for `.txt` files so you don't have to type out paths
- 🎵 **Audio downloads** — best original quality (Opus/M4A) or MP3 at 320 / 192 / 128 kbps
- 🎬 **Video downloads** — up to 4K, or capped at 1080p / 720p / 480p for slower connections
- 🧪 **Advanced mode** — lists every available stream with its exact file size, just like a quality picker in a download app, and lets you grab an exact format code
- 🔁 **Stays open** — finishes one download, then asks if you want another instead of exiting
- ⏳ **Live spinner** — visual feedback while it talks to YouTube, instead of a frozen terminal
- 🎨 **Color-coded, icon-driven UI** — built entirely in Bash, no extra runtime required
- 🏷️ **Auto-tagging** — embeds title metadata into downloaded files
- 📦 **Organized output** — sorts everything into `~/Downloads/ytdown/Audio` and `~/Downloads/ytdown/Video`

---

## 📋 Requirements

| Tool | Purpose | Install |
|------|---------|---------|
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Core download engine | `pip install -U yt-dlp --break-system-packages` |
| [ffmpeg](https://ffmpeg.org/) | Audio extraction & video merging | `sudo apt install ffmpeg` |

`ytdown` checks for both on first run and offers to install whichever is missing — you don't need to set this up by hand.

Tested on **Zorin OS / Ubuntu / Debian-based distros**. Should work on any Linux system with `bash`, `yt-dlp`, and `ffmpeg`.

---

## 🚀 Installation

```bash
# 1. Clone the repo
git clone https://github.com/pushkar-ps/ytdown.git
cd ytdown

# 2. Copy the script somewhere permanent
mkdir -p ~/scripts
cp ytdown.sh ~/scripts/ytdown.sh

# 3. Load it into your shell
echo 'source ~/scripts/ytdown.sh' >> ~/.bashrc
source ~/.bashrc
```

That's it — `ytdown` is now available in every new terminal session.

---

## 🎯 Usage

### Interactive mode (recommended)

```bash
ytdown
```

You'll be walked through:

1. **Link source** — paste a single URL, or load a `.txt` file full of them
2. **Audio or Video**
3. **Quality** — pick a tier, or choose "Show all formats" to see exact file sizes for every stream
4. It downloads, shows progress, and tells you where the files landed
5. Asks if you want to download something else — keeps going until you say no

### Quick mode

Skip the first prompt by passing a link or file directly:

```bash
ytdown "https://www.youtube.com/watch?v=XXXXXXXXXXX"
ytdown ~/Downloads/my-playlist-links.txt
```

### Shortcut

```bash
yt
```

`yt` is an alias for `ytdown` — same tool, fewer keystrokes.

---

## 📝 Batch file format

Create a plain `.txt` file with one link per line:

```
https://www.youtube.com/watch?v=aaaaaaaaaaa
https://www.youtube.com/watch?v=bbbbbbbbbbb
https://www.youtube.com/watch?v=ccccccccccc
```

Save it anywhere in `~/Downloads` or your current folder, and `ytdown`'s file picker will list it automatically.

---

## ⚙️ Quality options

**Audio**

| Option | Result |
|--------|--------|
| 💎 Best | Original stream (Opus/M4A), no re-encoding |
| 🔥 High | MP3 @ 320 kbps |
| ⚖️ Medium | MP3 @ 192 kbps |
| 🍃 Low | MP3 @ 128 kbps |
| 🧪 Advanced | Pick an exact format code with its listed size |

**Video**

| Option | Result |
|--------|--------|
| 💎 Best | Highest available, up to 4K |
| 🔥 1080p | Capped at Full HD |
| ⚖️ 720p | Capped at HD |
| 🍃 480p | Data saver |
| 🧪 Advanced | Pick an exact format code with its listed size |

---

## 📂 Output structure

```
~/Downloads/ytdown/
├── Audio/
│   └── Song Title.mp3
└── Video/
    └── Video Title.mp4
```

---

## 🛣️ Roadmap

Ideas being considered for future versions:

- [ ] Arrow-key menus (via [`gum`](https://github.com/charmbracelet/gum)) instead of numbered selection
- [ ] Playlist detection — choose between one video or the full playlist
- [ ] Download history log (`history.log` with title, type, size, date)
- [ ] Desktop notifications on completion (`notify-send`)
- [ ] Parallel batch downloads

Contributions toward any of these are welcome.

---

## 🤝 Contributing

Pull requests are welcome. For larger changes, please open an issue first to discuss what you'd like to change.

```bash
git checkout -b feature/your-feature-name
# make your changes
git commit -m "Add: your feature"
git push origin feature/your-feature-name
```

---

## ⚠️ Disclaimer

`ytdown` is a thin interactive wrapper around `yt-dlp`. It does not host, distribute, or provide access to any copyrighted content itself.

Downloading content you don't own the rights to may violate YouTube's Terms of Service and/or copyright law depending on your jurisdiction and the content's license. This tool is intended for downloading content you have the rights to use offline — for example, your own uploads, Creative Commons / public domain material, or content explicitly licensed for download. Use responsibly and at your own risk.

---

<p align="center">Built with 🎧 and too many late nights in the terminal.</p>
