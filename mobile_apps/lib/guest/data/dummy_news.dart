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

  /// Jika null, UI menampilkan placeholder gambar.
  final String? imageUrl;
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
  ),
];

/// Seluruh berita (headline + terbaru).
const List<NewsItem> dummyAllNews = [dummyHeadline, ...dummyLatestNews];
