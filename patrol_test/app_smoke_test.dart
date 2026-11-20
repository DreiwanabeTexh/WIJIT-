import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/main.dart';

void main() {
  patrolTest('app launches and shows the home scaffold', ($) async {
    await $.pumpWidgetAndSettle(const MyApp());

    expect($(Scaffold), findsOneWidget);
  });
}
