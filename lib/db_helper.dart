import 'package:intl/intl.dart';
import 'package:malaria_app/models/patient_entry.dart';
import 'package:sqflite/sqflite.dart';

const table = 'patient_data';

Future<void> insertData(Database db, PatientEntry entry) async {
  await db.insert(
    table,
    entry.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<PatientEntry>> fetchData(Database db, String uuid) async {
  final List<Map<String, dynamic>> maps =
      await db.query(table, where: "uuid = ?", whereArgs: [uuid]);

  // Convert the List<Map<String, dynamic> into a List<PatientEntry>.
  return List.generate(maps.length, (i) {
    return PatientEntry(
      uuid: maps[i]['uuid'],
      name: maps[i]['name'],
      timestamp: DateTime.parse(maps[i]['timestamp']),
      dob: DateFormat('dd-MM-yyyy').parse(maps[i]['dob']),
      gender: maps[i]['gender'],
      malaria: (maps[i]['malaria'] == null
          ? null
          : (maps[i]['malaria'] as int == 0 ? false : true)),
      species: maps[i]['species'] == null
          ? null
          : Species.values.firstWhere((e) => e.name == maps[i]['species']),
      category: maps[i]['category'] == null
          ? null
          : Category.values.firstWhere((e) => e.name == maps[i]['category']),
      computed: maps[i]['computed'] as int == 0 ? false : true,
    );
  });
}

Future<PatientEntry> fetchByUuidAndTimestamp(
  Database db,
  String uuid,
  String timestamp,
) async {
  final List<Map<String, dynamic>> maps = await db.query(
    table,
    where: "uuid = ? AND timestamp = ?",
    whereArgs: [uuid, timestamp],
  );

  // Convert the List<Map<String, dynamic> into a List<PatientEntry>.
  return List.generate(maps.length, (i) {
    return PatientEntry(
      uuid: maps[i]['uuid'],
      name: maps[i]['name'],
      timestamp: DateTime.parse(maps[i]['timestamp']),
      dob: DateFormat('dd-MM-yyyy').parse(maps[i]['dob']),
      gender: maps[i]['gender'],
      malaria: (maps[i]['malaria'] == null
          ? null
          : (maps[i]['malaria'] as int == 0 ? false : true)),
      species: maps[i]['species'] == null
          ? null
          : Species.values.firstWhere((e) => e.name == maps[i]['species']),
      category: maps[i]['category'] == null
          ? null
          : Category.values.firstWhere((e) => e.name == maps[i]['category']),
      computed: maps[i]['computed'] as int == 0 ? false : true,
    );
  })[0];
}

Future<void> updateData(Database db, Map<String, dynamic> entryMap) async {
  final entry = await fetchByUuidAndTimestamp(
      db, entryMap['uuid'], entryMap['timestamp']);
  final updatedEntry = PatientEntry(
    uuid: entry.uuid,
    timestamp: entry.timestamp,
    name: entry.name,
    dob: entry.dob,
    gender: entry.gender,
    computed: entryMap['computed'] as bool,
    malaria: entryMap['malaria'] as bool,
    species: entryMap['species'] == null
        ? null
        : Species.values.firstWhere((e) => e.name == entryMap['species']),
    category: entryMap['category'] == null
        ? null
        : Category.values.firstWhere((e) => e.name == entryMap['category']),
  );
  await db.update(
    table,
    updatedEntry.toMap(),
    where: "uuid = ? AND timestamp = ?",
    whereArgs: [updatedEntry.uuid, updatedEntry.timestamp],
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}
