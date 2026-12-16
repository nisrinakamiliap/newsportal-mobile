class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.time,
    required this.publishedAt,
    this.author,
    this.imageUrl,
    this.source = 'NewsPortal',
    this.isBreaking = false,
    this.views = 0,
  });

  final int id;
  final String title;
  final String summary;
  final String content;
  final String category;

  /// Waktu relatif untuk daftar, contoh: "1 jam lalu".
  final String time;
  /// Tanggal publikasi untuk halaman detail.
  final String publishedAt;
  final String? author;
  /// Jika null atau gagal dimuat, UI menampilkan placeholder gambar.
  final String? imageUrl;
  /// Nama media/sumber berita.
  final String source;
  /// Penanda berita utama (Breaking News).
  final bool isBreaking;
  /// Jumlah pembaca atau tayangan berita.
  final int views;
}

const String allCategoryLabel = 'Semua';

const List<String> dummyCategories = [
  'Politik',
  'Ekonomi',
  'Teknologi',
  'Olahraga',
  'Hiburan',
  'Kesehatan',
];

const NewsItem dummyHeadline = NewsItem(
  id: 1,
  title: 'Pemerintah Umumkan Program Digitalisasi Layanan Publik Nasional',
  summary:
      'Program baru ditargetkan menjangkau seluruh provinsi dalam dua tahun ke depan.',
  content:
      'Pemerintah resmi mengumumkan program digitalisasi layanan publik yang '
      'akan diterapkan secara bertahap di seluruh provinsi.\n\n'
      'Melalui program ini, masyarakat dapat mengurus perizinan, administrasi '
      'kependudukan, dan layanan dasar lainnya secara daring tanpa perlu '
      'datang ke kantor pelayanan.\n\n'
      'Pelaksanaan tahap pertama dimulai tahun ini dan ditargetkan selesai '
      'dalam dua tahun ke depan, dengan prioritas pada daerah yang '
      'infrastrukturnya sudah siap.',
  category: 'Politik',
  time: '1 jam lalu',
  publishedAt: '9 Desember 2026, 18:30 WIB',
  author: 'Redaksi NewsPortal',
  source: 'NewsPortal Nasional',
  isBreaking: true,
  // Lanskap gedung pusat kota / layanan publik Jakarta
  imageUrl:
      'https://images.unsplash.com/photo-1555899434-94d1368aa7af?auto=format&fit=crop&w=1000&q=80',
);

const List<NewsItem> dummyLatestNews = [
  NewsItem(
    id: 2,
    title: 'Rupiah Menguat Tipis di Tengah Sentimen Positif Pasar',
    summary: 'Investor menanti rilis data inflasi akhir pekan ini.',
    content:
        'Nilai tukar rupiah ditutup menguat tipis terhadap dolar AS pada '
        'perdagangan hari ini, didorong sentimen positif pasar global.\n\n'
        'Pelaku pasar kini menantikan rilis data inflasi yang dijadwalkan '
        'akhir pekan ini sebagai acuan arah kebijakan moneter berikutnya.',
    category: 'Ekonomi',
    time: '2 jam lalu',
    publishedAt: '9 Desember 2026, 17:15 WIB',
    author: 'Dewi Lestari',
    source: 'Jurnal Pasar',
    // Layar pergerakan indeks bursa & valuta
    imageUrl:
        'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 3,
    title: 'Startup Lokal Luncurkan Asisten AI Berbahasa Indonesia',
    summary: 'Layanan ini diklaim mampu memahami berbagai dialek daerah.',
    content:
        'Sebuah startup teknologi lokal meluncurkan asisten AI yang '
        'dirancang khusus untuk pengguna berbahasa Indonesia.\n\n'
        'Pengembang mengklaim layanan ini mampu memahami berbagai dialek '
        'daerah dan akan tersedia gratis untuk pengguna perorangan pada '
        'tahap awal.',
    category: 'Teknologi',
    time: '3 jam lalu',
    publishedAt: '9 Desember 2026, 16:00 WIB',
    author: 'Raka Pratama',
    source: 'Tekno Nusantara',
    // Tim pengembang perangkat lunak & AI modern
    imageUrl:
        'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 4,
    title: 'Tim Nasional Menang Dramatis di Laga Kualifikasi',
    summary: 'Gol penentu tercipta di menit-menit akhir pertandingan.',
    content:
        'Tim nasional meraih kemenangan dramatis pada laga kualifikasi '
        'semalam setelah mencetak gol penentu di menit-menit akhir.\n\n'
        'Hasil ini membuat tim nasional naik ke posisi kedua klasemen '
        'sementara dan menjaga peluang lolos ke putaran berikutnya.',
    category: 'Olahraga',
    time: '5 jam lalu',
    publishedAt: '9 Desember 2026, 14:20 WIB',
    author: 'Bima Santoso',
    source: 'Arena Olahraga',
    // Stadion pertandingan sepak bola malam hari
    imageUrl:
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 5,
    title: 'Festival Film Tahunan Umumkan Daftar Nominasi',
    summary: 'Sejumlah film independen mendominasi kategori utama.',
    content:
        'Panitia festival film tahunan mengumumkan daftar nominasi yang '
        'didominasi oleh film-film independen.\n\n'
        'Malam penghargaan akan digelar bulan depan dan disiarkan langsung '
        'di sejumlah stasiun televisi nasional.',
    category: 'Hiburan',
    time: '6 jam lalu',
    publishedAt: '9 Desember 2026, 13:00 WIB',
    source: 'Layar Budaya',
    // Proyeksi bioskop & panggung pemutaran film
    imageUrl:
        'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 6,
    title: 'Ahli: Tidur Cukup Kunci Menjaga Daya Tahan Tubuh',
    summary: 'Studi terbaru menyoroti pentingnya pola tidur teratur.',
    content:
        'Sejumlah ahli kesehatan menegaskan bahwa tidur cukup berperan '
        'penting dalam menjaga daya tahan tubuh.\n\n'
        'Studi terbaru menyarankan orang dewasa tidur tujuh hingga sembilan '
        'jam setiap malam dengan jadwal yang teratur.',
    category: 'Kesehatan',
    time: '8 jam lalu',
    publishedAt: '9 Desember 2026, 11:10 WIB',
    author: 'dr. Anisa Rahma',
    source: 'Medika Harian',
    // Istirahat & pola tidur sehat
    imageUrl:
        'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 7,
    title: 'DPR Bahas Rancangan Anggaran Pendidikan Tahun Depan',
    summary: 'Alokasi untuk beasiswa dan perbaikan sekolah jadi sorotan.',
    content:
        'Komisi terkait di DPR mulai membahas rancangan anggaran pendidikan '
        'untuk tahun depan.\n\n'
        'Alokasi beasiswa dan perbaikan sarana sekolah menjadi sorotan '
        'utama dalam pembahasan awal.',
    category: 'Politik',
    time: '9 jam lalu',
    publishedAt: '9 Desember 2026, 10:00 WIB',
    author: 'Redaksi NewsPortal',
    source: 'NewsPortal Nasional',
    // Ruang kelas & fasilitas sekolah/pendidikan
    imageUrl:
        'https://images.unsplash.com/photo-1509062522246-3755977927d7?auto=format&fit=crop&w=700&q=80',
  ),
  NewsItem(
    id: 8,
    title: 'Ekspor Produk Kreatif Naik Dua Digit Sepanjang Tahun',
    summary: 'Kerajinan dan kuliner olahan jadi penyumbang terbesar.',
    content:
        'Nilai ekspor produk ekonomi kreatif tumbuh dua digit sepanjang '
        'tahun ini.\n\n'
        'Kerajinan tangan dan kuliner olahan menjadi penyumbang terbesar, '
        'dengan pasar utama di Asia Tenggara dan Eropa.',
    category: 'Ekonomi',
    time: '10 jam lalu',
    publishedAt: '9 Desember 2026, 09:00 WIB',
    author: 'Dewi Lestari',
    source: 'Jurnal Pasar',
    // Produksi kriya & kerajinan tangan kreatif
    imageUrl:
        'https://images.unsplash.com/photo-1452860606245-08befc0ff44b?auto=format&fit=crop&w=700&q=80',
  ),
];

/// Seluruh berita (headline + terbaru).
const List<NewsItem> dummyAllNews = [dummyHeadline, ...dummyLatestNews];
