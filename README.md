<div align="center">

<img src="assets/icon/app_icon.png" alt="Ikon StudyBuddy" width="110" />

# StudyBuddy

**Aplikasi Android offline untuk mencatat jadwal kuliah, tugas, kelompok belajar, dan progres belajar mahasiswa.**
Semua data tersimpan **di HP** - tanpa server, tanpa internet.

<br>

![Flutter](https://img.shields.io/badge/FLUTTER-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/DART-3.3+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/ANDROID-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Storage](https://img.shields.io/badge/STORAGE-SHARED__PREFERENCES-8B5CF6?style=for-the-badge&logo=databricks&logoColor=white)

![Mode](https://img.shields.io/badge/MODE-OFFLINE--FIRST-3B82F6?style=for-the-badge&logo=wifi&logoColor=white)
![Bahasa](https://img.shields.io/badge/BAHASA-ID%20%7C%20EN-F59E0B?style=for-the-badge&logo=googletranslate&logoColor=white)
![Versi](https://img.shields.io/badge/VERSI-1.0.0-10B981?style=for-the-badge&logo=semanticrelease&logoColor=white)
![Status](https://img.shields.io/badge/STATUS-BETA%20TESTING-F97316?style=for-the-badge&logo=testinglibrary&logoColor=white)
![Platform](https://img.shields.io/badge/PLATFORM-MOBILE-0EA5E9?style=for-the-badge&logo=androidstudio&logoColor=white)

<br>

[![Unduh APK](https://img.shields.io/badge/UNDUH-APK%20v1.0.0-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Yeay-15/student_buddy/releases/download/v1.0.0/StudentBuddy-v1.0.0.apk)

<br>

*Dibuat untuk mahasiswa - fokus pada kemudahan mencatat jadwal, tenggat tugas, dan belajar bersama.*

</div>

---

## 📥 Unduh Aplikasi

Mau langsung mencoba tanpa membangun dari kode? Unduh APK siap pakai:

**👉 [StudentBuddy-v1.0.0.apk](https://github.com/Yeay-15/student_buddy/releases/download/v1.0.0/StudentBuddy-v1.0.0.apk)**

Daftar rilis lengkap ada di halaman [Releases](https://github.com/Yeay-15/student_buddy/releases).

**Cara memasang:**

1. Unduh file APK di atas langsung dari HP Android.
2. Buka file yang sudah diunduh.
3. Jika diminta, izinkan **"Instal dari sumber tidak dikenal"** untuk browser atau pengelola file yang kamu pakai.
4. Ketuk **Instal**, lalu buka aplikasi **StudyBuddy**.

> Aplikasi ini masih tahap beta, jadi kamu mungkin menemukan bug. Laporan bisa dikirim lewat tab [Issues](https://github.com/Yeay-15/student_buddy/issues).

## ✨ Fitur

- 👋 **Onboarding, buat akun, dan masuk** (akun disimpan lokal di perangkat)
- 🏠 **Beranda**: ringkasan tugas selesai, jam belajar, tugas dan acara mendatang
- 🎓 **Jadwal kuliah**: buat semester, isi mata kuliah sekali, pertemuan muncul otomatis di kalender
- 📅 **Kalender**: tampilan bulan, minggu, dan hari; tambah acara dengan kategori
- ✅ **Tugas**: prioritas, tenggat, perkiraan waktu belajar, status, pencarian, dan filter
- 👥 **Kelompok belajar**: anggota, agenda pertemuan, dan catatan bersama (lokal)
- 📊 **Analitik**: waktu belajar, kemajuan tugas, dan distribusi prioritas
- ⚙️ **Pengaturan**: tema terang/gelap/ikuti sistem, bahasa, notifikasi, ubah profil, hapus semua data

## 🧰 Teknologi

- Flutter (Dart SDK `>=3.3.0 <4.0.0`)
- `shared_preferences` untuk penyimpanan lokal
- `material_ui` untuk komponen antarmuka
- `flutter_launcher_icons` untuk ikon aplikasi

## 🚀 Cara menjalankan project

> Bagian ini untuk developer yang ingin menjalankan atau mengembangkan kodenya. Kalau hanya ingin memakai aplikasi, cukup [unduh APK](#-unduh-aplikasi).

### 1. Siapkan alat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi stabil terbaru)
- Android Studio atau VS Code dengan ekstensi Flutter
- HP Android dengan **USB debugging** aktif, atau emulator Android
- [Git](https://git-scm.com/downloads)

Cek semuanya sudah siap:

```bash
flutter doctor
```

### 2. Ambil kode dari GitHub

```bash
git clone https://github.com/Yeay-15/student_buddy.git
cd student_buddy
```

### 3. Pasang dependensi

```bash
flutter pub get
```

### 4. Pastikan folder `android/` ada

Folder `android/` dibuat oleh Flutter. Kalau setelah clone folder itu tidak ada, buat dengan:

```bash
flutter create --platforms=android .
```

Perintah ini tidak menimpa kode di folder `lib/`.

### 5. Buat ikon aplikasi

```bash
dart run flutter_launcher_icons
```

Ikon dibuat dari gambar di `assets/icon/`. Jalankan ulang setiap kali gambar ikon diganti.

### 6. Jalankan aplikasi

Sambungkan HP (atau nyalakan emulator), lalu:

```bash
flutter devices   # pastikan perangkat terdeteksi
flutter run
```

### 7. Build APK untuk dibagikan

```bash
flutter build apk --release
```

Hasilnya ada di:

```
build/app/outputs/flutter-apk/app-release.apk
```

Kirim file itu ke HP lain. Penerima perlu mengizinkan **"Instal dari sumber tidak dikenal"**.

## 📁 Struktur folder

```
lib/
├─ main.dart
├─ l10n/          teks Indonesia dan English
├─ models/        tugas, acara, kelompok, semester, pengaturan
├─ screens/       layar aplikasi (beranda, kalender, tugas, kelompok, analitik, pengaturan)
├─ services/      penyimpanan lokal
├─ theme/         tema terang dan gelap
├─ utils/         format tanggal dan durasi
└─ widgets/       komponen yang dipakai ulang
assets/
├─ images/        ilustrasi onboarding dan banner kelompok
└─ icon/          gambar ikon aplikasi
```

## 📝 Catatan

- Data tersimpan di perangkat. Ganti HP atau hapus data aplikasi berarti mulai dari nol.
- Kata sandi disimpan lokal tanpa hash, jadi cukup untuk demo dan pengujian saja.
- Saklar notifikasi baru tersimpan sebagai pengaturan. Pengingat sungguhan belum ada.
- Folder `build/`, `.dart_tool/`, dan berkas APK tidak ikut di Git (lihat `.gitignore`). APK rilis dibagikan lewat halaman [Releases](https://github.com/Yeay-15/student_buddy/releases).

## 🛠️ Masalah umum

| Masalah | Solusi |
|---|---|
| `flutter: command not found` | Tambahkan folder `flutter/bin` ke PATH, lalu buka terminal baru |
| Perangkat tidak terdeteksi | Aktifkan USB debugging, atau jalankan `flutter doctor` |
| Error lisensi Android | Jalankan `flutter doctor --android-licenses` |
| Error aneh setelah ganti branch | Jalankan `flutter clean` lalu `flutter pub get` |
| APK tidak bisa dipasang | Pastikan "Instal dari sumber tidak dikenal" sudah diizinkan, dan file APK terunduh utuh |