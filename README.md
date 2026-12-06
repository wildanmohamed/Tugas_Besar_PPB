# PasarJabar

Fitur :
- Deteksi lokasi pengguna (GPS) + izin lokasi + pembaruan otomatis saat bergerak.
- Beranda: kartu "Lokasi Anda terdeteksi" + pasar terdekat; jarak di kartu Pasar Populer.
- Daftar Pasar: jarak + perkiraan waktu tempuh di tiap pasar, tombol urut "Terdekat".
- Detail Pasar: jarak, peta (OpenStreetMap) dengan posisi Anda & pasar, tombol Rute
  (Google Maps: mobil / motor / jalan kaki) dan Buka Peta.

# Harga live

- Sumber: Panel Harga Pangan, Badan Pangan Nasional (Bapanas), rata-rata Jawa Barat.
- Diambil saat aplikasi dibuka / halaman pasar dibuka, lalu disegarkan tiap 15 menit.
- Hanya komoditas yang ada di sumber yang menjadi LIVE: cabai merah keriting, cabai rawit merah,
  bawang merah, bawang putih, beras premium & medium, minyak goreng (Minyakita), gula, tepung terigu,
  telur ayam, daging ayam, daging sapi, ikan tongkol. Produk lain tetap data contoh.
- Persen naik/turun hanya ditampilkan untuk produk LIVE (dibanding hari sebelumnya, dari sumber).
- Jika gagal dimuat, aplikasi memakai data contoh dan menampilkan alasannya.

# Jika harga LIVE gagal
1. Lihat pesan di baris status (di atas daftar produk).
2. Lihat konsol: baris "PriceService HTTP ..." menampilkan awal respons server.
3. Endpoint, kode provinsi, dan tingkat harga ada di lib/services/price_service.dart (kelas PriceConfig).
4. Di browser (Chrome) biasanya diblokir CORS. Uji di emulator/HP Android.

# Akun pengguna & admin dengan Firebase

Fitur: daftar, masuk, lupa kata sandi, profil tersimpan di Firestore, dan Panel Admin
(kelola berita + kelola peran pengguna)

Keamanan: peran dijaga oleh Firestore Rules (bukan oleh tampilan aplikasi). Pendaftaran dari aplikasi
selalu berperan "user". Admin baru hanya bisa dibuat oleh admin lewat Panel Admin > Pengguna.

# Struktur kode

lib/
  main.dart                      -> hanya main() + PasarJabarApp (tema, gerbang login, state tab)
  firebase_options.dart          -> dibuat oleh `flutterfire configure` (jangan dihapus)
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
