[![CI](https://github.com/dzakwanversipacil/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/dzakwanversipacil/myportofolio_mobile/actions/workflows/main.yaml)

# MyPortfolio Mobile

A personal portfolio mobile application
developed using Flutter.

## Features

- Personal information cards
- Responsive portfolio action grid
- Project, experience, and education forms
- Form validation and date picker inputs
- Experience summary dialog
- Navigation from action cards and a shared drawer
- Token login/logout against the Django REST Framework backend
- Project and experience lists/details fetched from the API
- Authenticated project and experience creation (`Authorization: Token <key>`)
- GitHub Actions CI (format, analyze, tests) and a release APK artifact

## Tech Stack

- Flutter
- Dart
- Material Design 3

## Project Structure

```text
lib/
|-- app_routes.dart
|-- config.dart
|-- main.dart
|-- models/
|   |-- experience.dart
|   `-- project.dart
|-- screens/
|   |-- education_form.dart
|   |-- experience_detail_screen.dart
|   |-- experience_form.dart
|   |-- experience_list_screen.dart
|   |-- login_screen.dart
|   |-- menu.dart
|   |-- project_detail_screen.dart
|   |-- project_form.dart
|   `-- project_list_screen.dart
|-- services/
|   |-- api_client.dart
|   `-- auth_state.dart
`-- widgets/
    |-- auth_guard.dart
    |-- left_drawer.dart
    `-- project_card.dart
test/
|-- models/experience_test.dart
|-- services/api_client_test.dart
`-- widget_test.dart
```

## Backend

- Django backend repository: https://github.com/dzakwanversipacil/myportofolio
- Deployed web/API: https://dzakwan-farabi-myportofolio.pws.cs.ui.ac.id (REST API under `/api/v1/`)

## Setup and Installation

1. Clone the repository.
2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Generate the `json_serializable` code (`*.g.dart` files are gitignored, so this step is required after every fresh clone or model change):

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Check and test:

   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```

5. Run the app, pointing it at the Django backend with `API_BASE_URL` (default: `http://10.0.2.2:8000`, the host machine as seen from the Android emulator):

   ```bash
   # Android emulator + local Django server
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

   # Chrome/Web + local Django server
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

   # Deployed backend
   flutter run --dart-define=API_BASE_URL=https://dzakwan-farabi-myportofolio.pws.cs.ui.ac.id
   ```

## Individual Assignment Reflections

### Tugas 7

1. _Widget tree_ merupakan struktur hierarkis yang menggambarkan hubungan antar-_widget_ dalam sebuah aplikasi Flutter. Setiap _widget_ dapat memiliki satu atau lebih _widget_ lain sebagai _child_, sehingga membentuk struktur seperti _tree_. _Parent widget_ bertanggung jawab mengatur _layout_, konfigurasi, maupun _behavior_ dari _widget_ _child_-nya.

2. Widget yang digunakan dalam proyek portofolio versi _mobile_ ini beserta fungsinya adalah sebagai berikut:

- MyApp: Widget utama yang menjadi titik awal struktur aplikasi dan mengatur konfigurasi dasar melalui MaterialApp.
- MaterialApp: Menyediakan konfigurasi aplikasi berbasis Material Design, termasuk tema, judul, dan halaman awal.
- MyHomePage: Widget halaman utama yang menampilkan informasi pemilik portofolio dan menu navigasi. Widget ini menggunakan StatelessWidget karena tidak mengelola state internal yang berubah secara dinamis.
- Scaffold: Menyediakan struktur dasar halaman aplikasi, seperti AppBar dan area konten utama.
- AppBar: Menampilkan bilah navigasi pada bagian atas aplikasi yang berisi judul MyPortfolio.
- Padding: Memberikan jarak di antara batas halaman dan konten agar tampilan lebih rapi.
- Column: Menyusun beberapa widget anak secara vertikal.
- Row: Menyusun widget anak secara horizontal, seperti tiga kartu informasi profil.
- InfoCard: Widget kustom yang digunakan untuk menampilkan informasi NPM, nama, dan kelas dalam bentuk kartu.
- Card: Menampilkan informasi profil dalam bentuk kartu dengan efek elevasi atau bayangan.
- Container: Menyediakan wadah untuk mengatur ukuran, padding, dan tata letak konten.
- SizedBox: Memberikan jarak atau ruang kosong dengan ukuran tertentu di antara widget.
- Center: Menempatkan widget anak pada posisi tengah area yang tersedia.
- GridView.count: Menampilkan kumpulan kartu menu dalam bentuk grid dengan jumlah kolom yang telah ditentukan.
- ItemCard: Widget kustom yang merepresentasikan tombol aksi portofolio dan menangani interaksi ketika kartu ditekan.
- Material: Menyediakan permukaan visual untuk kartu menu, termasuk warna latar dan bentuk sudut.
- InkWell: Memberikan kemampuan interaksi sentuhan (tap) pada kartu menu.
- Icon: Menampilkan ikon yang merepresentasikan setiap aksi, seperti melihat proyek, menambahkan proyek, dan logout.
- Text: Menampilkan teks, seperti judul aplikasi, informasi profil, pesan sambutan, dan nama tombol.
- SnackBar: Menampilkan notifikasi sementara ketika pengguna menekan salah satu tombol menu.

Selain widget tersebut, proyek ini juga memanfaatkan beberapa API dan kelas support Flutter, seperti MediaQuery untuk memperoleh informasi ukuran layar, Theme.of(context) untuk mengakses tema aplikasi, serta ScaffoldMessenger untuk menampilkan SnackBar.

3. MaterialApp merupakan _widget_ yang menyediakan konfigurasi dasar untuk aplikasi Flutter yang menggunakan prinsip desain Material Design. _Widget_ ini mengatur berbagai aspek aplikasi, seperti tema visual (_theme_), judul aplikasi, navigasi, serta halaman awal yang ditampilkan melalui properti _home_.

4. StatelessWidget adalah _widget_ yang tidak memiliki state internal yang dapat berubah selama siklus hidup _widget_. Tampilan _widget_ ditentukan berdasarkan konfigurasi atau data yang diterima. _Widget_ ini cocok digunakan ketika tampilan hanya perlu menampilkan informasi dan tidak perlu mengelola perubahan data secara mandiri.

Sebaliknya, StatefulWidget adalah _widget_ yang memiliki _state_ yang dapat berubah selama aplikasi berjalan. Perubahan _state_ biasanya dilakukan menggunakan metode setState(), yang akan memberi tahu Flutter bahwa _widget_ perlu di-_rebuild_ untuk menampilkan kondisi terbaru.

5. BuildContext merupakan objek yang merepresentasikan lokasi sebuah _widget_ di dalam _widget tree_. Setiap _widget_ memiliki BuildContext yang dapat digunakan untuk mengetahui posisi _widget_ tersebut dalam hierarki aplikasi dan mengakses informasi maupun layanan yang disediakan oleh _widget_-_widget_ induknya.

BuildContext penting karena memungkinkan sebuah _widget_ berinteraksi dengan lingkungan di sekitarnya tanpa harus menerima seluruh konfigurasi secara langsung. Contohnya, BuildContext dapat digunakan untuk mengakses tema aplikasi, ukuran layar, serta menampilkan notifikasi.

Dalam proyek ini, BuildContext digunakan pada metode _build_ milik MyHomePage dan InfoCard. Salah satu contohnya adalah:

`color: Theme.of(context).colorScheme.primary,`

Kode tersebut menggunakan context untuk mengakses konfigurasi tema dari _widget_ induk dan mengambil warna utama aplikasi.

6. _Hot reload_ merupakan fitur Flutter yang memungkinkan developer menerapkan perubahan kode ke aplikasi yang sedang berjalan tanpa harus memulai ulang aplikasi dari awal. Fitur ini bekerja dengan meng-_load_ perubahan kode dan _rebuild widget_ yang terdampak, sementara _state_ aplikasi yang sedang berjalan umumnya tetap dipertahankan.

Sebagai contoh, ketika mengubah warna pada ThemeData, memperbaiki tata letak InfoCard, atau mengubah ukuran teks pada ItemCard, developer dapat menggunakan _hot reload_ untuk melihat hasil perubahan dengan cepat tanpa kehilangan _state_ aplikasi yang sedang berjalan.

Sementara itu, _hot restart_ merupakan proses _restart_ aplikasi Flutter dari awal dengan menjalankan kembali fungsi main(). Berbeda dengan _hot reload_, proses ini menghapus _state_ aplikasi yang sebelumnya tersimpan dan menginisialisasi ulang aplikasi, tetapi tidak perlu membangun ulang seluruh proses kompilasi _native_ seperti pada _full restart_.

_Full restart_ diperlukan ketika perubahan yang dilakukan tidak dapat diterapkan hanya melalui mekanisme _hot reload_ maupun _hot restart_, terutama jika berkaitan dengan kode _native_, konfigurasi platform, atau perubahan dependensi yang memerlukan proses _rebuild_.

## AI Disclosure

Saya menggunakan ChatGPT sebagai Generative AI yang digunakan untuk memahami perubahan yang harus saya terapkan secara garis besar pada proyek ini agar selaras dengan proyek versi webnya, serta memahami beberapa materi mengenai Flutter. Meskipun begitu, saya melakukan chat tersebut dalam mode temporer sehingga tidak bisa di-share. Berikut merupakan prompt list yang saya gunakan:

"Dengan tugas sederhana seperti ini, dan dengan proyek web saya yang seperti ini, bagaimana saya bisa menerapkan perubahan yang sesuai?"
"Jelaskan mengenai [nama materi]."
"Apa perbedaan [nama materi] dan [nama materi]? Jelaskan secara detail dan sesuaikan dengan pemahaman pemula Flutter."

### Tugas 8

1. `Navigator.push()` menambahkan _route_ baru ke bagian teratas _navigation stack_, sehingga halaman sebelumnya tetap tersimpan dan dapat dituju kembali. `Navigator.pushReplacement()` mengganti _route_ teratas sehingga halaman yang digantikan tidak lagi menjadi tujuan saat pengguna kembali. `Navigator.pop()` menghapus _route_ teratas dan menampilkan halaman sebelumnya. Kartu **Tambah Pengalaman** dan **Tambah Pendidikan** menggunakan `Navigator.push()` dengan `MaterialPageRoute`. Opsi **Home** pada drawer menutup drawer lalu menggunakan `pushNamedAndRemoveUntil()` agar pengguna pasti kembali ke halaman utama tanpa menyisakan tumpukan halaman formulir. `Navigator.pop()` juga digunakan oleh tombol **Tutup** untuk menutup dialog ringkasan.

2. `Scaffold` menyediakan struktur halaman yang konsisten berupa `AppBar`, `Drawer`, dan `body`. `AppBar` seluruh halaman memperoleh warna dan warna teks dari `AppBarTheme` pada `MaterialApp`, sedangkan `LeftDrawer` yang sama dipasang pada halaman utama, formulir proyek, dan formulir pengalaman. Contoh konsistensi tema adalah warna indigo pada `AppBar` dan `DrawerHeader` di seluruh halaman.

3. Formulir dibungkus `SafeArea` dan `SingleChildScrollView` agar seluruh input serta tombol **Simpan** tetap dapat dijangkau ketika layar pendek atau papan ketik tampil. `Padding` 16 piksel menjaga jarak konten dari tepi, `SizedBox` memberi jarak antarkomponen, dan kombinasi `Center` dengan `ConstrainedBox(maxWidth: 720)` menjaga formulir nyaman dibaca pada layar lebar tanpa merusak tampilan ponsel.

4. `GlobalKey<FormState>` memberi akses ke state dari widget `Form`. Setiap `TextFormField` memiliki `validator`, lalu tombol **Simpan** memanggil `validate()` melalui key tersebut. `validate()` menjalankan semua validator dan hanya menampilkan dialog jika semuanya mengembalikan `null`. Contoh nilai yang ditolak adalah judul yang hanya berisi spasi, URL gambar selain HTTP/HTTPS, tanggal mulai yang belum dipilih, atau tanggal selesai yang lebih awal daripada tanggal mulai. Jenis input atau papan ketik saja belum cukup karena hanya membantu cara pengguna mengetik dan tidak menjamin isi mempunyai format atau hubungan data yang valid.

## AI Disclosure

Saya menggunakan ChatGPT/Codex sebagai Generative AI untuk membantu membaca spesifikasi Tugas 8, membandingkan model `Experience` dan `Education` pada proyek web, menyusun form Flutter, merapikan navigasi, menulis widget test, dan meninjau dokumentasi. Strategi _prompting_ yang dipakai adalah memberikan dokumen tugas serta kedua repositori sebagai konteks, meminta implementasi bertahap, lalu meminta verifikasi melalui `flutter analyze` dan `flutter test`.

Bagian yang dibantu secara spesifik mencakup validasi teks, URL, dan urutan tanggal; penggunaan date picker; dialog ringkasan untuk pengalaman dan pendidikan; route dan drawer; layout responsif; helper form yang dapat digunakan ulang; serta skenario pengujian. Hasil AI tidak digunakan mentah, field formulir diperiksa kembali terhadap model Django, navigasi kartu disesuaikan agar memakai `Navigator.push()` sesuai rubrik, dan masalah overflow pada drawer diperbaiki berdasarkan hasil widget test. Selain itu, AI juga memiliki beberapa kesalahan dalam memberikan contoh sintaks kode yang sesuai sehingga harus disesuaikan lagi dengan proyeknya.

Percakapan pengerjaan ini tersimpan dalam sesi Codex. Contoh _prompt_ yang digunakan:

- "Dengan tugas sederhana seperti ini, dan dengan proyek web saya yang seperti ini, bagaimana saya bisa menerapkan perubahan yang sesuai?"
- "Jelaskan mengenai [nama materi]."
- "Apa perbedaan [nama materi] dan [nama materi]? Jelaskan secara detail dan sesuaikan dengan pemahaman pemula Flutter."

### Assignment 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` membuat konversi JSON dihasilkan otomatis dari satu sumber, yaitu kelas model `Experience`, sehingga nama properti Dart yang _camelCase_ (`startDate`, `endDate`, `imageUrl`) selalu dipetakan ke nama field DRF yang _snake_case_ (`start_date`, `end_date`, `image_url`). Jika widget membangun `Map` mentah sendiri, mudah sekali terjadi salah ketik atau salah format kunci, misalnya mengirim `{'startDate': ...}`. Serializer Django akan menganggap `start_date` kosong (field-nya `null=True`), sehingga data tersimpan tanpa tanggal mulai tanpa ada error apa pun. `@JsonKey(includeToJson: false)` pada `id` (serta `love_count`, `is_loved`, dan `loved_by_names` yang dihitung server) memastikan field tersebut hanya dibaca dari respons dan tidak pernah ikut dikirim saat `POST`, sehingga klien tidak mencoba mengirim `id` buatan sendiri ke field `read_only`. Selain itu, model memberi tipe yang jelas (`DateTime?`, `int`) dan nilai _default_ (misalnya `image_url` yang `null` menjadi `''`), sehingga widget tidak perlu melakukan _casting_ dan _null check_ manual. Perilaku ini juga diuji di `test/models/experience_test.dart` dan `test/services/api_client_test.dart`.

2. `Future` untuk `FutureBuilder` dibuat di `initState()` karena `build()` dapat dipanggil berkali-kali (misalnya saat `setState`, perubahan `MediaQuery`/tema, atau saat drawer dibuka). Jika `getExperiences()` dipanggil langsung di dalam `build()`, setiap _rebuild_ akan membuat request HTTP baru, `FutureBuilder` kembali ke status _loading_ (tampilan berkedip), bahkan dapat menimbulkan _loop_ request ketika hasilnya memicu _rebuild_. Dengan menyimpan `Future` di _state_, request hanya terjadi sekali, dan request baru hanya dibuat secara eksplisit melalui `_reload()` (tombol **Retry**, _pull-to-refresh_, atau setelah data baru berhasil disimpan). `ApiClient` melempar `ApiException` alih-alih mengembalikan `null` untuk respons non-2xx agar kegagalan tidak tersembunyi. Kode status tetap tersimpan (`statusCode`), sehingga pemanggil bisa membedakan kasus 401 (token tidak valid: sesi dihapus dan pengguna diminta login ulang) dari 400/500 (cukup menampilkan SnackBar). Selain itu, `FutureBuilder` otomatis masuk ke cabang `snapshot.hasError`, dan tipe kembalian tetap non-nullable sehingga tidak perlu _null check_ di setiap pemanggil.

3. `SessionAuthentication` milik Django/DRF menyimpan status login di sisi server dan mengandalkan _cookie_ `sessionid` yang dikirim browser secara otomatis, sehingga request yang mengubah data juga wajib dilindungi token CSRF. Sementara itu, `TokenAuthentication` memakai token acak per pengguna yang dikirim secara eksplisit pada setiap request melalui header `Authorization: Token <key>`. Aplikasi Flutter _native_ tidak memiliki _cookie jar_ dan alur CSRF seperti browser, sehingga token lebih sederhana: token didapat sekali dari `/api/v1/auth/token/`, disimpan di `AuthState`, lalu dilampirkan pada request yang membutuhkan autentikasi (bersifat _stateless_ dari sudut pandang request). `SessionAuthentication` tetap diaktifkan karena aplikasi web Django, halaman admin, dan _browsable API_ DRF tetap memakai login berbasis sesi melalui browser. DRF akan mencoba setiap kelas autentikasi secara berurutan, sehingga kedua klien dapat berjalan berdampingan.

4. Workflow `.github/workflows/main.yaml` memiliki dua _job_. Job `build` memakai _reusable workflow_ `very_good_workflows/flutter_package.yml`: menyiapkan Flutter (versi dipin ke 3.47.9 agar sama dengan SDK lokal), menjalankan `flutter pub get`, langkah `setup` berupa `dart run build_runner build --delete-conflicting-outputs`, memeriksa format (`dart format --set-exit-if-changed lib test`), menjalankan `flutter analyze lib test`, lalu `flutter test --coverage` dengan ambang `min_coverage` (file `*.g.dart` dikecualikan dari _coverage_). Job ini dapat juga menjalankan _spell check_ bila diaktifkan. Job `build_apk` hanya berjalan jika `build` lulus (`needs: build`). Job tersebut membuat ulang kode `*.g.dart` dengan `build_runner`, menjalankan `flutter build apk --release`, lalu mengunggah `app-release.apk` sebagai _artifact_ `app-release-apk` yang dapat diunduh dari halaman _run_. File `*.g.dart` tetap di-_gitignore_ walaupun CI membutuhkannya karena file tersebut merupakan hasil _generate_ yang sepenuhnya dapat direproduksi dari kelas model. Jika di-_commit_, file tersebut dapat basi (tidak sinkron dengan model), menimbulkan _merge conflict_ yang tidak perlu, dan mengotori _diff_. Karena itu, CI selalu membuatnya ulang dengan `build_runner` sebelum `analyze`, `test`, dan `build`, sama seperti langkah setup lokal.

## AI Disclosure

Pada Tugas 9, saya menggunakan Claude sebagai Generative AI yang digunakan untuk memahami perubahan yang harus saya terapkan secara garis besar pada proyek ini agar selaras dengan proyek versi webnya, serta memahami beberapa materi mengenai Flutter.

Bagian yang dibantu mencakup model `Experience` (`json_serializable`), method `getExperiences`/`createExperience` pada `ApiClient`, layar daftar dan detail Experience, integrasi ke kartu menu dan drawer, _refactor_ formulir Experience agar mewajibkan login dan mengirim `POST` dengan token, unit test dengan `MockClient`, serta investigasi CI yang gagal.

AI tidak dapat membuka log GitHub Actions tanpa login, sehingga penyebab kegagalan CI disimpulkan dari status setiap _step_ (yang gagal adalah `Analyze`) dan dari perbedaan versi Flutter di runner dengan versi lokal. Selama proses pengujian, ditemukan bahwa beberapa layar dari Tutorial 10 masih mengimpor `package:flutter/material.dart` padahal aplikasi memakai `MaterialApp` dari `material_ui`. Hal ini menyebabkan `TextField` pada layar login gagal mendapatkan `MaterialLocalizations`, sehingga import tersebut diperbaiki. _Endpoint_ `/api/v1/experience/` dan field-field model dicocokkan secara manual dengan `ExperienceSerializer` pada repositori Django. Seluruh kode dan jawaban tetap saya tinjau ulang sebelum dikumpulkan.
