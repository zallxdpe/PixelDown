# Pixel Downgrader

Modul Magisk + Zygisk untuk **menurunkan kualitas pixel game** (visual tampak burik / pixel-art style) — **bukan** sekadar downscale resolusi layar. Dilengkapi **WebUI** untuk kontrol intensitas keburikan per game.

> **Status: EXPERIMENTAL.** Efek visual di dalam game **belum diverifikasi** pada perangkat nyata. Test di akun cadangan dulu.

## Target

| Game | Package |
|---|---|
| PUBG Mobile (global) | `com.tencent.igfit` |
| Free Fire | `com.dts.freefireth` |

## Cara kerja

Modul menyuntik proses game via Zygisk, lalu mem-hook PLT/GOT fungsi GLES (`glTexParameteri`, `glTexParameterf`, `glTexImage2D`, dst.) di semua library yang di-load oleh game:

- **Mode Filter (aman, default)**: memaksa texture filter `GL_LINEAR` → `GL_NEAREST`. Tekstur jadi tampak burik/pixelated tanpa mengubah ukuran apa pun. Overhead CPU hampir nol.
- **Mode Texture (agresif)**: di atas itu, `glTexImage2D` / `glTexSubImage2D` juga **menurunkan resolusi tekstur saat upload** (box-filter downsample) sesuai level 1–5 (faktor 2x–6x). Visual pixel jauh lebih kuat, tapi beban CPU naik dan beberapa engine bisa glitch — kalau terjadi, kembali ke Mode Filter.

Ini bukan downscale layar: resolusi framebuffer dan rendering 3D tetap penuh, yang diubah hanya cara tekstur di-sample/di-upload.

## Risiko ban — BACA

**Modul ini menyuntik proses game. PUBG Mobile dan Free Fire memakai anti-cheat ACE yang aktif di dalam proses game.** Ini risiko yang tidak bisa dihilangkan:

- Anti-cheat bisa mendeteksi library asing / hook di proses dan menandai akun → **banned**.
- Modul ini **tidak, tidak pernah, dan tidak akan** berusaha bypass atau mengelabui anti-cheat apa pun.
- Gunakan **akun cadangan** untuk mencoba. Jangan pakai akun utama/turnamen.
- Jangan tambahkan game ke Denylist Magisk — itu justru mematikan modul, bukan melindungi akun.

## Install

1. Magisk → Pengaturan → pastikan **Zygisk = ON** → reboot.
2. Magisk → Modul → Install from storage → pilih `PixelDown-v1.0.0.zip`.
3. Reboot.
4. Buka **Magisk → Modul → Pixel Downgrader → WebUI** (atau via WebUIX/KernelSU jika tombol WebUI tidak muncul).

Jika WebUI tidak bisa membaca/menyimpan (API exec tidak tersedia di aplikasi kamu), WebUI otomatis menampilkan fallback manual: salin config, lalu terapkan lewat terminal root:

```sh
su -c "printf '%s\n' 'enabled=1' 'com.tencent.igfit=1' 'com.tencent.igfit.level=3' 'com.tencent.igfit.mode=texture' 'com.dts.freefireth=1' 'com.dts.freefireth.level=2' 'com.dts.freefireth.mode=filter' > /data/adb/modules/pixel_down/config.prop"
```

## WebUI

- **Master toggle**: aktif/nonaktif seluruh modul.
- **Per game**: toggle aktif, **Mode** (Filter / Texture), **Level burik 1–5** (1 ringan, 5 paling burik).
- Simpan, lalu **restart game** — config dibaca saat proses game dibuat.

Config tersimpan di `/data/adb/modules/pixel_down/config.prop`.

## Struktur

```
pixel_down/
├── module.prop        # metadata modul
├── customize.sh       # installer (cek Zygisk, config)
├── service.sh         # boot script ringan
├── config.prop        # config default
├── webroot/index.html # WebUI offline (tanpa CDN)
├── jni/               # source C++ (module.cpp, zygisk.hpp, ndk-build)
└── zygisk/
    ├── armeabi-v7a.so # arm32 (contoh: Galaxy A02s)
    └── arm64-v8a.so   # arm64
```

## Build dari source

```sh
export NDK=/path/to/android-ndk-r26d
$NDK/ndk-build -j$(nproc)
# hasil: libs/<abi>/libpixel_down.so → zygisk/<abi>.so
```

## Keterbatasan

- Game yang resolve fungsi GL via `dlsym` runtime (bukan linkage GOT) tidak ter-hook.
- Engine berbasis Vulkan tidak terpengaruh (hook ini GLES saja).
- Mode Texture bersifat eksperimental: sub-texture update (atlas streaming) bisa punya artefak minor.
- Anti-cheat dapat menganggap injeksi ini sebagai kejanggalan. Risiko sepenuhnya di kamu.

## Atribusi & Lisensi

- `jni/zygisk.hpp` berasal dari [topjohnwu/Magisk](https://github.com/topjohnwu/Magisk) (GPL-3.0).
- Lisensi proyek: **GPL-3.0** (lihat LICENSE).
