/// File commentato per spiegare la logica base Flutter.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../domain/tabata_profile.dart';
import 'settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository();

  static const _table = 'tabata_profile';

  Future<Database> _openDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'tabata_pulse.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_table(
            id INTEGER PRIMARY KEY,
            work_seconds INTEGER NOT NULL,
            rest_seconds INTEGER NOT NULL,
            rounds INTEGER NOT NULL,
            cycles INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<TabataProfile> loadProfile() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return TabataProfile(
        workSeconds: prefs.getInt('work_seconds') ?? TabataProfile.defaults.workSeconds,
        restSeconds: prefs.getInt('rest_seconds') ?? TabataProfile.defaults.restSeconds,
        rounds: prefs.getInt('rounds') ?? TabataProfile.defaults.rounds,
        cycles: prefs.getInt('cycles') ?? TabataProfile.defaults.cycles,
      );
    }

    final db = await _openDb();
    final rows = await db.query(_table, where: 'id = 1');
    if (rows.isEmpty) {
      await saveProfile(TabataProfile.defaults);
      return TabataProfile.defaults;
    }

    return TabataProfile.fromMap(rows.first);
  }

  @override
  Future<void> saveProfile(TabataProfile profile) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('work_seconds', profile.workSeconds);
      await prefs.setInt('rest_seconds', profile.restSeconds);
      await prefs.setInt('rounds', profile.rounds);
      await prefs.setInt('cycles', profile.cycles);
      return;
    }

    final db = await _openDb();
    await db.insert(
      _table,
      {
        'id': 1,
        ...profile.toMap(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String> exportProfileToCsv(TabataProfile profile) async {
    final csv = StringBuffer()
      ..writeln('work_seconds,rest_seconds,rounds,cycles,total_seconds')
      ..writeln(
        '${profile.workSeconds},${profile.restSeconds},${profile.rounds},${profile.cycles},${profile.totalSeconds}',
      );

    if (kIsWeb) {
      return csv.toString();
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'tabata_profile_export.csv'));
    await file.writeAsString(csv.toString());
    return file.path;
  }
}
