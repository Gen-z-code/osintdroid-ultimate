<div align="center">

<img src="assets/logo.svg" alt="Droid-Hunter logo" width="160">

# Droid-Hunter

### Android Forensic Collection Toolkit

**Connect. Collect. Document.**

A read-only, ADB-based forensic collection toolkit for Linux. It gathers device information and artifacts from an Android device you own or are explicitly authorized to examine, and saves everything to a local output folder.

![Shell](https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white)
![Platform](https://img.shields.io/badge/Kali%20%2F%20Ubuntu-Linux-FCC624?logo=linux&logoColor=black)
![ADB](https://img.shields.io/badge/ADB-3DDC84?logo=android&logoColor=black)
![Mode](https://img.shields.io/badge/mode-read--only-blue)

[Menu](#menu) · [What it collects](#what-it-collects) · [Install](#install) · [Usage](#usage) · [Authorized use](#authorized-use-only)

<br>

<img src="assets/menu.svg" alt="Droid-Hunter main menu" width="620">

</div>

## Why Droid-Hunter

| | |
|---|---|
| 👁️ **Read-only** | Every module reads data over ADB. Nothing unlocks, modifies, resets or wipes the device. |
| 🔐 **Respects security controls** | It does not bypass screen locks, defeat FRP or circumvent encryption. If a device is locked or debugging is not authorized, it simply collects nothing. |
| 🗂️ **Organised output** | Each run writes timestamped folders under `~/osintdroid_output/`, plus a generated report. |
| 🧪 **Honest results** | Many artifacts need a rooted or developer device. When data is unavailable, the output says so instead of inventing it. |

## Menu

| Group | Modules |
|---|---|
| **Core** | Device information · WiFi scan · Dumpsys collection · Secret dialer codes · Full data extraction · Screenshot · Report |
| **Advanced** | Memory · Bluetooth · SIM / telephony · Account information · Location · Network connections · App backup · Run all |
| **Hardware & security** | Hardware information · Full device data collection · Security assessment · Run all collection modules |

## What it collects

- 📱 **Device** — manufacturer, model, Android version, serial, battery
- 📶 **Wireless** — visible WiFi networks (scan results), Bluetooth state
- 📊 **dumpsys** — memory, packages, battery, location, telecom and more
- 🔑 **Secret dialer codes** exposed by installed apps
- 📸 **Screenshot** of the current screen
- 📟 **SIM / telephony** information
- ☁️ **Accounts** present on the device (`dumpsys account`)
- 📦 **App backup** via `adb backup`
- 🧩 **Hardware** — SoC, kernel, storage, sensors, display
- 🛡️ **Security assessment** — bootloader, SELinux, encryption and patch status, with a posture score

## Install

```bash
sudo apt update
sudo apt install android-tools-adb -y
# optional
sudo apt install nmap -y
```

Requirements: Linux (Kali / Ubuntu), `adb`, and a device with **USB debugging enabled and authorized** for your computer.

## Usage

```bash
git clone https://github.com/Gen-z-code/osintdroid-ultimate.git
cd osintdroid-ultimate
chmod +x droid-hunter.sh
./droid-hunter.sh
```

Connect the device, accept the USB debugging prompt on it, then pick a module from the menu. Results are written to `~/osintdroid_output/`.

## Authorized use only

> Use this toolkit exclusively on devices you own or have **explicit written permission** to examine. Accessing a device without authorization may be illegal. The author assumes no liability for misuse.

## Author

**Raj Kumar Sah**
