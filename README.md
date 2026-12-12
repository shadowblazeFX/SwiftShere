<div align="center">
  <img src="docs/swiftshere-logo.png" width="112" height="112" alt="SwiftShere Logo" />
  <h1>SwiftShere</h1>
  <p><strong>Ultra-lightweight offline LAN file sharing &amp; full-screen file manager for Android Phones, Tablets, and Android TV.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Android%20TV-2563EB?style=flat-square" alt="Platform" />
    <img src="https://img.shields.io/badge/Target%20SDK-36-10B981?style=flat-square" alt="Target SDK 36" />
    <img src="https://img.shields.io/badge/Privacy-100%25%20Offline%20LAN-0EA5E9?style=flat-square" alt="Offline LAN" />
    <img src="https://img.shields.io/badge/Package-com.shadowblazefx.swiftshere-6366F1?style=flat-square" alt="Package ID" />
  </p>
</div>

---

## Overview

**SwiftShere** combines high-speed, zero-cloud local Wi-Fi file transfer with a full-screen built-in File Manager & Archive Explorer in a single ultra-compact Android package. Designed for both touchscreens and Android TV D-Pad remotes, SwiftShere transfers files directly between devices over your local network with TLS encryption, SHA-256 verification, and low memory overhead.

## Key Features

### Instant Local File Transfer
- **100% Offline LAN-Only**: Zero cloud relays, zero external signaling servers, zero accounts, zero tracking.
- **1-Tap Instant Send**: Discover nearby devices automatically on Wi-Fi and send files in a single tap without extra confirmation screens.
- **Direct QR & Connect Code**: Pair phones and Android TVs instantly using the built-in Quick Connect dashboard.
- **TLS Encryption & Checksums**: End-to-end local HTTPS encryption with optional PIN protection and SHA-256 integrity verification.

### Built-in Full-Screen File Manager & Archive Explorer
- **Edge-to-Edge File Manager**: Browse internal storage, Downloads, DCIM, Documents, and USB drives with no external file picker required.
- **Rich File & Folder Icons**: Distinct high-contrast visual badges for Folders, Android APKs, ZIP/TAR archives, Images (memory-capped thumbnails), Videos, Audio, PDFs, and Documents.
- **Full Multi-Line Filenames**: Displays up to 3 lines per filename so long downloads, releases, and media files remain completely readable.
- **Archive Tools**: Browse inside `.zip` and `.tar` archives virtually, extract directly to any folder, compress files into ZIP archives, and inspect file properties + SHA-256 hashes.

### Built for Android TV & Low-RAM Devices
- **Full D-Pad & Remote Navigation**: High-contrast focus rings and automatic scroll-into-view across every file row, grid card, category shortcut, device tile, and settings toggle.
- **Low-RAM Optimization**: Bounded image decode cache (`20 MB` / `48` entries), downsampled `96px` thumbnail decoding, immediate archive/search memory release, and zero background cloud sockets.
- **Clean Settings**: Streamlined **Receive Files** (with all receive controls including checksum verification always visible), **Device & Transfer**, and **Appearance** sections.

## Downloads

Pre-built release APKs and Play Store App Bundles (`.aab`) are published automatically on the **[Releases](../../releases)** page:

| Artifact | Target Devices | Notes |
| --- | --- | --- |
| `SwiftShere-v1.0-arm64-v8a.apk` | Modern 64-bit Android phones, tablets & Android TV | **Recommended** — smallest APK |
| `SwiftShere-v1.0-armeabi-v7a.apk` | 32-bit ARM Android devices & budget TV boxes | Ultra-compact 32-bit build |
| `SwiftShere-v1.0-x86_64.apk` | Chromebooks, x86_64 tablets & emulators | Native x86_64 build |
| `SwiftShere-v1.0-universal.apk` | All Android architectures | Combined multi-ABI APK |
| `SwiftShere-v1.0-playstore.aab` | Google Play Console upload | Android App Bundle |

## Building from Source

### Prerequisites
- Flutter `3.41.x`
- Rust toolchain (stable, with Android targets via `rustup`)
- Android SDK (API 36) & JDK 17

### Build Commands

```bash
cd app
flutter pub get

# Split-per-ABI release APKs (smallest footprint)
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols --tree-shake-icons

# Google Play Store Android App Bundle (.aab)
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols --tree-shake-icons
```

## Google Play Store Release Setup

Before uploading `SwiftShere-*-playstore.aab` to Google Play Console:

1. **Permanent Upload Keystore**: Add `ANDROID_KEY_STORE` (base64-encoded `.jks`) and `ANDROID_KEY_PROPERTIES` (base64-encoded `key.properties`) under **Repository Settings → Secrets and variables → Actions** so every release is signed with your permanent Play Upload Key.
2. **All Files Access Declaration**: Because SwiftShere's core functionality includes a full-screen local File Manager (`MANAGE_EXTERNAL_STORAGE`), complete the **Core File Manager App** permission declaration in Play Console App Content.
3. **Privacy & Network Security**: SwiftShere uses `network_security_config.xml`, disables cloud backup (`android:allowBackup="false"`), targets stable **Android 16 (API 36)**, removes restricted media/install permissions, and collects zero user data.

## License

See [LICENSE](LICENSE) for full license details.
