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
    expect(find.text('Headline'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Guest Home'));
    await tester.pumpAndSettle();
    expect(find.text('Headline'), findsOneWidget);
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

    expect(find.text('Detail Berita'), findsOneWidget);
    expect(find.byType(NewsImage), findsOneWidget);
    expect(find.text(item.category), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(item.publishedAt),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(item.publishedAt), findsOneWidget);
    expect(find.text('Oleh ${item.author}'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(item.content),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(item.content), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Detail Berita'), findsNothing);
    expect(find.text('NewsPortal'), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);
  });

  testWidgets('Klik berita tanpa penulis menyembunyikan info penulis',
      (tester) async {
    await tester.pumpWidget(const NewsPortalApp());

    final noAuthorItem = dummyLatestNews.firstWhere((n) => n.author == null);
    final categoryChip =
        find.widgetWithText(ChoiceChip, noAuthorItem.category);
    await tester.ensureVisible(categoryChip);
    await tester.pumpAndSettle();
    await tester.tap(categoryChip);
    await tester.pumpAndSettle();

    await tester.tap(find.text(noAuthorItem.title));
    await tester.pumpAndSettle();

    expect(find.text('Detail Berita'), findsOneWidget);
    expect(find.byType(NewsImage), findsOneWidget);
    expect(find.text(noAuthorItem.category), findsOneWidget);
    expect(find.text(noAuthorItem.title), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(noAuthorItem.content),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(noAuthorItem.publishedAt), findsOneWidget);
    expect(find.textContaining('Oleh '), findsNothing);
    expect(find.text(noAuthorItem.content), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Detail Berita'), findsNothing);
  });

  testWidgets('Filter kategori menyaring berita dan Semua menampilkan seluruhnya',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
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

    // Awalnya "Semua" terpilih: Headline dan berita Ekonomi tampil di atas.
    expect(find.text(dummyHeadline.title), findsOneWidget);
    expect(find.text(eco.title), findsOneWidget);

    // Pilih kategori Olahraga (bukan kategori Headline).
    final sportChip = find.widgetWithText(ChoiceChip, 'Olahraga');
    await tester.ensureVisible(sportChip);
    await tester.pumpAndSettle();
    await tester.tap(sportChip);
    await tester.pumpAndSettle();

    expect(find.text(sport.title), findsOneWidget);
    expect(find.text(eco.title), findsNothing);
    expect(find.text('Headline'), findsNothing);

    // Pilih kategori Politik (sama dengan kategori Headline).
    final polChip = find.widgetWithText(ChoiceChip, 'Politik');
    await tester.ensureVisible(polChip);
    await tester.pumpAndSettle();
    await tester.tap(polChip);
    await tester.pumpAndSettle();

    expect(find.text('Headline'), findsOneWidget);
    expect(find.text(dummyHeadline.title), findsOneWidget);
    expect(find.text(polLatest.title), findsOneWidget);
    expect(find.text(sport.title), findsNothing);

    // Kembali ke "Semua": seluruh berita tersedia kembali.
    final allChip = find.widgetWithText(ChoiceChip, 'Semua');
    await tester.ensureVisible(allChip);
    await tester.pumpAndSettle();
    await tester.tap(allChip);
    await tester.pumpAndSettle();

    expect(find.text('Headline'), findsOneWidget);
    expect(find.text(eco.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(sport.title),
      150,
      scrollable: _verticalScrollable(),
    );
    expect(find.text(sport.title), findsOneWidget);
  });
}
