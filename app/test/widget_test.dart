import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trio/theme.dart';

void main() {
  testWidgets('Avatar shows the first letter of the name', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Scaffold(body: Avatar('trio'))));
    expect(find.text('T'), findsOneWidget);
  });
}
