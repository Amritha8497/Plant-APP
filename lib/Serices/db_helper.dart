import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'query_table.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {
  final _databaseName = 'thalirkart.db';
  final _databaseVersion = 42;
  final _newVersion = 43;
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  _initDB() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _newVersion,
        onCreate: (db, version) => _onCreate(db),
        onUpgrade: _onUpgrade);
  }

  getDatabaseApplicationPath() async {
    Directory? applicationPath = await getApplicationDocumentsDirectory();
    return applicationPath?.path;
  }

  _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (newVersion > oldVersion) {
      for (int i = 0; i < (newVersion - oldVersion); i++) {
        try {
          await db.execute(QuerryTable.dbUpgradeQueryTable[i]);
        } catch (e) {
          continue;
        }
      }
    }
  }
  _onCreate(Database db) async {
    for (int i = 0; i < QuerryTable.dbQueryTable.length; i++) {
      try {
        await db.execute(QuerryTable.dbQueryTable[i]);
      } catch (e) {
        log(e.toString());
        continue;
      }
    }
  }
}
