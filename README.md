# Band Sequencer Pro - Flutter App 🎵

Aplikasi **Band Sequencer Pro** versi Flutter cross-platform (Android, iOS, Desktop) yang mengekspor seluruh fungsionalitas live multitrack audio sequencer interaktif dari versi Web/PWA menjadi aplikasi native berperforma tinggi.

---

## ✨ Fitur Unggulan

1. **Live Multitrack Audio Engine**:
   - Pemutaran multitrack audio simultan dengan kontrol volume independen per track.
   - Fitur Mute / Solo untuk setiap instrumen band (*Vocal, Lead Guitar, Rhythm Guitar, Bass, Drum, Keyboard*).
   - Pengaturan tempo/BPM real-time dengan tombol `+` / `-`, input angka, dan fitur **Tap Tempo**.
   - Scrubbing & seeking progress bar yang presisi.

2. **Sinkronisasi Sesi Latihan (Host & Member)**:
   - **Host Mode**: Membuat room latihan, membagikan Room ID, dan mengelola setlist lagu serta track audio.
   - **Member Mode**: Bergabung ke sesi menggunakan Room ID untuk sinkronisasi otomatis status Play/Pause, BPM, dan posisi lagu.
   - Protokol real-time P2P Socket lokal berlatensi sangat rendah, ideal untuk studio latihan tanpa ketergantungan koneksi internet publik.

3. **8-Step Interactive Beat Visualizer**:
   - Visualisasi ketukan 8-step interaktif yang sinkron dengan ketukan drum/metronom lagu.
   - Ketukan downbeat beriluminasi warna hijau emerald (`#22C55E`) dan cyan (`#38BDF8`).

4. **Desain UI/UX Studio Hardware Glassmorphism**:
   - Skema warna gelap obsidian (`#0A0B0E`) dengan aksen neon studio audio modern.
   - Dukungan dwi-bahasa (Bahasa Indonesia & English).
   - Floating *Now Playing Banner* saat musisi meninjau lagu lain dalam setlist.

---

## 📁 Struktur Direktori

```text
flutter_band_sequencer/
├── assets/
│   └── images/
│       ├── app_icon.png           # Master Hi-Res icon
│       └── icon-maskable.png      # Android Adaptive icon
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml   # Izin audio & jaringan
├── lib/
│   ├── main.dart                  # Entry point aplikasi
│   ├── models/
│   │   ├── room_model.dart        # Model sesi room
│   │   ├── song_model.dart        # Model lagu, BPM, & durasi
│   │   ├── track_model.dart       # Model track individual
│   │   └── user_model.dart        # Model profil & peran anggota band
│   ├── providers/
│   │   └── room_provider.dart     # State management terpusat (ChangeNotifier)
│   ├── screens/
│   │   ├── intro_screen.dart      # Halaman awal (Pilih Host / Member)
│   │   ├── setup_room_screen.dart # Form pembuatan room (Host)
│   │   ├── join_room_screen.dart  # Form bergabung room (Member)
│   │   └── player_lobby_screen.dart # Konsol utama live sequencer & setlist
│   ├── services/
│   │   ├── audio_manager.dart     # Audio playback engine & beat sync
│   │   └── p2p_sync_service.dart  # Sinkronisasi socket P2P
│   ├── theme/
│   │   └── app_theme.dart         # Palet warna & tipografi studio
│   ├── utils/
│   │   └── translations.dart      # Kamus lokalisasi ID & EN
│   └── widgets/
│       ├── beat_visualizer.dart   # Visualisasi bar 8-step beat
│       ├── glass_card.dart        # Kontainer kartu glassmorphism
│       ├── now_playing_banner.dart# Banner mengambang lagu aktif
│       ├── song_card.dart         # Kartu setlist akordeon interaktif
│       └── track_item.dart        # Baris fader volume & status track
└── pubspec.yaml                   # Dependensi & konfigurasi aset
```

---

## 🚀 Cara Menjalankan & Membangun APK

### 1. Prasyarat
Pastikan Flutter SDK sudah terpasang di komputer Anda:
```bash
flutter doctor
```

### 2. Unduh Dependensi
Buka terminal di dalam folder `flutter_band_sequencer` dan jalankan:
```bash
cd flutter_band_sequencer
flutter pub get
```

### 3. Generate Icon Aplikasi Native
Untuk memperbarui launcher icon Android & iOS menggunakan asset yang sudah disiapkan:
```bash
dart run flutter_launcher_icons
```

### 4. Jalankan Aplikasi (Debug)
Hubungkan perangkat Android via USB atau buka emulator, lalu jalankan:
```bash
flutter run
```

### 5. Build APK Rilis Android
Untuk membuat file installer `.apk`:
```bash
flutter build apk --release
```
File APK siap instal akan berada di:
`build/app/outputs/flutter-apk/app-release.apk`
