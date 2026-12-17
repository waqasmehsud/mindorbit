<p align="center"><img src="assets/mindorbit.svg" alt="" width="104" height="104"></p>
<h1 align="center">MindOrbit</h1>

<p align="center"><strong>Ask by voice or text. See the next step on your screen.</strong></p>
<p align="center">
  <a href="#install">Get started</a> ·
  <a href="#the-macos-app">Modes</a> ·
  <a href="#what-leaves-your-computer">Privacy</a> ·
  <a href="GUIDE.md">User guide</a> ·
  <a href="LICENSE">MIT license</a>
</p>

MindOrbit is an open-source desktop assistant. Ask “Where do I change the page size?” in **Guide** mode and it can point to the control. Switch to **Dry-run** to preview a task without sending clicks or keystrokes. When you want it to act, choose **Background** or **Drive**.

The macOS menu bar app is the main client. The Windows and Linux clients are in preview. MindOrbit is an independent fork of [Freefall](https://github.com/walidboulanouar/freefall).

## Install

Build MindOrbit from this repository. The original project's installers and built-in updater provide Freefall. To update this fork, pull the latest changes and rebuild.

```sh
git clone https://github.com/waqasmehsud/mindorbit.git
cd mindorbit
```

### macOS

Use an Apple silicon Mac with macOS 14 or later, the Command Line Tools (`xcode-select --install`), and Python 3.11+ or [uv](https://docs.astral.sh/uv/). Python 3.12 or 3.13 also supports the optional on-device speech engine.

```sh
make app
make open
```

1. Select **Demo** during setup. The scripted demo needs no API key.
2. Review the sharing notice and permissions. Try the practice task, then select **Dry-run** to preview a command on your own screen.
3. Type **scroll down** in the menu bar panel. The preview shows where the action would happen. The page stays still.

Run `make doctor` to check your setup or `make demo` to try a scripted dry run in Terminal. Screen capture still needs a desktop session and permission.

### Windows preview

Run these commands in PowerShell from the cloned folder with Python 3.12 installed. This tries the Python command line on your desktop.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e "."
.\.venv\Scripts\mindorbit.exe run --provider fake:demo --decider local --dry-run --text "show me a dry run"
```

For the native Windows client see the [MSI build instructions](clients/windows/packaging/build-msi.ps1).

### Linux preview

See the [Linux client](clients/linux/) and [build script](clients/linux/packaging/build-appimage.sh) for prerequisites. On x86-64 Linux, run `make appimage-linux` to build the AppImage.

## The macOS app

Hold <kbd>Control</kbd> + <kbd>Space</kbd> to talk and release to send your request. With multiple keyboard layouts, the default may be <kbd>Control</kbd> + <kbd>Shift</kbd> + <kbd>Space</kbd>. Check **Settings → Shortcuts** to see your binding.

| Mode | What happens |
| --- | --- |
| **Guide** | MindOrbit points, highlights or explains. You perform the steps. |
| **Dry-run** | It previews the planned input without clicking or typing. |
| **Background** | It acts inside the target app while your pointer stays put. This is the app default. |
| **Drive** | It uses your actual mouse and keyboard. Enable this mode in Settings first. |

**Press <kbd>Esc</kbd> twice within one second to stop.** Keep confirmations enabled for sensitive actions. The command line defaults to dry-run.

## What leaves your computer

Dry-run controls input. It can still capture your screen. The scripted demo above uses a local decision model and makes no request to a model provider.

- The app captures the display by default. In **Settings → Privacy**, choose **Private mode** to share a single app's windows and mask the rest.
- Remote providers can receive screen frames, visible app text, requests and relevant notes. Voice services can receive audio. **Live** mode streams audio and screen updates while active.
- Local speech recognition keeps transcription on your machine. Check the planner and decision provider separately if you want all processing to stay local.
- Review local logs before sharing them. See the [data flow](GUIDE.md#what-leaves-your-computer) and [security notes](SECURITY.md) for details.

## Command line

After `make app` or `make brain-only`, activate the environment on macOS and try the offline demo.

```sh
source .venv/bin/activate
mindorbit --help
mindorbit run --provider fake:demo --decider local --dry-run --text "show me a dry run"
```

The `freefall` command still works. The Python package, `FREEFALL_*` settings, configuration paths and some build filenames, including `app/build/Freefall.app`, retain their upstream names for compatibility. This build shares settings with Freefall. Avoid installing the two builds side by side.

## Explore the project

- [Choose a model](GUIDE.md#use-any-model) · [Set up local speech](GUIDE.md#voice-that-stays-on-your-mac) · [Try Live mode](GUIDE.md#live-mode-preview)
- [Command grammar](GUIDE.md#command-grammar) · [Connect an MCP client](GUIDE.md#use-it-from-other-agents-mcp) · [Troubleshooting](GUIDE.md#faq)
- [Contributing](CONTRIBUTING.md) · [Client architecture](clients/MONOREPO.md) · [Benchmarks](BENCHMARKS.md)

## License and credits

MindOrbit builds on [Freefall](https://github.com/walidboulanouar/freefall) by Walid Boulanouar and the Freefall contributors. The original [MIT license](LICENSE) and copyright notice apply.

The optional [Dexter-1 0.8B](https://huggingface.co/SteelmanLabs/Dexter-1-0.8B) model and [server](https://github.com/Steelman-Labs/dexter) from Steelman Labs are distributed separately under Apache 2.0.
