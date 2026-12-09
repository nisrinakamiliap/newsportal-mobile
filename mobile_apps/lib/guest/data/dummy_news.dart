class NewsItem {
  const NewsItem({
    required this.title,
    required this.summary,
    required this.category,
    required this.time,
  });

  final String title;
  final String summary;
  final String category;
  final String time;
}

const List<String> dummyCategories = [
  'Politik',
  'Ekonomi',
  'Teknologi',
  'Olahraga',
  'Hiburan',
  'Kesehatan',
];

const NewsItem dummyHeadline = NewsItem(
  title: 'Pemerintah Umumkan Program Digitalisasi Layanan Publik Nasional',
  summary:
      'Program baru ditargetkan menjangkau seluruh provinsi dalam dua tahun ke depan.',
  category: 'Politik',
  time: '1 jam lalu',
);

const List<NewsItem> dummyLatestNews = [
  NewsItem(
    title: 'Rupiah Menguat Tipis di Tengah Sentimen Positif Pasar',
    summary: 'Investor menanti rilis data inflasi akhir pekan ini.',
    category: 'Ekonomi',
    time: '2 jam lalu',
  ),
  NewsItem(
    title: 'Startup Lokal Luncurkan Asisten AI Berbahasa Indonesia',
    summary: 'Layanan ini diklaim mampu memahami berbagai dialek daerah.',
    category: 'Teknologi',
    time: '3 jam lalu',
  ),
  NewsItem(
    title: 'Tim Nasional Menang Dramatis di Laga Kualifikasi',
    summary: 'Gol penentu tercipta di menit-menit akhir pertandingan.',
    category: 'Olahraga',
    time: '5 jam lalu',
  ),
  NewsItem(
    title: 'Festival Film Tahunan Umumkan Daftar Nominasi',
    summary: 'Sejumlah film independen mendominasi kategori utama.',
    category: 'Hiburan',
    time: '6 jam lalu',
  ),
  NewsItem(
    title: 'Ahli: Tidur Cukup Kunci Menjaga Daya Tahan Tubuh',
    summary: 'Studi terbaru menyoroti pentingnya pola tidur teratur.',
    category: 'Kesehatan',
    time: '8 jam lalu',
  ),
];
