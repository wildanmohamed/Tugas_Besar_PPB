// Model + data dummy berita PasarJabar.
// Semua berita di sini adalah contoh untuk pengembangan, bukan kejadian nyata.
// Gambar berita baru memakai layanan foto berdasarkan kata kunci, jadi
// kecocokannya tidak dijamin. Ganti dengan foto sendiri bila perlu.

class NewsItem {
  final int id;
  final String title;
  final String category;
  final String summary;
  final String date;
  final String location;
  final String image;

  const NewsItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.date,
    required this.location,
    required this.image,
  });
}

const newsItems = <NewsItem>[
  NewsItem(
    id: 1,
    title: 'Revitalisasi Pasar Cihapit Tingkatkan Kenyamanan Pengunjung',
    category: 'Infrastruktur',
    summary:
        'Penataan area dagang dan fasilitas umum dilakukan untuk membuat aktivitas jual beli lebih nyaman, bersih, dan tertib.',
    date: 'Hari ini',
    location: 'Bandung',
    image:
        'https://images.unsplash.com/photo-1533900298318-6b8da08a523e?w=900',
  ),
  NewsItem(
    id: 2,
    title: 'Harga Cabai dan Beras di Pasar Tradisional Mulai Dipantau',
    category: 'Harga Pangan',
    summary:
        'Pemantauan harga kebutuhan pokok dilakukan untuk menjaga kestabilan pasokan dan membantu masyarakat.',
    date: '1 hari lalu',
    location: 'Jawa Barat',
    image:
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=900',
  ),
  NewsItem(
    id: 3,
    title: 'Pasar Baru Bandung Ramai Dikunjungi Menjelang Akhir Pekan',
    category: 'Aktivitas Pasar',
    summary:
        'Pedagang dan pengunjung memadati kawasan Pasar Baru. Sejumlah komoditas tekstil dan kebutuhan harian menjadi incaran.',
    date: '2 hari lalu',
    location: 'Bandung',
    image:
        'https://images.unsplash.com/photo-1516253593875-bd7ba052fbc5?w=900',
  ),
  NewsItem(
    id: 4,
    title: 'Pemkab Bogor Dorong Pasar Rakyat Lebih Bersih dan Tertata',
    category: 'Kebijakan',
    summary:
        'Program pembinaan pedagang dan pengelolaan kebersihan terus didorong agar pasar rakyat menjadi ruang ekonomi yang sehat.',
    date: '3 hari lalu',
    location: 'Bogor',
    image:
        'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=900',
  ),
  NewsItem(
    id: 5,
    title: 'Festival Produk Lokal Ramaikan Pasar Tradisional Cirebon',
    category: 'UMKM',
    summary:
        'Produk unggulan daerah diperkenalkan melalui kegiatan promosi yang melibatkan pedagang, pelaku UMKM, dan masyarakat.',
    date: '5 hari lalu',
    location: 'Cirebon',
    image:
        'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=900',
  ),
  NewsItem(
    id: 6,
    title: 'Harga Sayuran Dataran Tinggi di Pasar Ciawitali Cenderung Stabil',
    category: 'Harga Pangan',
    summary:
        'Pasokan sayur dari sentra pertanian di sekitar Garut terpantau lancar, sehingga harga di tingkat pedagang relatif terjaga.',
    date: '1 hari lalu',
    location: 'Garut',
    image: 'assets/news/news_06.png',
  ),
  NewsItem(
    id: 7,
    title: 'Pasar Lembang Ramai Wisatawan Pencari Stroberi dan Sayur Segar',
    category: 'Aktivitas Pasar',
    summary:
        'Akhir pekan membuat kunjungan ke pasar meningkat. Hasil kebun dataran tinggi menjadi incaran pembeli dari dalam dan luar kota.',
    date: '2 hari lalu',
    location: 'Bandung Barat',
    image: 'assets/news/news_07.png',
  ),
  NewsItem(
    id: 8,
    title: 'Pelaku UMKM Olahan Tahu Sumedang Perluas Penjualan lewat Pasar Tradisional',
    category: 'UMKM',
    summary:
        'Produsen tahu skala rumahan memanfaatkan los pasar untuk menjangkau pembeli baru dengan kemasan yang lebih rapi.',
    date: '3 hari lalu',
    location: 'Sumedang',
    image: 'assets/news/news_08.png',
  ),
  NewsItem(
    id: 9,
    title: 'Perbaikan Saluran Air dan Los Pedagang Dilakukan di Pasar Muka Cianjur',
    category: 'Infrastruktur',
    summary:
        'Penataan fasilitas dilakukan agar area jualan lebih bersih dan tidak tergenang saat hujan deras.',
    date: '3 hari lalu',
    location: 'Cianjur',
    image: 'assets/news/news_09.png',
  ),
  NewsItem(
    id: 10,
    title: 'Pemkot Bekasi Dorong Pembayaran Nontunai bagi Pedagang Pasar',
    category: 'Kebijakan',
    summary:
        'Pedagang diajak mulai menerima pembayaran digital untuk mempermudah transaksi dan mengurangi risiko uang tunai.',
    date: '4 hari lalu',
    location: 'Kota Bekasi',
    image: 'assets/news/news_10.png',
  ),
  NewsItem(
    id: 11,
    title: 'Pasokan Beras dari Sentra Padi Pantura Dinilai Aman Jelang Akhir Tahun',
    category: 'Harga Pangan',
    summary:
        'Stok beras di tingkat pedagang disebut mencukupi, dengan harga yang bergerak tipis dalam beberapa pekan terakhir.',
    date: '4 hari lalu',
    location: 'Indramayu',
    image: 'assets/news/news_11.png',
  ),
  NewsItem(
    id: 12,
    title: 'Hasil Tangkapan Nelayan Penuhi Lapak Ikan Pasar Pangandaran',
    category: 'Aktivitas Pasar',
    summary:
        'Ikan laut segar mulai ramai sejak dini hari. Pedagang menyebut pembeli datang dari warga sekitar hingga pemilik rumah makan.',
    date: '5 hari lalu',
    location: 'Pangandaran',
    image: 'assets/news/news_12.png',
  ),
  NewsItem(
    id: 13,
    title: 'Perajin Kelom Geulis Manfaatkan Pasar sebagai Etalase Produk',
    category: 'UMKM',
    summary:
        'Alas kaki kayu khas Tasikmalaya dipamerkan di kios pasar sehingga lebih mudah dikenal wisatawan dan pembeli lokal.',
    date: '6 hari lalu',
    location: 'Kota Tasikmalaya',
    image: 'assets/news/news_13.png',
  ),
  NewsItem(
    id: 14,
    title: 'Penataan Parkir dan Jalur Pejalan Kaki di Sekitar Pasar Kemirimuka',
    category: 'Infrastruktur',
    summary:
        'Penataan area luar pasar diharapkan mengurangi kemacetan dan membuat pengunjung lebih nyaman berbelanja.',
    date: '1 minggu lalu',
    location: 'Kota Depok',
    image: 'assets/news/news_14.png',
  ),
  NewsItem(
    id: 15,
    title: 'Harga Telur dan Daging Ayam di Pasar Kosambi Bergerak Tipis',
    category: 'Harga Pangan',
    summary:
        'Pedagang menyebut perubahan harga masih wajar dan permintaan relatif normal pada hari biasa.',
    date: '1 minggu lalu',
    location: 'Kota Bandung',
    image: 'assets/news/news_15.png',
  ),
  NewsItem(
    id: 16,
    title: 'Pemprov Jabar Dorong Pasar Rakyat Naik Kelas lewat Digitalisasi',
    category: 'Kebijakan',
    summary:
        'Program pendampingan mencakup pendataan pedagang, informasi harga harian, dan promosi pasar melalui platform digital.',
    date: '1 minggu lalu',
    location: 'Jawa Barat',
    image: 'assets/news/news_16.png',
  ),
  NewsItem(
    id: 17,
    title: 'Pedagang Pasar Kanoman Siapkan Stok Menjelang Musim Hujan',
    category: 'Aktivitas Pasar',
    summary:
        'Kebutuhan seperti jas hujan, sayur berkuah, dan bumbu dapur diperkirakan meningkat saat cuaca mulai basah.',
    date: '1 minggu lalu',
    location: 'Kota Cirebon',
    image: 'assets/news/news_17.png',
  ),
  NewsItem(
    id: 18,
    title: 'Jajanan Tradisional Ramaikan Pasar Rebo Purwakarta',
    category: 'UMKM',
    summary:
        'Penjual kudapan lokal menarik pembeli yang datang untuk berbelanja kebutuhan harian sekaligus berburu camilan.',
    date: '8 hari lalu',
    location: 'Purwakarta',
    image: 'assets/news/news_18.png',
  ),
  NewsItem(
    id: 19,
    title: 'Renovasi Pasar Subang Targetkan Area Basah dan Kering Lebih Tertata',
    category: 'Infrastruktur',
    summary:
        'Pemisahan zona dagang diharapkan membuat pasar lebih higienis dan memudahkan pembeli mencari kebutuhan.',
    date: '9 hari lalu',
    location: 'Subang',
    image: 'assets/news/news_19.png',
  ),
  NewsItem(
    id: 20,
    title: 'Pemantauan Harga Beras di Pasar Johar Karawang Diperketat',
    category: 'Harga Pangan',
    summary:
        'Petugas rutin mencatat harga kebutuhan pokok agar fluktuasi dapat diketahui lebih cepat oleh masyarakat.',
    date: '10 hari lalu',
    location: 'Karawang',
    image: 'assets/news/news_20.png',
  ),
  NewsItem(
    id: 21,
    title: 'Pasar Atas Baru Cimahi Dapat Pembinaan Kebersihan dan Pengelolaan Sampah',
    category: 'Kebijakan',
    summary:
        'Pedagang diajak memilah sampah dan menjaga kebersihan lapak sebagai bagian dari penataan pasar rakyat.',
    date: '10 hari lalu',
    location: 'Kota Cimahi',
    image: 'assets/news/news_21.png',
  ),
  NewsItem(
    id: 22,
    title: 'Pasar Pelita Sukabumi Ramai Pembeli Oleh-oleh Mochi',
    category: 'Aktivitas Pasar',
    summary:
        'Kios oleh-oleh mencatat peningkatan kunjungan pada akhir pekan, terutama dari wisatawan yang singgah.',
    date: '11 hari lalu',
    location: 'Kota Sukabumi',
    image: 'assets/news/news_22.png',
  ),
  NewsItem(
    id: 23,
    title: 'Pedagang Asinan dan Talas di Pasar Anyar Makin Dikenal lewat Media Sosial',
    category: 'UMKM',
    summary:
        'Ulasan pembeli di media sosial membantu produk khas Bogor menjangkau konsumen yang lebih luas.',
    date: '12 hari lalu',
    location: 'Kota Bogor',
    image: 'assets/news/news_23.png',
  ),
  NewsItem(
    id: 24,
    title: 'Harga Cabai di Kuningan Berfluktuasi Mengikuti Cuaca',
    category: 'Harga Pangan',
    summary:
        'Curah hujan memengaruhi panen sehingga harga cabai di pasar naik turun dari pekan ke pekan.',
    date: '2 minggu lalu',
    location: 'Kuningan',
    image: 'assets/news/news_24.png',
  ),
  NewsItem(
    id: 25,
    title: 'Pasar Majalengka Tetap Ramai Meski Cuaca Sering Hujan',
    category: 'Aktivitas Pasar',
    summary:
        'Pedagang menyediakan tenda tambahan agar pembeli tetap nyaman berbelanja saat hujan turun.',
    date: '2 minggu lalu',
    location: 'Majalengka',
    image: 'assets/news/news_25.png',
  ),
];
