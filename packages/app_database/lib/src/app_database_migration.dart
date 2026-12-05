import 'package:sqflite/sqflite.dart';

/// Takes the app database from one version to the next.
typedef AppDatabaseMigration = Future<void> Function(Database database);
