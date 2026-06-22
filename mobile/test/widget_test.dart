// Basic smoke test: verify the EuroAqua app builds without throwing.
//
// The full app needs a backend + device permissions (camera, notifications),
// so this only checks that the widget tree constructs.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:euroaqua_mobile/main.dart';

void main() {
  testWidgets('EuroAqua app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const EuroAquaApp());

    // The first frame may schedule async work (token loading); pump once.
    await tester.pump();

    // Sanity check: the app should expose at least one widget.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
