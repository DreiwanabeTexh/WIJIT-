import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'wijit_database.dart';

/// Opens WIJIT's local WAL SQLite database inside the app's private documents
/// directory. Safe to call from both `main()` and `backgroundMain()`.
Future<WijitDatabase> openLocalWijitDatabase({
  String fileName = 'wijit.sqlite',
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, fileName));
  return WijitDatabase.forFile(file);
}
