import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:malaria_app/db_helper.dart';
import 'package:malaria_app/models/patient_entry.dart';
import 'package:malaria_app/providers/state.dart';

class PatientRegistration extends ConsumerStatefulWidget {
  const PatientRegistration({super.key});

  @override
  ConsumerState<PatientRegistration> createState() =>
      _PatientRegistrationState();
}

class _PatientRegistrationState extends ConsumerState<PatientRegistration>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _aadhaarController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  late String _gender;
  late File? _image;
  bool _imageUploaded = false;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
      child: ScrollConfiguration(
        behavior: const MaterialScrollBehavior().copyWith(overscroll: false),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 16.0),
                TextFormField(
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: false,
                    decimal: false,
                  ),
                  textInputAction: TextInputAction.next,
                  controller: _aadhaarController,
                  decoration: const InputDecoration(
                    labelText: 'Aadhaar',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length != 12) {
                      return "Please enter a valid Aadhaar number";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter a valid Name";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length != 10) {
                      return "Please enter a valid Phone number";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                DropdownButtonFormField(
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(
                      value: 'Male',
                      child: Text('Male'),
                    ),
                    DropdownMenuItem(
                      value: 'Female',
                      child: Text('Female'),
                    ),
                    DropdownMenuItem(
                      value: 'Other',
                      child: Text('Other'),
                    ),
                  ],
                  onChanged: (value) {
                    _gender = value!;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                  ),
                  readOnly: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter a valid Date";
                    }
                    return null;
                  },
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      setState(() {
                        _dateController.text =
                            DateFormat('dd-MM-yyyy').format(pickedDate);
                      });
                    }
                  },
                ),
                const SizedBox(height: 16.0),
                !_imageUploaded
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          OutlinedButton.icon(
                            onPressed: () {
                              pickImage(ImageSource.gallery);
                            },
                            icon: const Icon(Icons.image),
                            label: const Text('Gallery'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              pickImage(ImageSource.camera);
                            },
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Camera'),
                          ),
                        ],
                      )
                    : ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: double.infinity),
                        child: Stack(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: Image.file(
                                _image!,
                                fit: BoxFit.fitWidth,
                              ),
                            ),
                            Align(
                              alignment: Alignment.topRight,
                              child: IconButton(
                                onPressed: () {
                                  _image?.delete();
                                  setState(() {
                                    _image = null;
                                    _imageUploaded = false;
                                  });
                                },
                                icon: const Icon(Icons.cancel_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),
                const SizedBox(height: 16.0),
                FilledButton(
                  child: const Text(
                    'Submit',
                    textScaleFactor: 1.2,
                  ),
                  onPressed: () async {
                    if (_imageUploaded) {
                      if (_formKey.currentState!.validate()) {
                        final apiService = ref.read(apiProvider);
                        final uuid = md5
                            .convert(utf8.encode(_aadhaarController.text))
                            .toString();
                        final now = DateTime.now().toUtc();
                        final timestamp = now
                            .subtract(Duration(microseconds: now.microsecond))
                            .toIso8601String();
                        bool success = false;
                        if (context.mounted) {
                          success = await apiService.uploadData(
                            ref: ref,
                            context: context,
                            imageFile: _image!,
                            uuid: uuid,
                            timestamp: timestamp,
                          );
                        }
                        if (success) {
                          final db = ref.watch(dbProvider);
                          insertData(
                            db!,
                            PatientEntry(
                              uuid: uuid,
                              timestamp: now,
                              name: _nameController.text,
                              dob: DateFormat('dd-MM-yyyy')
                                  .parse(_dateController.text),
                              gender: _gender,
                            ),
                          );
                        }
                      }
                    } else {
                      _formKey.currentState!.validate();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text('Select slide image to upload'),
                        ));
                      }
                    }
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    if (image == null) return;
    File imageTemp = File(image.path);

    ImageProperties properties =
        await FlutterNativeImage.getImageProperties(imageTemp.path);
    if (properties.height != properties.width) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Aspect Ratio of image must be 1:1'),
        ));
        return;
      }
    }
    imageTemp = await FlutterNativeImage.compressImage(
      imageTemp.path,
      targetHeight: 200,
      targetWidth: 200,
    );

    setState(() {
      _image = imageTemp;
      _imageUploaded = true;
    });
    if (!mounted) return;
  }

  @override
  bool get wantKeepAlive => true;
}
