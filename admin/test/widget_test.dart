// Basic smoke test: verify the EuroAqua admin app builds without throwing.
//
// The full app needs a backend running, so this only checks the widget tree
// constructs.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:euroaqua_admin/main.dart';

void main() {
  testWidgets('EuroAqua admin app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const EuroAquaAdminApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
