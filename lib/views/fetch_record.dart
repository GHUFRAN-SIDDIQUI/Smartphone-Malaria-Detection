import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:malaria_app/db_helper.dart';
import 'package:malaria_app/providers/state.dart';

import '../models/patient_entry.dart';

class FetchRecord extends ConsumerStatefulWidget {
  const FetchRecord({super.key});

  @override
  ConsumerState<FetchRecord> createState() => _FetchRecordState();
}

class _FetchRecordState extends ConsumerState<FetchRecord>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _aadhaarController = TextEditingController();
  List<PatientEntry> entries = <PatientEntry>[];

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(dbProvider);
    super.build(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 16.0),
          TextField(
            controller: _aadhaarController,
            keyboardType: const TextInputType.numberWithOptions(
              signed: false,
              decimal: false,
            ),
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              labelText: 'Aadhaar',
              border: OutlineInputBorder(),
            ),
            onEditingComplete: () async {
              final searchData = await fetchData(
                db!,
                md5.convert(utf8.encode(_aadhaarController.text)).toString(),
              );
              setState(() {
                entries = searchData;
              });
            },
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: entries
                  .map((e) => ListTile(
                        title: Text(
                          DateFormat('dd-MM-yyyy hh:mm:ss a').format(e.timestamp.toLocal()),
                        ),
                        trailing: OutlinedButton(
                          child: const Text('Get Result'),
                          onPressed: () async {
                            final apiService = ref.read(apiProvider);
                            final entryMap = await apiService.fetchResult(
                              ref: ref,
                              context: context,
                              timestamp: e.timestamp,
                            );
                            if (entryMap != null) {
                              if (!(entryMap['computed'] as bool)) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Result not computed yet!'),
                                    ),
                                  );
                                }
                              } else {
                                updateData(db!, entryMap);
                                // TODO show dialog with result
                                if (context.mounted) {
                                  await showDialog<void>(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: const Text('Patient Info'),
                                        content: SingleChildScrollView(
                                          child: ListBody(
                                            children: <Widget>[
                                              Text('Name: ${e.name}'),
                                              Text('Date of Birth: '
                                                  '${DateFormat('dd-MM-yyyy').format(e.dob)}'),
                                              Text('Gender: ${e.gender}'),
                                              Text(
                                                  'Detection: ${(entryMap['malaria-prediction'] as bool) ? 'Present' : 'Absent'}'),
                                              if (entryMap.containsKey('category')) Text('Category: ${entryMap['category']}'),
                                              if (entryMap.containsKey('species')) Text('Species: ${entryMap['species']}'),
                                            ],
                                          ),
                                        ),
                                        actions: <Widget>[
                                          TextButton(
                                            child: const Text('Dismiss'),
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                          TextButton(
                                            child: const Text('Generate PDF'),
                                            onPressed: () {
                                              // TODO create PDF
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
