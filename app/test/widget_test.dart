import 'package:flutter_test/flutter_test.dart';
import 'package:jahitin/main.dart';

void main() {
  testWidgets('menampilkan judul aplikasi', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Jahitin'), findsOneWidget);
  });
}
