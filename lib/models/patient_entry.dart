import 'package:intl/intl.dart';

enum Category {
  I,
  II,
  III,
  IV,
}

enum Species {
  FALCIPARUM,
  VIVAX,
}

class PatientEntry {
  final String uuid;
  final DateTime timestamp;
  final String name;
  final DateTime dob;
  final String gender;
  final bool? malaria;
  final Category? category;
  final Species? species;
  final bool computed;

  PatientEntry({
    required this.uuid,
    required this.timestamp,
    required this.name,
    required this.dob,
    required this.gender,
    this.malaria,
    this.category,
    this.species,
    this.computed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'timestamp': timestamp.subtract(Duration(microseconds: timestamp.microsecond))
          .toIso8601String(),
      'name': name,
      'dob': DateFormat('dd-MM-yyyy').format(dob),
      'gender': gender,
      'malaria': malaria != null ? (malaria! ? 1 : 0) : null,
      'category': category?.name,
      'species': species?.name,
      'computed': computed ? 1 : 0,
    };
  }
}
