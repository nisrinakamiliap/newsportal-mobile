import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_apps/guest/data/dummy_news.dart';
import 'package:mobile_apps/main.dart';
import 'package:mobile_apps/shared/widgets/news_image.dart';
import 'package:mobile_apps/shared/widgets/news_portal_logo.dart';

Finder _verticalScrollable() => find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );

void main() {
  testWidgets('Bold Modern Home tampil dengan logo, ticker, bookmark & Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());
    await tester.pumpAndSettle();

    expect(find.byType(NewsPortalLogo), findsOneWidget);
    expect(find.byType(NewsPortalMark), findsOneWidget);
    expect(find.text('NewsPortal'), findsOneWidget);
    expect(find.text('BREAKING NEWS'), findsOneWidget);
    expect(find.text(dummyHeadline.title), findsOneWidget);
    expect(find.text('Berita Terbaru'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Toggle bookmark pada Featured Hero.
    expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
    await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

    // Navigasi ke Login lalu kembali ke Guest Home.
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsPortalLogo), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Guest Home'));
    await tester.pumpAndSettle();
    expect(find.text(dummyHeadline.title), findsOneWidget);
  });

  testWidgets('Klik berita membuka News Detail lengkap dengan bookmark & share',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());
    await tester.pumpAndSettle();

    final item = dummyLatestNews.first;
    await tester.scrollUntilVisible(
      find.text(item.title),
      150,
      scrollable: _verticalScrollable(),
    );
    await tester.tap(find.text(item.title));
    await tester.pumpAndSettle();

    expect(find.byType(NewsPortalLogo), findsOneWidget);
    expect(find.byType(NewsImage), findsWidgets);
    expect(find.text(item.category), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);
    expect(find.text(item.publishedAt), findsOneWidget);
    expect(find.text(item.source), findsOneWidget);
    expect(find.text('Oleh ${item.author}'), findsOneWidget);
    expect(find.text('${item.views} dibaca'), findsOneWidget);
    expect(find.byTooltip('Simpan berita'), findsOneWidget);
    expect(find.byTooltip('Bagikan berita'), findsOneWidget);

    // Tamu yang menekan Simpan berita diarahkan untuk masuk / daftar.
    await tester.tap(find.byTooltip('Simpan berita'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk / Daftar'), findsOneWidget);
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();

    final firstParagraph = item.content.split('\n\n').first.trim();
    await tester.scrollUntilVisible(
      find.text(firstParagraph),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(firstParagraph), findsOneWidget);
    expect(find.text('Laporan Selengkapnya'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('NewsPortal'), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);
  });

  testWidgets('Klik berita tanpa penulis menyembunyikan info penulis',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());
    await tester.pumpAndSettle();

    final noAuthorItem = dummyLatestNews.firstWhere((n) => n.author == null);
    final categoryTab = find.text(noAuthorItem.category).first;
    await tester.ensureVisible(categoryTab);
    await tester.pumpAndSettle();
    await tester.tap(categoryTab);
    await tester.pumpAndSettle();

    await tester.tap(find.text(noAuthorItem.title));
    await tester.pumpAndSettle();

    expect(find.byType(NewsImage), findsWidgets);
    expect(find.text(noAuthorItem.title), findsOneWidget);
    expect(find.text(noAuthorItem.publishedAt), findsOneWidget);
    expect(find.text(noAuthorItem.source), findsOneWidget);
    expect(find.textContaining('Oleh '), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('NewsPortal'), findsOneWidget);
  });

  testWidgets('Filter tab kategori menyaring berita dan Semua menampilkan semua',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());
    await tester.pumpAndSettle();

    final sport = dummyLatestNews.firstWhere((n) => n.category == 'Olahraga');
    final eco = dummyLatestNews.firstWhere((n) => n.category == 'Ekonomi');
    final polLatest =
        dummyLatestNews.firstWhere((n) => n.category == 'Politik');

    expect(find.text(dummyHeadline.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(eco.title),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(eco.title), findsOneWidget);

    // Pilih tab kategori Olahraga.
    final sportTab = find.text('Olahraga').first;
    await tester.ensureVisible(sportTab);
    await tester.pumpAndSettle();
    await tester.tap(sportTab);
    await tester.pumpAndSettle();

    expect(find.text(sport.title), findsOneWidget);
    expect(find.text(eco.title), findsNothing);
    expect(find.text(dummyHeadline.title), findsNothing);

    // Pilih tab kategori Politik.
    final polTab = find.text('Politik').first;
    await tester.ensureVisible(polTab);
    await tester.pumpAndSettle();
    await tester.tap(polTab);
    await tester.pumpAndSettle();

    expect(find.text(dummyHeadline.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(polLatest.title),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(polLatest.title), findsOneWidget);
    expect(find.text(sport.title), findsNothing);

    // Kembali ke tab Semua.
    final allTab = find.text('Semua').first;
    await tester.ensureVisible(allTab);
    await tester.pumpAndSettle();
    await tester.tap(allTab);
    await tester.pumpAndSettle();

    expect(find.text(dummyHeadline.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(sport.title),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(sport.title), findsOneWidget);
  });

  testWidgets('Search Page mendukung recent search, trending, dan highlight',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();

    expect(find.text('Pencarian'), findsOneWidget);
    expect(find.text('Pencarian Terakhir'), findsOneWidget);
    expect(find.text('Topik Trending'), findsOneWidget);
    expect(find.text('Sorotan Utama'), findsOneWidget);

    // Cari berdasarkan judul berita (dengan keyword highlight).
    await tester.enterText(find.byType(TextField), 'Asisten AI');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final aiNews =
        dummyLatestNews.firstWhere((n) => n.category == 'Teknologi');
    expect(find.text(aiNews.title), findsOneWidget);
    expect(find.text('Sorotan Utama'), findsNothing);

    // Buka detail berita dari hasil pencarian lalu kembali.
    await tester.tap(find.text(aiNews.title));
    await tester.pumpAndSettle();
    expect(find.text(aiNews.source), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Reset lalu pastikan riwayat "Asisten AI" muncul di Pencarian Terakhir.
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Asisten AI'), findsOneWidget);
    expect(find.text('Sorotan Utama'), findsOneWidget);

    // Pilih Topik Trending kategori Ekonomi.
    await tester.tap(find.text('Ekonomi').first);
    await tester.pumpAndSettle();
    for (final item in dummyAllNews.where((n) => n.category == 'Ekonomi')) {
      expect(find.text(item.title), findsOneWidget);
    }

    // Uji empty state pencarian.
    await tester.enterText(find.byType(TextField), 'KataKunciTidakAda999');
    await tester.pumpAndSettle();
    expect(find.text('Berita Tidak Ditemukan'), findsOneWidget);

    // Kembali ke Beranda melalui tombol kembali di header Pencarian.
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('NewsPortal'), findsOneWidget);
  });

  testWidgets('Responsif tanpa overflow pada 360x800, 390x844, dan 430x932',
      (tester) async {
    const sizes = [
      Size(360, 800),
      Size(390, 844),
      Size(430, 932),
    ];

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const NewsPortalApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Buka menu kanal berita.
      await tester.tap(find.byTooltip('Menu kanal'));
      await tester.pumpAndSettle();
      expect(find.text('KANAL BERITA'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Buka Detail Berita.
      await tester.tap(find.text(dummyHeadline.title));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Buka tab Cari, Simpan, Profil, lalu kembali ke Beranda.
      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
