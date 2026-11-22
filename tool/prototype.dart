// REFERENCE PROTOTYPE entry point. Run: flutter run -d <device-id> -t tool/prototype.dart
// See tool/prototype/README.md. Not part of the shipped app (lives outside lib/).
import 'package:flutter/material.dart';
import 'package:wijit/background/background_entrypoint.dart'; // ignore: unused_import
import 'package:wijit/overlay/overlay_entrypoint.dart'; // ignore: unused_import

import 'prototype/proto_app.dart';

void main() => runApp(const PrototypeApp());
