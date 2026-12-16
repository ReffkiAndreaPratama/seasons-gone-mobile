# Seasons Gone Mobile

Adaptasi Android dari game open source **Seasons Gone** - farming/life sim top-down bergaya Harvest Moon & Stardew Valley, dibuat dengan Godot.

![Tampilan Android](docs/screenshot-android-ui.png)

- Proyek asli: <https://github.com/elliotfontaine/untitled-farming-sim> (README asli ada di `README-UPSTREAM.md`)
- Pembuat asli: Elliot Fontaine
- Versi mobile oleh: **Reffki Andrea Pratama** ([@ReffkiAndreaPratama](https://github.com/ReffkiAndreaPratama))
- Lisensi: MIT (lihat `LICENSE`)

## Hasil build

APK siap pasang ada di **Releases** repo ini (tag `v1.0`) dan salinan lokal di **`build/seasons-gone.apk`** (release, sudah ditandatangani):

- Ukuran: ± 39 MB
- Package: `com.reffkiandreapratama.seasonsgone`
- Versi: 1.2 (versionCode 3)
- Arsitektur: `arm64-v8a` (HP Android modern)
- Minimum Android: 7.0 (API 24)

Untuk memasang: aktifkan "Install unknown apps" lalu buka APK-nya, atau `adb install build/seasons-gone.apk`.

## Yang diubah untuk versi mobile

- **Joystick virtual** di kiri bawah untuk bergerak (menggerakkan aksi `ui_left/right/up/down` milik game, jadi logika pemain tidak diubah).
- Tombol **TANAM**, **PANEN**, dan **II** (pause).
- Ketuk lahan untuk memilih petak; ketuk slot hotbar untuk memilih bibit.
- Emulasi mouse dari sentuhan diaktifkan, jadi mekanik tap/klik lama tetap jalan.
- Kontrol sentuh menyesuaikan safe area (notch) dan hanya muncul di perangkat sentuh.
- Layar dikunci ke landscape (sensor landscape).
- Pause menu dinaikkan ke layer atas HUD; tap di luar menu = lanjut bermain.
- Preset export Android disiapkan (`export_presets.cfg`).

## Kontrol

| Aksi | Desktop | Android |
|------|---------|---------|
| Gerak | WASD / panah | Joystick kiri bawah |
| Tanam bibit | Klik kiri lahan | Ketuk lahan / tombol TANAM |
| Panen | Klik kanan lahan | Tombol PANEN |
| Ganti bibit | Tombol 1-0 / klik hotbar | Ketuk slot hotbar |
| Bulan berikutnya | Tombol NEXT MONTH | Tombol NEXT MONTH |
| Pause | Esc | Tombol II / tombol back |

## Build ulang

Prasyarat:

- Godot **4.6.3** (project dibuat dengan Godot 4, renderer GL Compatibility)
- **JDK 17**
- **Android SDK**: platform-tools, build-tools, platforms
- Export template Android (`android_release.apk`) dari Godot 4.6.3

Atur path SDK/JDK di Editor Settings Godot (`export/android/android_sdk_path`, `export/android/java_sdk_path`), lalu:

```powershell
.\tools\build_android.ps1 -Godot "path\ke\godot.exe"
```

Catatan:

- Keystore untuk menandatangani APK **tidak ikut repo**. Isi bagian `keystore/...` di `export_presets.cfg` dengan keystore milikmu (atau pakai debug keystore lewat Editor Settings Godot).
- Godot dan Android SDK/JDK diatur lokal lewat Editor Settings Godot (`export/android/...`); path di README ini hanya contoh.
- Ikon launcher APK dipatch setelah export (ikon default template diganti ikon tanaman). Kalau build ulang, ikon akan kembali ke default kecuali dipatch lagi.
- `export_presets.cfg` menyertakan `exclude_filter="tests/*"` agar test tidak masuk APK.

## Test

```powershell
godot --headless --path . --script res://tests/virtual_joystick_test.gd
godot --headless --path . --script res://tests/world_pause_test.gd
```

Keduanya lulus: joystick menggerakkan aksi `ui_*`, multi-touch diabaikan, tombol dilepas dengan benar, scene World bisa dimuat, dan pause menu membuka/menutup dengan benar.

## Kredit

Game dan aset asli: Elliot Fontaine dan kontributor `untitled-farming-sim`. Versi mobile ini menambahkan lapisan kontrol sentuh, penyesuaian UI, dan konfigurasi export Android.
