import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aiot_peringatan_dini_hive/main.dart';

void main() {
  testWidgets('Menampilkan kerangka utama aplikasi AIoT Hive', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AiotPeringatanDiniApp());
    await tester.pump();

    expect(find.text('AIoT Peringatan Dini'), findsOneWidget);
    expect(find.text('Pantau'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Ambang Batas'), findsOneWidget);
  });
}
