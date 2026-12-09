# PasarJabar – PasarPedia UI v13 (GPS + harga live + akun Firebase)

Fitur baru:
- Deteksi lokasi pengguna (GPS) + izin lokasi + pembaruan otomatis saat bergerak.
- Beranda: kartu "Lokasi Anda terdeteksi" + pasar terdekat; jarak di kartu Pasar Populer.
- Daftar Pasar: jarak + perkiraan waktu tempuh di tiap pasar, tombol urut "Terdekat".
- Detail Pasar: jarak, peta (OpenStreetMap) dengan posisi Anda & pasar, tombol Rute
  (Google Maps: mobil / motor / jalan kaki) dan Buka Peta.

## 1. pubspec.yaml
dependencies:
  geolocator: ^13.0.2
  url_launcher: ^6.3.1
  flutter_map: ^7.0.2
  latlong2: ^0.9.1

flutter:
  assets:
    - assets/products/
    - assets/markets/
    - assets/news/

## 2. Android – android/app/src/main/AndroidManifest.xml
Di dalam <manifest> (di atas <application>):
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
  <uses-permission android:name="android.permission.INTERNET"/>

  <queries>
    <intent>
      <action android:name="android.intent.action.VIEW"/>
      <data android:scheme="https"/>
    </intent>
  </queries>

Jika build error soal compileSdk, di android/app/build.gradle set compileSdk 34 (atau lebih baru).

## 3. iOS – ios/Runner/Info.plist
  <key>NSLocationWhenInUseUsageDescription</key>
  <string>Lokasi dipakai untuk menampilkan jarak ke pasar terdekat.</string>
  <key>LSApplicationQueriesSchemes</key>
  <array><string>https</string></array>

## 4. Jalankan
flutter clean && flutter pub get && flutter run
(Di emulator: Extended controls > Location untuk mengatur posisi palsu.)

## Catatan
- Koordinat pasar di lib/data/market_data.dart (lat/lng) adalah PERKIRAAN pusat kota/kecamatan.
  Ganti dengan koordinat tepat dari Google Maps untuk jarak yang akurat.
- Jarak = garis lurus. Waktu tempuh = perkiraan kasar (jarak x1,3 pada 35 km/jam).
  Rute dan waktu sebenarnya ditampilkan oleh Google Maps.
- Tile peta memakai server publik OpenStreetMap (cukup untuk tugas/demo).
  Ganti userAgentPackageName di lib/widgets/market_map.dart sesuai package aplikasi Anda.


---
# Harga live (v8)

- Sumber: Panel Harga Pangan, Badan Pangan Nasional (Bapanas), rata-rata Jawa Barat.
- Diambil saat aplikasi dibuka / halaman pasar dibuka, lalu disegarkan tiap 15 menit.
- Hanya komoditas yang ada di sumber yang menjadi LIVE: cabai merah keriting, cabai rawit merah,
  bawang merah, bawang putih, beras premium & medium, minyak goreng (Minyakita), gula, tepung terigu,
  telur ayam, daging ayam, daging sapi, ikan tongkol. Produk lain tetap data contoh.
- Persen naik/turun hanya ditampilkan untuk produk LIVE (dibanding hari sebelumnya, dari sumber).
- Jika gagal dimuat, aplikasi memakai data contoh dan menampilkan alasannya.

## Tambahan pubspec.yaml
  flutter pub add http

## Jika harga LIVE gagal
1. Lihat pesan di baris status (di atas daftar produk).
2. Lihat konsol: baris "PriceService HTTP ..." menampilkan awal respons server.
3. Endpoint, kode provinsi, dan tingkat harga ada di lib/services/price_service.dart (kelas PriceConfig).
4. Di browser (Chrome) biasanya diblokir CORS. Uji di emulator/HP Android.


---
# Akun pengguna & admin dengan Firebase (v9)

Fitur: daftar, masuk, lupa kata sandi, profil tersimpan di Firestore, dan Panel Admin
(kelola berita + kelola peran pengguna). Panduan langkah demi langkah ada di jawaban chat;
ringkasannya:

1. Firebase Console: buat project, aktifkan Authentication > Email/Password,
   buat Firestore Database, lalu tempel isi `firebase/firestore.rules` di tab Rules > Publish.
2. Terminal: npm install -g firebase-tools; firebase login;
   dart pub global activate flutterfire_cli
3. Di folder project Flutter: flutterfire configure  (membuat lib/firebase_options.dart)
4. flutter pub add firebase_core firebase_auth cloud_firestore
5. Salin folder `lib/` dari zip (JANGAN menghapus lib/firebase_options.dart milik Anda).
6. Jalankan, daftar akun, lalu jadikan admin pertama lewat Firestore Console:
   koleksi users > dokumen akun Anda > ubah field role dari "user" menjadi "admin".

Keamanan: peran dijaga oleh Firestore Rules (bukan oleh tampilan aplikasi). Pendaftaran dari aplikasi
selalu berperan "user". Admin baru hanya bisa dibuat oleh admin lewat Panel Admin > Pengguna.


---
# Struktur kode (v11): satu file per halaman

lib/
  main.dart                      -> hanya main() + PasarJabarApp (tema, gerbang login, state tab)
  firebase_options.dart          -> dibuat oleh `flutterfire configure` (milik Anda, jangan dihapus)
  pages/
    main_shell.dart              -> kerangka + navigasi bawah
    home_page.dart               -> Beranda
    market_page.dart             -> Pasar (daftar + filter + urut terdekat)
    saved_page.dart              -> Tersimpan
    about_page.dart              -> Tentang
    profile_page.dart            -> Profil
    news_detail_page.dart        -> Detail berita
    market_detail_page.dart      -> Detail pasar (produk, harga, peta)
    auth_page.dart               -> Masuk / Daftar
    admin_page.dart              -> Panel Admin
  widgets/
    news_card.dart, market_card.dart, app_images.dart, form_fields.dart,
    location_widgets.dart, market_map.dart, price_status.dart
  services/
    auth_service.dart, news_repository.dart, location_service.dart,
    navigation_service.dart, price_service.dart
  data/
    market_data.dart, news_data.dart
  theme/colors.dart
  utils/dialogs.dart             -> showMessage(), showInfo()

Perilaku aplikasi tidak berubah; hanya kode yang dipindahkan.

---
# Berita video (v12)

- 5 video berita pasar dari YouTube (Kompas TV dan KOMPAS.com) di bagian paling atas beranda.
  Ada filter "Video" di beranda. Ketuk berita untuk memutar video di dalam aplikasi.
- Jika sebuah video tidak bisa diputar di dalam aplikasi (pemilik kanal membatasi embed),
  tombol "Buka di YouTube" di bawah pemutar tetap bisa dipakai.
- Admin dapat menambah berita video: Panel Admin > Berita > isi "Link video YouTube".
  Gambar sampul diambil otomatis dari YouTube bila kolom gambar dikosongkan.

## Tambahan package
  flutter pub add youtube_player_iframe
Lalu stop dan jalankan ulang aplikasi (bukan hot reload).

## Mengganti / menambah video (berita bawaan)
Edit lib/data/news_data.dart: salin satu blok NewsItem video, ganti id (unik), title, summary,
videoId (11 karakter dari tautan YouTube), videoSource, dan image
('https://img.youtube.com/vi/<videoId>/hqdefault.jpg').

---
# Tugas kelompok: Kelola Data Produk (v13)

Sesuai Tugas.docx:
- App Bar   : "[NamaKelompok] [Kelas] – [NamaAplikasi]"  -> lib/utils/app_info.dart (GANTI kClassName!)
- TabBar    : Data | List Data
- Tab Data  : form (Nama Produk, Kategori [pilihan], Pasar, Harga, Satuan, Stok, Keterangan, Foto)
- Ikon CRUD : First, Prev, Next, Last, Refresh, Tambah, Edit, Hapus, Cari
- List Data : tabel (DataTable), ketuk baris untuk memilih data
- Bottom bar: Home, Profile
- Desain    : desain/desain_antarmuka_kelompok_pasar.png

Cara membuka: Beranda > pintasan "Kelola Data", atau Profil > "Tugas Kelompok" > Kelola Data Produk.

## Langkah pasang
1. flutter pub add image_picker
2. iOS saja: tambah di ios/Runner/Info.plist
     <key>NSPhotoLibraryUsageDescription</key>
     <string>Foto dipakai untuk gambar produk.</string>
3. Firebase Console > Firestore > Rules: tempel isi firebase/firestore.rules (sudah memuat aturan koleksi "produk") > Publish.
4. Edit lib/utils/app_info.dart: ganti kClassName dengan kelas Anda.
5. Stop lalu jalankan ulang aplikasi.

Data tersimpan di Firestore (koleksi "produk"), foto disimpan sebagai teks base64 hasil kompres (tanpa Firebase Storage).
Semua pengguna login dapat melihat; hanya pemilik data atau admin yang dapat mengubah/menghapus.
