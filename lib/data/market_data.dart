// Model + data dummy PasarJabar.
//
// CATATAN: semua harga di file ini adalah DATA CONTOH (dummy) yang dibuat
// mendekati harga pasar sebenarnya. Nama pasar & alamat perlu diverifikasi
// sebelum dipakai untuk produksi. Nanti file ini bisa diganti dengan data
// dari API / Firebase tanpa mengubah UI.

/// 27 daerah di Jawa Barat (9 kota + 18 kabupaten).
const jabarRegions = <String>[
  'Kota Bandung',
  'Kota Banjar',
  'Kota Bekasi',
  'Kota Bogor',
  'Kota Cimahi',
  'Kota Cirebon',
  'Kota Depok',
  'Kota Sukabumi',
  'Kota Tasikmalaya',
  'Kabupaten Bandung',
  'Kabupaten Bandung Barat',
  'Kabupaten Bekasi',
  'Kabupaten Bogor',
  'Kabupaten Ciamis',
  'Kabupaten Cianjur',
  'Kabupaten Cirebon',
  'Kabupaten Garut',
  'Kabupaten Indramayu',
  'Kabupaten Karawang',
  'Kabupaten Kuningan',
  'Kabupaten Majalengka',
  'Kabupaten Pangandaran',
  'Kabupaten Purwakarta',
  'Kabupaten Subang',
  'Kabupaten Sukabumi',
  'Kabupaten Sumedang',
  'Kabupaten Tasikmalaya',
];

enum ProductCategory {
  sayur('Sayur', '🥬', 'vegetables'),
  buah('Buah', '🍎', 'fruit'),
  sembako('Sembako', '🍚', 'groceries'),
  ikanDaging('Ikan & Daging', '🐟', 'meat'),
  pakaian('Pakaian', '👕', 'clothes'),
  rumahTangga('Rumah Tangga', '🧴', 'household'),
  olehOleh('Oleh-oleh', '🎁', 'snack');

  final String label;
  final String emoji;

  /// Kata kunci pencarian gambar (bahasa Inggris) bila produk tidak punya.
  final String keyword;

  const ProductCategory(this.label, this.emoji, this.keyword);
}

class Product {
  final String name;
  final ProductCategory category;

  /// Harga dalam rupiah.
  final int price;

  /// Satuan: kg, ikat, buah, liter, pcs, dll.
  final String unit;

  /// Perubahan harga dibanding kemarin dalam persen (+ naik, - turun).
  final double change;

  /// Kata kunci gambar produk (bahasa Inggris, tanpa spasi).
  final String keyword;

  /// true bila harga & perubahannya berasal dari data live (bukan contoh).
  final bool live;

  /// true bila harga live berasal dari laporan terakhir (hari ini belum ada).
  final bool stale;

  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    this.change = 0,
    this.keyword = '',
    this.live = false,
    this.stale = false,
  });

  /// Lokasi gambar produk di folder assets/products/.
  /// Nama file = nama produk huruf kecil dengan spasi/simbol jadi "_",
  /// mis. "Cabai Rawit Merah" -> assets/products/cabai_rawit_merah.png
  String get imageAsset {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'assets/products/$slug.png';
  }
}

class Market {
  final String name;
  final String city;
  final String address;
  final String hours;
  final String description;

  /// Koordinat PERKIRAAN (pusat kota/kecamatan). Ganti dengan koordinat
  /// tepat pasar bila sudah ada (mis. dari Google Maps: klik kanan > salin).
  final double lat;
  final double lng;

  /// Pengali harga dasar untuk daerah ini (1.0 = harga acuan Kota Bandung).
  final double priceFactor;

  /// Tampil di bagian "Pasar Populer" pada beranda.
  final bool popular;

  /// Produk khas daerah, ditambahkan di atas katalog dasar.
  final List<Product> extraProducts;

  const Market({
    required this.name,
    required this.city,
    required this.address,
    required this.hours,
    required this.description,
    required this.lat,
    required this.lng,
    this.priceFactor = 1.0,
    this.popular = false,
    this.extraProducts = const [],
  });

  /// Gambar pasar: assets/markets/<nama_pasar>.png
  /// mis. "Pasar Cihapit" -> assets/markets/pasar_cihapit.png
  String get imageAsset {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'assets/markets/$slug.png';
  }

  /// Daftar produk + harga untuk pasar ini.
  ///
  /// Harga = harga dasar x priceFactor daerah x variasi kecil per produk
  /// (-4% s/d +4%). Hasilnya selalu sama untuk pasar yang sama, jadi tidak
  /// berubah-ubah setiap layar dibuka.
  List<Product> get products {
    final list = <Product>[];
    for (final base in _baseProducts) {
      final seed = _seed('$name|${base.name}');
      final variation = ((seed % 9) - 4) / 100;
      final change = (((seed ~/ 9) % 11) - 5) / 2;
      list.add(
        Product(
          name: base.name,
          category: base.category,
          unit: base.unit,
          keyword: base.keyword,
          price: _roundPrice(base.price * priceFactor * (1 + variation)),
          change: change,
        ),
      );
    }
    list.addAll(extraProducts);
    return list;
  }
}

int _seed(String text) {
  var h = 7;
  for (final c in text.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

int _roundPrice(double value) {
  final step = value < 10000 ? 100 : 500;
  return (value / step).round() * step;
}

// ---------------------------------------------------------------------------
// Katalog dasar (harga acuan, kira-kira level Kota Bandung)
// ---------------------------------------------------------------------------
const _baseProducts = <Product>[
  // Sayur
  Product(name: 'Bawang Merah', keyword: 'shallot', category: ProductCategory.sayur, price: 38000, unit: 'kg'),
  Product(name: 'Bawang Putih', keyword: 'garlic', category: ProductCategory.sayur, price: 36000, unit: 'kg'),
  Product(name: 'Cabai Merah Keriting', keyword: 'chili', category: ProductCategory.sayur, price: 45000, unit: 'kg'),
  Product(name: 'Cabai Rawit Merah', keyword: 'chili', category: ProductCategory.sayur, price: 55000, unit: 'kg'),
  Product(name: 'Tomat', keyword: 'tomato', category: ProductCategory.sayur, price: 9000, unit: 'kg'),
  Product(name: 'Kentang', keyword: 'potato', category: ProductCategory.sayur, price: 16000, unit: 'kg'),
  Product(name: 'Wortel', keyword: 'carrot', category: ProductCategory.sayur, price: 12000, unit: 'kg'),
  Product(name: 'Kol', keyword: 'cabbage', category: ProductCategory.sayur, price: 8000, unit: 'kg'),
  Product(name: 'Buncis', keyword: 'greenbeans', category: ProductCategory.sayur, price: 14000, unit: 'kg'),
  Product(name: 'Terong Ungu', keyword: 'eggplant', category: ProductCategory.sayur, price: 11000, unit: 'kg'),
  Product(name: 'Kangkung', keyword: 'spinach', category: ProductCategory.sayur, price: 3000, unit: 'ikat'),
  Product(name: 'Bayam', keyword: 'spinach', category: ProductCategory.sayur, price: 3000, unit: 'ikat'),
  // Buah
  Product(name: 'Pisang Ambon', keyword: 'banana', category: ProductCategory.buah, price: 22000, unit: 'kg'),
  Product(name: 'Jeruk Medan', keyword: 'orange', category: ProductCategory.buah, price: 28000, unit: 'kg'),
  Product(name: 'Apel Fuji', keyword: 'apple', category: ProductCategory.buah, price: 40000, unit: 'kg'),
  Product(name: 'Mangga Harum Manis', keyword: 'mango', category: ProductCategory.buah, price: 30000, unit: 'kg'),
  Product(name: 'Semangka', keyword: 'watermelon', category: ProductCategory.buah, price: 8000, unit: 'kg'),
  Product(name: 'Pepaya California', keyword: 'papaya', category: ProductCategory.buah, price: 9000, unit: 'kg'),
  Product(name: 'Salak Pondoh', keyword: 'snakefruit', category: ProductCategory.buah, price: 16000, unit: 'kg'),
  Product(name: 'Alpukat Mentega', keyword: 'avocado', category: ProductCategory.buah, price: 32000, unit: 'kg'),
  Product(name: 'Nanas', keyword: 'pineapple', category: ProductCategory.buah, price: 10000, unit: 'buah'),
  // Sembako
  Product(name: 'Beras Premium', keyword: 'rice', category: ProductCategory.sembako, price: 15500, unit: 'kg'),
  Product(name: 'Beras Medium', keyword: 'rice', category: ProductCategory.sembako, price: 13500, unit: 'kg'),
  Product(name: 'Minyak Goreng', keyword: 'cookingoil', category: ProductCategory.sembako, price: 15700, unit: 'liter'),
  Product(name: 'Gula Pasir', keyword: 'sugar', category: ProductCategory.sembako, price: 18000, unit: 'kg'),
  Product(name: 'Tepung Terigu', keyword: 'flour', category: ProductCategory.sembako, price: 12000, unit: 'kg'),
  Product(name: 'Telur Ayam Ras', keyword: 'eggs', category: ProductCategory.sembako, price: 30000, unit: 'kg'),
  // Ikan & daging
  Product(name: 'Daging Ayam Ras', keyword: 'chicken', category: ProductCategory.ikanDaging, price: 38000, unit: 'kg'),
  Product(name: 'Daging Sapi', keyword: 'beef', category: ProductCategory.ikanDaging, price: 135000, unit: 'kg'),
  Product(name: 'Ikan Lele', keyword: 'catfish', category: ProductCategory.ikanDaging, price: 28000, unit: 'kg'),
  Product(name: 'Ikan Nila', keyword: 'tilapia', category: ProductCategory.ikanDaging, price: 32000, unit: 'kg'),
  Product(name: 'Ikan Tongkol', keyword: 'tuna', category: ProductCategory.ikanDaging, price: 38000, unit: 'kg'),
  // Pakaian
  Product(name: 'Kaos Katun', keyword: 'tshirt', category: ProductCategory.pakaian, price: 45000, unit: 'pcs'),
  Product(name: 'Kemeja Batik', keyword: 'batik', category: ProductCategory.pakaian, price: 120000, unit: 'pcs'),
  Product(name: 'Kerudung Segi Empat', keyword: 'hijab', category: ProductCategory.pakaian, price: 35000, unit: 'pcs'),
  Product(name: 'Celana Jeans', keyword: 'jeans', category: ProductCategory.pakaian, price: 150000, unit: 'pcs'),
  Product(name: 'Sarung', keyword: 'sarong', category: ProductCategory.pakaian, price: 90000, unit: 'pcs'),
  Product(name: 'Daster', keyword: 'dress', category: ProductCategory.pakaian, price: 55000, unit: 'pcs'),
  Product(name: 'Sandal Jepit', keyword: 'sandals', category: ProductCategory.pakaian, price: 25000, unit: 'pasang'),
  // Rumah tangga
  Product(name: 'Gas LPG 3 kg', keyword: 'gascylinder', category: ProductCategory.rumahTangga, price: 21000, unit: 'tabung'),
  Product(name: 'Deterjen Bubuk 1 kg', keyword: 'detergent', category: ProductCategory.rumahTangga, price: 22000, unit: 'bungkus'),
  Product(name: 'Sabun Mandi Batang', keyword: 'soap', category: ProductCategory.rumahTangga, price: 4500, unit: 'pcs'),
  Product(name: 'Panci Aluminium', keyword: 'cookingpot', category: ProductCategory.rumahTangga, price: 65000, unit: 'pcs'),
];

// ---------------------------------------------------------------------------
// Daftar pasar: minimal 1 pasar untuk setiap daerah (27 daerah)
// ---------------------------------------------------------------------------
const markets = <Market>[
  // ===== KOTA =====
  Market(
    name: 'Pasar Cihapit',
    lat: -6.903,
    lng: 107.6172,
    city: 'Kota Bandung',
    address: 'Jl. Cihapit, Bandung Wetan, Kota Bandung',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar yang dikenal dengan pilihan bahan pangan segar, jajanan, dan kuliner lokal.',
    popular: true,
    extraProducts: [
      Product(name: 'Peuyeum Bandung', keyword: 'snack', category: ProductCategory.olehOleh, price: 15000, unit: 'ikat', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Baru Trade Center',
    lat: -6.9208,
    lng: 107.604,
    city: 'Kota Bandung',
    address: 'Jl. Otto Iskandardinata, Kota Bandung',
    hours: '08.00–17.00 WIB',
    description:
        'Pusat perdagangan tekstil, pakaian, perlengkapan, dan kebutuhan lainnya.',
    popular: true,
  ),
  Market(
    name: 'Pasar Kosambi',
    lat: -6.916,
    lng: 107.6215,
    city: 'Kota Bandung',
    address: 'Jl. Ahmad Yani, Kota Bandung',
    hours: '05.00–18.00 WIB',
    description:
        'Pasar rakyat dengan pedagang bahan pangan dan kebutuhan rumah tangga.',
  ),
  Market(
    name: 'Pasar Banjar',
    lat: -7.3706,
    lng: 108.5397,
    city: 'Kota Banjar',
    address: 'Pusat Kota Banjar',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar utama di Kota Banjar untuk kebutuhan pangan dan perlengkapan harian.',
    priceFactor: 0.95,
  ),
  Market(
    name: 'Pasar Baru Bekasi',
    lat: -6.235,
    lng: 106.999,
    popular: true,
    city: 'Kota Bekasi',
    address: 'Pusat Kota Bekasi',
    hours: '05.00–18.00 WIB',
    description:
        'Pasar besar di tengah kota dengan beragam pangan, pakaian, dan kebutuhan rumah tangga.',
    priceFactor: 1.04,
  ),
  Market(
    name: 'Pasar Anyar',
    lat: -6.5917,
    lng: 106.7955,
    city: 'Kota Bogor',
    address: 'Jl. MA Salmun, Kota Bogor',
    hours: '05.00–17.00 WIB',
    description:
        'Salah satu pusat aktivitas perdagangan masyarakat di Kota Bogor.',
    priceFactor: 1.02,
    popular: true,
    extraProducts: [
      Product(name: 'Talas Bogor', keyword: 'taro', category: ProductCategory.sayur, price: 14000, unit: 'kg', change: 0),
      Product(name: 'Asinan Bogor', keyword: 'pickles', category: ProductCategory.olehOleh, price: 25000, unit: 'box', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Atas Baru Cimahi',
    lat: -6.8722,
    lng: 107.5425,
    city: 'Kota Cimahi',
    address: 'Kecamatan Cimahi Tengah, Kota Cimahi',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar tradisional utama di Cimahi dengan pedagang sayur, buah, dan sembako.',
    priceFactor: 1.0,
  ),
  Market(
    name: 'Pasar Kanoman',
    lat: -6.7166,
    lng: 108.57,
    city: 'Kota Cirebon',
    address: 'Lemahwungkuk, Kota Cirebon',
    hours: '06.00–17.00 WIB',
    description:
        'Pasar di kawasan bersejarah yang menawarkan kebutuhan harian dan produk lokal.',
    priceFactor: 0.98,
    popular: true,
    extraProducts: [
      Product(name: 'Terasi Udang (250 gr)', keyword: 'shrimp', category: ProductCategory.olehOleh, price: 25000, unit: 'bungkus', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Kemirimuka',
    lat: -6.378,
    lng: 106.836,
    city: 'Kota Depok',
    address: 'Kecamatan Beji, Kota Depok',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar rakyat di Depok yang ramai dengan sayur, buah, dan bahan masakan.',
    priceFactor: 1.03,
    extraProducts: [
      Product(name: 'Belimbing Dewa', keyword: 'starfruit', category: ProductCategory.buah, price: 30000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Pelita Sukabumi',
    lat: -6.9218,
    lng: 106.9266,
    city: 'Kota Sukabumi',
    address: 'Pusat Kota Sukabumi',
    hours: '05.00–16.00 WIB',
    description:
        'Pusat belanja kebutuhan pokok dan produk khas Sukabumi.',
    priceFactor: 0.97,
    extraProducts: [
      Product(name: 'Mochi Sukabumi', keyword: 'mochi', category: ProductCategory.olehOleh, price: 25000, unit: 'kotak', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Cikurubuk',
    lat: -7.342,
    lng: 108.225,
    popular: true,
    city: 'Kota Tasikmalaya',
    address: 'Kota Tasikmalaya',
    hours: '04.00–16.00 WIB',
    description:
        'Pasar induk di Tasikmalaya, ramai sejak dini hari untuk sayur, buah, dan sembako.',
    priceFactor: 0.96,
    extraProducts: [
      Product(name: 'Kelom Geulis', keyword: 'clogs', category: ProductCategory.pakaian, price: 85000, unit: 'pasang', change: 0),
    ],
  ),

  // ===== KABUPATEN =====
  Market(
    name: 'Pasar Banjaran',
    lat: -7.0443,
    lng: 107.5877,
    city: 'Kabupaten Bandung',
    address: 'Kecamatan Banjaran, Kabupaten Bandung',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional di Bandung selatan dengan banyak pedagang sayur dan kebutuhan harian.',
    priceFactor: 0.97,
  ),
  Market(
    name: 'Pasar Lembang',
    lat: -6.812,
    lng: 107.618,
    popular: true,
    city: 'Kabupaten Bandung Barat',
    address: 'Kecamatan Lembang, Kabupaten Bandung Barat',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar di dataran tinggi yang dikenal dengan sayuran segar dan buah lokal.',
    priceFactor: 0.96,
    extraProducts: [
      Product(name: 'Stroberi Lembang', keyword: 'strawberry', category: ProductCategory.buah, price: 45000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Cikarang',
    lat: -6.2616,
    lng: 107.1529,
    city: 'Kabupaten Bekasi',
    address: 'Cikarang, Kabupaten Bekasi',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar yang melayani warga dan pekerja kawasan industri Cikarang.',
    priceFactor: 1.03,
  ),
  Market(
    name: 'Pasar Cibinong',
    lat: -6.4817,
    lng: 106.8542,
    city: 'Kabupaten Bogor',
    address: 'Kecamatan Cibinong, Kabupaten Bogor',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar tradisional di pusat pemerintahan Kabupaten Bogor.',
    priceFactor: 1.0,
  ),
  Market(
    name: 'Pasar Manis',
    lat: -7.3257,
    lng: 108.3535,
    city: 'Kabupaten Ciamis',
    address: 'Kecamatan Ciamis, Kabupaten Ciamis',
    hours: '05.00–16.00 WIB',
    description:
        'Pusat perdagangan kebutuhan pokok dan produk masyarakat sekitar.',
    priceFactor: 0.95,
    extraProducts: [
      Product(name: 'Gula Kelapa', keyword: 'palmsugar', category: ProductCategory.sembako, price: 25000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Muka Cianjur',
    lat: -6.8203,
    lng: 107.1425,
    city: 'Kabupaten Cianjur',
    address: 'Kecamatan Cianjur, Kabupaten Cianjur',
    hours: '04.00–16.00 WIB',
    description:
        'Pasar utama Cianjur dengan beras, sayur, dan hasil bumi dari sekitar.',
    priceFactor: 0.95,
    extraProducts: [
      Product(name: 'Beras Pandan Wangi', keyword: 'rice', category: ProductCategory.sembako, price: 17000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Sumber',
    lat: -6.76,
    lng: 108.483,
    city: 'Kabupaten Cirebon',
    address: 'Kecamatan Sumber, Kabupaten Cirebon',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar di pusat Kabupaten Cirebon dengan ikan, sayur, dan kebutuhan harian.',
    priceFactor: 0.97,
  ),
  Market(
    name: 'Pasar Ciawitali',
    lat: -7.22,
    lng: 107.908,
    popular: true,
    city: 'Kabupaten Garut',
    address: 'Garut Kota, Kabupaten Garut',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar besar di Garut yang menjual sayur, pakaian, dan oleh-oleh khas.',
    priceFactor: 0.95,
    extraProducts: [
      Product(name: 'Dodol Garut', keyword: 'sweets', category: ProductCategory.olehOleh, price: 35000, unit: 'bungkus', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Jatibarang',
    lat: -6.4698,
    lng: 108.3138,
    city: 'Kabupaten Indramayu',
    address: 'Kecamatan Jatibarang, Kabupaten Indramayu',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional di Indramayu dengan ikan, buah musiman, dan sembako.',
    priceFactor: 0.97,
    extraProducts: [
      Product(name: 'Mangga Gedong Gincu', keyword: 'mango', category: ProductCategory.buah, price: 35000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Johar Karawang',
    lat: -6.3015,
    lng: 107.3072,
    city: 'Kabupaten Karawang',
    address: 'Karawang, Kabupaten Karawang',
    hours: '05.00–17.00 WIB',
    description:
        'Pasar utama Karawang untuk beras, sayur, dan kebutuhan rumah tangga.',
    priceFactor: 1.0,
  ),
  Market(
    name: 'Pasar Baru Kuningan',
    lat: -6.9759,
    lng: 108.4838,
    city: 'Kabupaten Kuningan',
    address: 'Kecamatan Kuningan, Kabupaten Kuningan',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional di kaki Gunung Ciremai dengan hasil bumi segar.',
    priceFactor: 0.96,
  ),
  Market(
    name: 'Pasar Majalengka',
    lat: -6.8364,
    lng: 108.2274,
    city: 'Kabupaten Majalengka',
    address: 'Kecamatan Majalengka, Kabupaten Majalengka',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar rakyat di pusat Majalengka dengan sayur, buah, dan sembako.',
    priceFactor: 0.96,
  ),
  Market(
    name: 'Pasar Pangandaran',
    lat: -7.6857,
    lng: 108.65,
    popular: true,
    city: 'Kabupaten Pangandaran',
    address: 'Kecamatan Pangandaran, Kabupaten Pangandaran',
    hours: '04.00–16.00 WIB',
    description:
        'Pasar dekat pantai dengan ikan laut segar dan olahan hasil laut.',
    priceFactor: 1.0,
    extraProducts: [
      Product(name: 'Ikan Jambal Roti', keyword: 'fish', category: ProductCategory.ikanDaging, price: 110000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Rebo Purwakarta',
    lat: -6.5569,
    lng: 107.4431,
    popular: true,
    city: 'Kabupaten Purwakarta',
    address: 'Kecamatan Purwakarta, Kabupaten Purwakarta',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional yang ramai dengan pedagang sayur, buah, dan jajanan.',
    priceFactor: 0.99,
  ),
  Market(
    name: 'Pasar Subang',
    lat: -6.5696,
    lng: 107.7608,
    city: 'Kabupaten Subang',
    address: 'Kecamatan Subang, Kabupaten Subang',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar utama Subang, dikenal dengan nanas dan hasil pertanian sekitar.',
    priceFactor: 0.97,
    extraProducts: [
      Product(name: 'Nanas Madu Subang', keyword: 'pineapple', category: ProductCategory.buah, price: 12000, unit: 'buah', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Cibadak',
    lat: -6.8924,
    lng: 106.7877,
    city: 'Kabupaten Sukabumi',
    address: 'Kecamatan Cibadak, Kabupaten Sukabumi',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional di Sukabumi dengan sayur, buah, dan kebutuhan harian.',
    priceFactor: 0.96,
  ),
  Market(
    name: 'Pasar Sumedang',
    lat: -6.8596,
    lng: 107.9237,
    city: 'Kabupaten Sumedang',
    address: 'Kota Sumedang, Kabupaten Sumedang',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar di kota tahu dengan beragam kebutuhan pangan dan oleh-oleh.',
    priceFactor: 0.97,
    extraProducts: [
      Product(name: 'Tahu Sumedang (isi 10)', keyword: 'tofu', category: ProductCategory.olehOleh, price: 17000, unit: 'pak', change: 0),
      Product(name: 'Ubi Cilembu', keyword: 'sweetpotato', category: ProductCategory.sayur, price: 18000, unit: 'kg', change: 0),
    ],
  ),
  Market(
    name: 'Pasar Singaparna',
    lat: -7.35,
    lng: 108.11,
    city: 'Kabupaten Tasikmalaya',
    address: 'Kecamatan Singaparna, Kabupaten Tasikmalaya',
    hours: '05.00–16.00 WIB',
    description:
        'Pasar tradisional di pusat Kabupaten Tasikmalaya.',
    priceFactor: 0.95,
  ),
];

/// Pasar yang ditampilkan di bagian "Pasar Populer" pada beranda.
final popularMarkets = markets.where((m) => m.popular).toList();
