import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/di/dependencies.dart';
import 'package:pet_care_simulator/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Menampilkan layar penamaan pet pertama saat pertama kali dibuka', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final deps = await AppDependencies.init(serviceFailureRate: 0);

    await tester.pumpWidget(PetCareSimulatorApp(dependencies: deps));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Mulai Merawat'), findsOneWidget);
  });
}
