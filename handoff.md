# handoff.md — StudyBuddy (Flutter, Offline-First)

_Terakhir diperbarui: TAHAP 5C (kode) selesai. Sisa HANYA verifikasi di mesin ber-Flutter. Tahap 4 = fitur final._

## 1. Status Pengerjaan

| File / Layar | Status |
|---|---|
| `pubspec.yaml`, `utils/formatters.dart`, `models/*`, `theme/app_theme.dart`, `services/seed_data.dart`, `services/storage_service.dart` | DONE (Tahap 1) |
| `main.dart`, `onboarding_screen.dart`, `auth/login_screen.dart`, `auth/create_account_screen.dart`, `widgets/field_label.dart` | DONE (Tahap 2) |
| `dashboard_screen.dart`, `tasks_screen.dart`, `widgets/task_form_sheet.dart`, `widgets/screen_top_bar.dart`, `widgets/primary_action_button.dart` | DONE (Tahap 3) |
| `calendar_screen.dart`, `widgets/event_form_sheet.dart` | DONE (Tahap 4) |
| `groups_screen.dart`, `group_detail_screen.dart` (agenda & catatan lokal, tanpa chat/video call) | DONE (Tahap 4) |
| `analytics_screen.dart` (bar/progress bawaan Flutter) | DONE (Tahap 4) |
| `settings_screen.dart` (tema nyata, toggle tersimpan, edit profil, reset demo, logout) | DONE (Tahap 4) |
| `main_shell.dart` (6 tab asli, placeholder dihapus) | DONE (Tahap 4) |

## 2. Struktur Folder Final

```
lib/
├─ main.dart
├─ theme/app_theme.dart
├─ utils/formatters.dart
├─ models/ (user_profile, task_item, event_item, study_group_item, app_settings)
├─ services/ (seed_data, storage_service)
├─ widgets/ (field_label, screen_top_bar, primary_action_button, task_form_sheet, event_form_sheet)
└─ screens/
   ├─ onboarding_screen.dart, main_shell.dart
   ├─ auth/ (login_screen, create_account_screen)
   ├─ dashboard_screen.dart, tasks_screen.dart, calendar_screen.dart
   ├─ groups_screen.dart, group_detail_screen.dart
   └─ analytics_screen.dart, settings_screen.dart
```

## 3. Key shared_preferences
`sb_user_profile`, `sb_is_logged_in`, `sb_settings`, `sb_tasks`, `sb_events`, `sb_groups`, `sb_activity_days`, `sb_seeded`.

## 4. Checklist Uji Manual
1. Install bersih -> Onboarding 4 slide -> Skip/Get Started -> Create Account -> Dashboard "Hello, {nama}!" dengan 7/12, 4.5h, 8 courses (jumlah mata kuliah semester demo).
2. Tasks: tambah, edit (tap kartu), hapus (geser kiri + Undo), centang selesai -> angka Dashboard & Analytics ikut berubah. Cek search dan 4 filter chip.
3. Calendar: pilih tanggal, ganti Month/Week/Day, navigasi < >, tambah/edit/hapus event; titik muncul di tanggal berisi event; Dashboard "Upcoming Events" ikut.
4. Groups: Create Group, buka detail, tambah/hapus anggota, agenda, catatan.
5. Analytics: 3 tab (Study Time, Tasks, Distribution).
6. Settings: Light/Dark/System berubah langsung & bertahan setelah restart; toggle notifikasi bertahan; Edit Profile mengubah sapaan Dashboard; Reset demo data; Log Out -> Log In -> masuk lagi (data tetap).
7. Tutup & buka ulang aplikasi: langsung ke Dashboard jika masih login.

## 5. Catatan
- Gambar belum dibundel (`assets/images/intro_1..4.png`, `group_banner.png`); semua layar punya `errorBuilder`.
- Password disimpan lokal tanpa hash (hanya demo).
- Notifikasi hanya berupa toggle tersimpan (belum ada penjadwalan notifikasi nyata).
- `intl` di pubspec belum dipakai; boleh dihapus.
- Study Streak dihitung dari `sb_activity_days` (hari saat tugas diselesaikan).

## 6. Instruksi Lanjutan
Semua tahap selesai. Jika ingin lanjut: notifikasi lokal nyata (`flutter_local_notifications`), hash password, tes widget, atau menambah gambar asli.

## 7. Pembaruan Pasca-Tahap 4 (flutter analyze bersih)
- Migrasi `package:flutter/material.dart` -> `package:material_ui/material_ui.dart` di seluruh `lib/` (Flutter >= 3.47 mendeprekasi material.dart). Dependensi `material_ui: ^1.11.1` ditambahkan.
- `name` di pubspec diubah menjadi `student_buddy` (sesuai nama proyek/import test); `intl` yang tidak terpakai dihapus.
- `const _SectionHeader(...)` di `group_detail_screen.dart`; `formatters.dart` memakai komentar `//` (bukan `///` menggantung).
- `test/widget_test.dart` diganti dengan smoke test StudyBuddy (onboarding & Skip -> Create Account).
- `analysis_options.yaml` ditambahkan (flutter_lints + prefer_const_constructors); folder `assets/images/` disiapkan (`.gitkeep`).


---

# TAHAP 5 — Multi-bahasa (Indonesia default + English) & data demo sesuai KRS

Dikerjakan bertahap karena ~400 teks UI tersebar di 20+ file. Flutter/Dart TIDAK tersedia di lingkungan pengerjaan,
jadi **belum ada `flutter analyze` / run**. Jalankan `flutter pub get && flutter analyze` dulu di Tahap 5B dan perbaiki
error kecil bila ada (terutama `const` yang membungkus `S.t(...)`).

## 5A — SELESAI (tahap ini)
Fondasi i18n:
- `lib/l10n/app_strings.dart` (BARU): `enum AppLang {id, en}`, kelas `S` dengan `S.current`, `S.t('kunci', {'param': 'nilai'})`,
  `S.quotes`, `S.weekdays`, `S.months`. Dua tabel: `_id` (default) dan `_en`. Kunci hilang -> fallback EN -> nama kunci.
  Menambah bahasa: tambah nilai enum + 1 Map baru + daftarkan di `_tables`.
- `models/app_settings.dart`: field `language` (default `AppLang.id`), tersimpan di key `sb_settings`.
- `services/storage_service.dart`: `S.current` diset di `init()` & `updateSettings()`; `setLanguage(lang)` menerjemahkan ulang
  data demo bawaan (cocokkan berdasarkan `id`; hanya jika teks belum diubah pengguna). Data buatan pengguna tidak disentuh.
- `utils/formatters.dart`: semua tanggal/durasi/label tenggat/aktivitas mengikuti bahasa (ID: "Senin, 15 Mei", jam 24 jam "15:00", "2j 30m").
- `models/task_item.dart` (label prioritas & status), `models/user_profile.dart` (fallback "Mahasiswa") memakai `S.t`.
- `services/seed_data.dart` (DITULIS ULANG): 8 mata kuliah nyata dari KRS (Cloud Networking dan Cybersecurity, Machine Learning,
  Pengolahan Citra, Penulisan Ilmiah, Visualisasi Data dan Dashboard, Kriptografi dan Steganografi, Pemrograman Mobile, TOEFL/IELTS).
  12 tugas (7 selesai = 270 menit = 4.5 jam; 5 belum), 9 acara (8 jadwal kuliah asli: hari/jam/ruang dari KRS + 1 belajar kelompok),
  3 kelompok (INF3253, INF2553, INF3253). Dashboard kini menampilkan **8 Courses** (bukan 5).
- Layar yang SUDAH dimigrasi ke `S.t`: `main_shell.dart` (+listen storage agar label tab berganti), `dashboard_screen.dart`,
  `settings_screen.dart` (+ bagian **Language/Bahasa** dengan 2 pilihan), `auth/login_screen.dart`, `auth/create_account_screen.dart`,
  `onboarding_screen.dart`.

## 5B — SELESAI
Semua layar & widget sisanya dimigrasi ke `S.t(...)` (kunci ada di kedua map `_id` & `_en`; paritas kunci sudah dicek skrip):
- `tasks_screen.dart`, `widgets/task_form_sheet.dart` (prefix kunci `task.`, `tf.`)
- `calendar_screen.dart` (nama hari/bulan singkat via `S.weekdaysShortSun` / `S.monthsShort`, mode Bulan/Minggu/Hari), `widgets/event_form_sheet.dart` (`cal.`, `ev.`; kategori tampil via `cat.<Kategori>`, key `kEventCategories` TIDAK diubah)
- `groups_screen.dart`, `group_detail_screen.dart` (`grp.`, `gd.`)
- `analytics_screen.dart` (`ana.`)
- `screen_top_bar.dart`, `field_label.dart`, `primary_action_button.dart`: tidak punya teks hardcoded, tidak diubah.
Catatan: `_promptText` di group_detail kini memakai `String? confirm` (bukan default const).

## 5C — SELESAI (kode)
- `widgets/language_switcher.dart` (BARU): pemilih ID | EN, dipasang di Onboarding (kiri atas), Login, dan Buat Akun (kanan atas); memakai `setState` pemanggil agar teks langsung berganti.
- Date/time picker: judul (`helpText`) dan tombol Batal/OK sudah diterjemahkan (`picker.*`) di task form, event form, dan agenda grup.
  Lokalisasi isi dialog picker: `main.dart` kini memakai `locale`, `supportedLocales` (id, en), dan `GlobalMaterialLocalizations.delegates` (dari `material_ui`, bukan flutter_localizations yang deprecated). BELUM diverifikasi di mesin ber-Flutter; jika `flutter analyze` protes soal `delegates`/`GlobalMaterialLocalizations`, tambahkan `flutter_localizations` (sdk: flutter) di pubspec dan impor dari sana.

## 6 — YANG MASIH HARUS DILAKUKAN (di komputer ber-Flutter)
1. `flutter pub get && flutter analyze` SUDAH dijalankan user: 0 error, hanya 12 info `prefer_const_constructors` di `main_shell.dart` (sudah diperbaiki dengan `const Icon(...)`). Jalankan sekali lagi untuk konfirmasi bersih.
2. Uji manual (checklist "Tambahan Tahap 5" di bawah) + ganti bahasa dari Onboarding/Login.
3. Opsional: lokalisasi penuh date picker via `flutter_localizations`; jika `test/widget_test.dart` ada, sesuaikan teks smoke test ke Indonesia ("Lewati", "Buat Akun").

## Catatan & batasan 5A
- Instalasi lama yang sudah ter-seed data Inggris lama (History 101, dst.) tidak berubah otomatis -> pakai **Atur ulang data demo** di Settings.
- Tugas/acara/grup demo yang judulnya sudah diedit pengguna tidak ikut diterjemahkan saat ganti bahasa (disengaja).
- Kode mata kuliah di KRS untuk Kriptografi dan Pemrograman Mobile sama-sama `INF3253` (apa adanya dari KRS).
- Nama mata kuliah versi Inggris di demo: Image Processing, Scientific Writing, Data Visualization and Dashboard, Cryptography and Steganography, Mobile Programming.

## Checklist uji tambahan (Tahap 5)
1. Install bersih -> semua teks Bahasa Indonesia; Dashboard "Halo, {nama}!", 7/12, 4.5j, 8 Mata Kuliah.
2. Settings -> Bahasa -> English: tab, Dashboard, Settings, tugas/acara/kelompok demo berganti Inggris; tanggal jadi "Thursday, May 15", jam 12-jam.
3. Kembali ke Bahasa Indonesia; restart app -> pilihan bertahan.
4. Calendar menampilkan 8 kuliah sesuai jadwal KRS (Sen: Cloud 10:40 & Kripto 14:00; Sel: ML 08:00, Mobile 10:40, VisData 14:00; Rab: TOEFL 10:40; Kam: Pen. Ilmiah 11:40, P. Citra 14:00).

## 8. Semester & Jadwal Kuliah (roster) — fitur baru
Jadwal kuliah diisi sekali per semester; acara `Class` di kalender dibuat otomatis tiap minggu dalam rentang tanggal semester. Acara non-kuliah tetap manual.

**Alur:** Calendar (tombol "Jadwal kuliah") atau Settings -> Jadwal Kuliah -> Tambah Semester (nama + tanggal mulai/selesai) -> buka semester -> Tambah mata kuliah (nama, kode, dosen, 1+ slot: hari, jam mulai, jam selesai opsional, ruangan).

**File baru:** `models/semester.dart` (Semester, ScheduleCourse, ScheduleSlot), `screens/schedule_screen.dart` (daftar semester + detail), `widgets/semester_form_sheet.dart`, `widgets/course_form_sheet.dart`, `widgets/picker_box.dart`.

**File diubah:** `models/event_item.dart` (field opsional `endMinutes`, `semesterId`, `slotId`, `occurrenceKey`, `overridden`; getter `isRoster`, `timeRangeLabel`), `services/storage_service.dart` (key `sb_semesters`, CRUD semester/mata kuliah, `_rebuildSemesterEvents`), `services/seed_data.dart` (jadwal KRS jadi satu semester demo 16 minggu yang mencakup hari ini; `events()` kini hanya acara manual), `l10n/app_strings.dart` (kunci `sch.*`, `ev.fromSchedule/rosterNote/deleteRosterBody`, `set.schedule*`), `screens/calendar_screen.dart`, `screens/settings_screen.dart`, `widgets/event_form_sheet.dart`, `main.dart` (import `app_strings.dart`, `GlobalMaterialLocalizations` dari material_ui).

**Aturan perilaku:**
- Acara roster punya id deterministik `r_<slotId>_<yyyy-MM-dd>`; tanggal selesai semester ikut dihitung.
- Ubah/hapus mata kuliah atau slot -> acara roster semester itu dibuat ulang; acara manual tidak disentuh.
- Ubah satu pertemuan di kalender -> ditandai `overridden`, dipertahankan saat roster dibuat ulang (selama slot, hari, dan rentang tanggalnya masih sah).
- Hapus satu pertemuan -> dicatat di `Semester.skipped` ("slotId|yyyy-MM-dd"), tidak dibuat lagi.
- Hapus semester/mata kuliah -> hanya acara roster miliknya yang ikut terhapus.
- Batas satu semester 400 hari. Semester boleh banyak; tidak ada konsep "aktif" (status Berlangsung/Akan datang/Selesai hanya label dari tanggal).
- Pengguna lama (sudah ter-seed): acara kuliah satu-kali lama tetap ada. Pakai "Atur ulang data demo" untuk mendapat semester demo baru.
- Jam selesai demo = jam mulai + SKS x 50 menit (1 SKS = 50 menit): 3 SKS = 150 menit; Penulisan Ilmiah dan TOEFL/IELTS diasumsikan 2 SKS (100 menit). Koreksi di `SeedData.semesters` bila SKS di KRS berbeda.

**Uji manual tambahan:** buat semester baru (mis. 4 minggu) -> tambah mata kuliah dengan 2 slot -> cek kalender: titik muncul tiap Senin/Kamis; ubah jam slot -> semua pertemuan ikut; hapus satu pertemuan lalu ubah slot -> pertemuan itu tidak muncul lagi; ganti bahasa -> nama semester/mata kuliah demo ikut diterjemahkan.

## 9. Pilihan mata kuliah di form tugas
Di form tugas, chip pilihan cepat kolom "Mata kuliah" kini berisi mata kuliah semester berjalan (urut hari & jam pertemuan) lalu nama yang pernah dipakai di tugas, tanpa duplikat (`StorageService.knownCourseNames`, `currentSemester`). Kolom tetap teks bebas dan tugas tetap menyimpan nama mata kuliah sebagai string, jadi data lama tidak berubah. (Hitungan "courses" di Dashboard kini ikut semester, lihat bagian 10.)

## 10. Tugas terhubung ke mata kuliah semester + statistik
- `TaskItem` punya `courseId` opsional (= `ScheduleCourse.id`). `course` (nama) tetap disimpan sebagai string, jadi data lama dan mata kuliah ketikan bebas tetap berfungsi.
- Saat tugas disimpan, nama yang cocok (tanpa beda huruf besar/kecil) dengan mata kuliah semester otomatis terhubung dan namanya dinormalkan; semester berjalan didahulukan.
- `StorageService._reconcileTasks()` (dipanggil saat start, seed, ubah/hapus mata kuliah atau semester, ganti bahasa): tugas terhubung ikut nama terbaru; mata kuliah yang dihapus memutus tautan (nama tetap); tugas bebas yang namanya sama dengan mata kuliah terhubung otomatis.
- Dashboard "courses" = jumlah mata kuliah semester berjalan (bila belum ada semester: jumlah nama berbeda di tugas). Analytics > Tasks menampilkan semua mata kuliah semester berjalan (juga yang 0/0) plus mata kuliah bebas dari tugas. Analytics > Study Time tidak berubah (hanya mata kuliah yang punya tugas selesai).
- Uji manual: ubah nama mata kuliah di Jadwal Kuliah -> tugas, kalender, dan Analytics ikut; hapus mata kuliah -> tugasnya tetap ada dengan nama lama; ketik nama mata kuliah di form tugas dengan huruf kecil -> tersimpan dengan penulisan yang benar.

---

# PERUBAHAN TERBARU — Mulai kosong, UX jadwal, kategori

- **Tanpa data dummy:** `services/seed_data.dart` dihapus. Semua data (tugas, acara, jadwal kuliah, kelompok, streak) kosong di install baru.
  Key `sb_seeded` tidak dipakai lagi. `setLanguage` hanya menyimpan pengaturan. `resetDemoData` diganti `resetAllData` (menghapus semua data,
  akun & tema tetap). Teks tombol di Settings menjadi "Hapus semua data".
- **Akses jadwal kuliah:** di Kalender, teks kecil "Jadwal kuliah" diganti kartu `_ScheduleEntryCard` (garis biru + teks "Mulai di sini" saat
  belum ada semester). Di form acara hasil jadwal kuliah ada tombol "Ubah jadwal kuliah" yang menutup form dan membuka form mata kuliah
  (`StorageService.courseForSlot`) supaya perubahan berlaku untuk semua minggu.
- **Kategori acara:** `widgets/category_picker.dart` — pill sama besar, grid 3 kolom, baris terakhir melebar, pill terpilih berwarna kategori + ikon centang.

- **Ilustrasi:** `assets/images/intro_1..4.png` dan `group_banner.png` sudah ada (ilustrasi vektor flat, dibuat dengan kode). Sumber SVG ada di
  `design/illustrations/` (tidak ikut di-bundle) bila ingin diedit. Semua layar tetap punya `errorBuilder` sebagai cadangan.
