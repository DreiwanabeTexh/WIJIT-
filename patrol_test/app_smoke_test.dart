import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/main.dart';

void main() {
  patrolTest('app launches into the home scaffold or the first-run welcome', (
    $,
  ) async {
    // Not pumpAndSettle: OJO floats forever, so the frame never "settles".
    await $.pumpWidget(const MyApp());
    await $.pump(const Duration(seconds: 3));

    expect($(MyHomePage), findsOneWidget);
    expect($(Scaffold), findsWidgets);
  });
}
