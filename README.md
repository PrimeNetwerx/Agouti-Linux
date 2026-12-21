# Agouti Linux

**Ultra Lightweight, Lightning Fast, Portable & Immutable Under 500MB Linux desktop built for rescue, classroom labs, PXE netboot, and everyday portable use - runs live straight from USB or RAM.**

![Agouti Linux Logo](assets/agouti-linux.png)

![Agouti Linux Desktop Screenshot](assets/screenshot.jpg)


## Why "Agouti"?
The agouti - the small, nimble cousin of the capybara - is known for moving fast, traveling light, and planting seeds across the forest floor so new life can grow.

**Agouti Linux** follows that same philosophy: it boots in seconds, stays under 500MB, leaves your internal drives untouched, and helps plant the seeds for learning, labs, and rescue work wherever you plug it in.

Built on a proven foundation refined across real-world IT rescue calls, university classrooms, and lab environments, it gives you a fast, modern live Cinnamon desktop that works the way you expect right out of the box.


## Who It's For
- **First-Time Linux Users:** A simple, zero-risk way to try Linux without partitioning a drive or installing anything permanently.
- **Students & Classrooms:** Clean, consistent desktop for learning, networking experiments, and hands-on lab work.
- **IT Techs & System Builders:** A fast, pocket-sized rescue environment for partitioning, cloning, troubleshooting, and diagnostics.
- **Standardized Workstations & Offices:** A locked-down-friendly, predictable desktop for everyday web browsing and office tasks that can reset itself on reboot if needed.


## Features
- **Under 500MB & Lightning Fast:** Designed to stay lean and responsive even on older hardware.
- **Immutable by Design:** Runs in a clean, read-only state on standard drives so accidental changes, clutter, and experiments vanish after a reboot.
- **Zero-Footprint Portable:** Boot from USB or load entirely into RAM with no installation required.
- **Classroom & Lab Ready:** Built-in PXE netboot server capability lets other computers on the local network boot straight into their own Agouti Linux desktop.
- **Modular App Management:** Add or remove apps on demand using AppImages without bloating the base system.


## What's Included
- **Cinnamon Desktop Environment:** Clean, familiar, Windows-like layout that feels comfortable immediately.
- **[Agouti AppImage Manager](https://github.com/PrimeNetwerx/Agouti-AppImage-Manager):** Lightweight Synaptic-style GUI for browsing, installing, and managing AppImages via AM and AppMan.
- **System & Rescue Tools:** Clonezilla, GParted, VirtualBox, and VeraCrypt. (With additional filesystem support)
- **Web & Productivity:** Ungoogled Chromium and Zen browser, additional fonts, and several office suites.
- **Additional Add-Ons** (Available through the menu): Google Chrome, Firefox, MS Edge, Ladybird browser.
- **Custom Start Page:** Clean landing page with quick links, date, and weather. (using DuckDuckGo for privacy)


## Boot Modes
- **Standard Live (Immutable):** Booting from a non-POSIX filesystem (such as FAT32 or NTFS) or directly from an ISO (such as Ventoy) keeps every boot option immutable - your system always starts fresh.
- **Copy to RAM:** Loads the entire OS into memory so it runs at maximum speed and lets you unplug the USB drive once booted.
- **Persistent Mode:** Available when installed on a POSIX-compatible filesystem (such as ext4) if you want changes, files, and installed apps to carry over between sessions.
- **PXE Netboot Server:** Turns the running host (USB stays attached) into a local PXE server so other machines on the same network can netboot straight into their own Agouti Linux desktop.


## Minimum Requirements
- **x86 64-bit CPU**
- **1 GB RAM** (2 GB recommended)
- **1 GB USB flash drive** (for Live USB)
- **No internal drive required**


## Getting Started & Downloads
Grab the latest ISO from the [Releases](https://github.com/PrimeNetwerx/Agouti-Linux/releases/latest) page (upcoming target release: **v26.12.26**).
*(You will need to turn off secure boot to boot the OS.)*

### Option 1: Direct USB Extract (With or Without Existing Files)
1. Extract the contents of the downloaded ISO directly to the root of your USB drive (works on empty drives or drives that already have data on them).
2. Open the `boot/` folder on the USB drive.
3. Run the **Windows installer** or **Linux installer** script to make the drive bootable.

### Option 2: Etcher / Rufus
Flash the ISO directly to a dedicated USB drive using Etcher or Rufus if you prefer a simple one-click writer.

### Option 3: Ventoy
Copy the Agouti Linux ISO directly onto your Ventoy drive - no extraction needed. *(Runs in immutable mode.)*


## Acknowledgements
Agouti Linux is built on the foundation of dedicated open-source maintainers. Big thanks to:

- The **Porteus** team - for the fast, modular foundation that makes Agouti Linux possible.
- Ivan ([ivan-hc](https://github.com/ivan-hc)) - creator and maintainer of [AM](https://github.com/ivan-hc/AM) and [AppMan](https://github.com/ivan-hc/AppMan), used by the [Agouti AppImage Manager](https://github.com/PrimeNetwerx/Agouti-AppImage-Manager).
- [Portable Linux Apps](https://portable-linux-apps.github.io) - the community maintaining the AppImage database and metadata ecosystem.
- Built on years of refinement originally started as [PrimeNetwerx Linux](https://github.com/PrimeNetwerx/PrimeNetwerx-Linux) *(archived)*.


## Credits & License
Created and maintained by [Adrian Dukhie](https://primenetwerx.com/adrian) of [PrimeNetwerx](https://primenetwerx.com).

Licensed under the [GNU General Public License v3.0](LICENSE) - free to use, modify, and share, provided attribution is kept and any distributed modifications remain open-source under GPLv3.
