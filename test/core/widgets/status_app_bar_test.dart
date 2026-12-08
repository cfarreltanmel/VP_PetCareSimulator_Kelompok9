import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/widgets/status_app_bar.dart';

void main() {
  testWidgets('menampilkan Hour dan koin, dan tap koin memanggil onCoinTap', (tester) async {
    var tapped = 0;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: StatusAppBar(
          title: 'Toko',
          coins: 90,
          hour: 48,
          onCoinTap: () => tapped++,
        ),
        body: const SizedBox(),
      ),
    ));

    expect(find.text('Toko'), findsOneWidget);
    expect(find.text('Hour 48'), findsOneWidget);
    expect(find.text('90'), findsOneWidget);

    await tester.tap(find.byType(ActionChip));
    expect(tapped, 1);
  });
}