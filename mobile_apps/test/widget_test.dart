import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_apps/main.dart';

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
}
