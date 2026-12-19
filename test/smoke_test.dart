// Smoke test of the application shell: without a backend (HTTP fails in
// widget tests) the app shows its own fallback name in the app bar and the
// browser tab title.
import 'package:cyrodracs_frontend/cyrodracs_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photracs_frontend/main.dart';

void main() {
  testWidgets('fallback name photracs without a backend', (tester) async {
    expect(fallbackName, 'photracs');
    await tester.pumpWidget(const CyrodracsApp(fallbackName: fallbackName));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('photracs')),
        findsOneWidget);
    expect(tester.widget<Title>(find.byType(Title).last).title, 'photracs');
  });
}
