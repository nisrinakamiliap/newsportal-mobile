import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_apps/guest/data/dummy_news.dart';
import 'package:mobile_apps/main.dart';
import 'package:mobile_apps/shared/widgets/news_image.dart';

Finder _verticalScrollable() => find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );

void main() {
  testWidgets('Guest Home tampil lalu bisa ke Login dan kembali',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NewsPortalApp());

    expect(find.text('NewsPortal'), findsOneWidget);
    expect(find.text('Breaking News'), findsOneWidget);
    expect(find.text(dummyHeadline.title), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Bookmark'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Guest Home'));
    await tester.pumpAndSettle();
    expect(find.text(dummyHeadline.title), findsOneWidget);
  });

  testWidgets('Klik berita dengan penulis membuka News Detail dan bisa kembali',
      (tester) async {
    await tester.pumpWidget(const NewsPortalApp());

    final item = dummyLatestNews.first;
    await tester.scrollUntilVisible(
      find.text(item.title),
      150,
      scrollable: _verticalScrollable(),
    );
    await tester.tap(find.text(item.title));
    await tester.pumpAndSettle();

    expect(find.byType(NewsImage), findsOneWidget);
    expect(find.text(item.category), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(item.publishedAt),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(item.publishedAt), findsOneWidget);
    expect(find.text(item.source), findsOneWidget);
    expect(find.text('Oleh ${item.author}'), findsOneWidget);

    final firstParagraph = item.content.split('\n\n').first.trim();
    await tester.scrollUntilVisible(
      find.text(firstParagraph),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(firstParagraph), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('NewsPortal'), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);
  });

  testWidgets('Klik berita tanpa penulis menyembunyikan info penulis',
      (tester) async {
    await tester.pumpWidget(const NewsPortalApp());

    final noAuthorItem = dummyLatestNews.firstWhere((n) => n.author == null);
    final categoryTab = find.text(noAuthorItem.category).first;
    await tester.ensureVisible(categoryTab);
    await tester.pumpAndSettle();
    await tester.tap(categoryTab);
    await tester.pumpAndSettle();

    await tester.tap(find.text(noAuthorItem.title));
    await tester.pumpAndSettle();

    expect(find.byType(NewsImage), findsOneWidget);
    expect(find.text(noAuthorItem.category), findsOneWidget);
    expect(find.text(noAuthorItem.title), findsOneWidget);

    final firstParagraph = noAuthorItem.content.split('\n\n').first.trim();
    await tester.scrollUntilVisible(
      find.text(firstParagraph),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(noAuthorItem.publishedAt), findsOneWidget);
    expect(find.text(noAuthorItem.source), findsOneWidget);
    expect(find.textContaining('Oleh '), findsNothing);
    expect(find.text(firstParagraph), findsOneWidget);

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

    final sport = dummyLatestNews.firstWhere((n) => n.category == 'Olahraga');
    final eco = dummyLatestNews.firstWhere((n) => n.category == 'Ekonomi');
    final polLatest =
        dummyLatestNews.firstWhere((n) => n.category == 'Politik');

    expect(find.text(dummyHeadline.title), findsOneWidget);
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
    expect(find.text(polLatest.title), findsOneWidget);
    expect(find.text(sport.title), findsNothing);

    // Kembali ke tab Semua.
    final allTab = find.text('Semua').first;
    await tester.ensureVisible(allTab);
    await tester.pumpAndSettle();
    await tester.tap(allTab);
    await tester.pumpAndSettle();

    expect(find.text(dummyHeadline.title), findsOneWidget);
    expect(find.text(eco.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(sport.title),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(sport.title), findsOneWidget);
  });

  testWidgets('Halaman Search mencari berdasarkan judul dan kategori',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const NewsPortalApp());

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Pencarian'), findsOneWidget);
    expect(find.text('Popular Tags'), findsOneWidget);
    expect(find.text('Hot News'), findsOneWidget);
    // Pastikan tidak ada riwayat pencarian palsu.
    expect(find.text('Recent Search'), findsNothing);

    // Cari berdasarkan judul berita.
    await tester.enterText(find.byType(TextField), 'Asisten AI');
    await tester.pumpAndSettle();

    final aiNews =
        dummyLatestNews.firstWhere((n) => n.category == 'Teknologi');
    expect(find.text(aiNews.title), findsOneWidget);
    expect(find.text('Hot News'), findsNothing);

    // Buka detail berita dari hasil pencarian lalu kembali.
    await tester.tap(find.text(aiNews.title));
    await tester.pumpAndSettle();
    expect(find.text(aiNews.source), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Reset lalu pilih Popular Tag kategori Ekonomi.
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Hot News'), findsOneWidget);

    await tester.tap(find.text('Ekonomi').first);
    await tester.pumpAndSettle();
    for (final item
        in dummyAllNews.where((n) => n.category == 'Ekonomi')) {
      expect(find.text(item.title), findsOneWidget);
    }

    // Kembali ke Home melalui tombol kembali di header Search.
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('NewsPortal'), findsOneWidget);
  });

  testWidgets('Responsif tanpa overflow pada lebar layar 360px, 390px, 430px',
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

      // Buka Detail Berita.
      await tester.tap(find.text(dummyHeadline.title));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Buka tab Search, Bookmark, Profile, lalu kembali ke Home.
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Bookmark'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
