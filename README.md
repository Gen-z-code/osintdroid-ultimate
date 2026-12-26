# 📱 DROID-HUNTER / OSINTDROID

A **read-only Android forensic collection** toolkit for Linux, built on ADB.

It gathers device information and artifacts from an Android device **you own, or are explicitly authorized to examine**, with USB debugging enabled, and saves them to `~/osintdroid_output/`. It does **not** bypass screen locks, defeat FRP, or access devices you are not authorized to examine.

---

## ✨ What it collects

Every module reads data over ADB and writes it to an output folder. None of them unlock, modify, or reset the device.

- 📱 Device information (manufacturer, model, Android version, serial, battery)
- 📶 Visible WiFi networks (scan results)
- 📊 `dumpsys` collection (memory, packages, battery, location, telecom, …)
- 🔑 Secret dialer codes exposed by installed apps
- 📸 Screenshot capture
- 🧠 Memory information
- 📟 SIM / telephony information
- 📍 Location information
- ☁️ Account information (`dumpsys account`)
- 📦 App backup (`adb backup`)
- 🧩 Hardware information (SoC, kernel, storage, sensors, display, battery)
- 🗂️ Full device data collection (read-only)
- 🛡️ Security assessment — reports bootloader, SELinux, encryption and patch status with a posture score

> Many of these return full data only on rooted or developer devices, and all of them require a device you control with debugging authorized. Nothing here removes a lock screen or circumvents a security control.

---

## 📦 Dependencies

Install ADB:

```bash
sudo apt update
sudo apt install android-tools-adb -y
```

Optional:

```bash
sudo apt install nmap -y
```

---

## 🚀 Run

```bash
chmod +x droid-hunter.sh
./droid-hunter.sh
```

---

## 📱 Requirements

- Linux (Kali / Ubuntu)
- Android Debug Bridge (ADB)
- USB debugging enabled on the target device
- A device you **own** or have **explicit written permission** to examine

---

## ⚠️ Legal & authorized use only

This toolkit is for **authorized** digital forensics and security assessment only. Use it exclusively on devices you own or have explicit written permission to examine. Accessing a device without authorization may be illegal. The author assumes no liability for misuse.

---

## 👨‍💻 Author

**Raj Kumar Sah**
