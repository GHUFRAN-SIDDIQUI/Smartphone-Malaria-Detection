import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:malaria_app/providers/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = 'http://172.17.39.175:8080';

  http.Request createRequest({
    required String path,
    required String verb,
    String? jwt,
    Map<String, String>? body,
  }) {
    final request = http.Request(verb, Uri.parse('$baseUrl$path'));
    final Map<String, String> headers = {};
    if (jwt != null) {
      headers['Authorization'] = 'Bearer $jwt';
    }
    if (verb != 'GET') {
      headers['Content-Type'] = 'application/json';
    }
    if (body != null) {
      request.body = jsonEncode(body);
    }

    request.headers.addAll(headers);
    return request;
  }

  Future<bool> verifyToken({required String jwt}) async {
    final request = createRequest(
      path: '/auth/verify',
      verb: 'GET',
      jwt: jwt,
    );

    http.StreamedResponse res;
    try {
      res = await request.send();
    } catch (e) {
      // For any exception
      return false;
    }
    // 200 if token is valid, else 401
    return res.statusCode == 200;
  }

  Future<void> login({
    required WidgetRef ref,
    required BuildContext context,
    required String username,
    required String password,
  }) async {
    final body = {'username': username, 'password': password};
    final request =
        createRequest(path: '/auth/login', verb: 'POST', body: body);

    http.StreamedResponse res;
    try {
      res = await request.send();
    } catch (e) {
      // For any exception
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Server connection error!'),
          ),
        );
      }
      return;
    }

    if (res.statusCode == 404) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Username not found!'),
          ),
        );
      }
      return;
    }
    if (res.statusCode == 401) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect Password!'),
          ),
        );
      }
      return;
    }
    final Map<String, dynamic> respBody =
        jsonDecode(await res.stream.bytesToString());
    final token = respBody['token'];
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('loggedIn', true);
    prefs.setString('jwt', token);
    ref.read(loginProvider.notifier).login(token);
    if (context.mounted) {
      Navigator.popAndPushNamed(context, '/home');
    }
  }

  Future<bool> uploadData({
    required WidgetRef ref,
    required BuildContext context,
    required File imageFile,
    required String uuid,
    required String timestamp,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final jwt = prefs.getString('jwt') ?? '';

    http.MultipartRequest request =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/data'));

    Map<String, String> headers = {
      'Authorization': 'Bearer $jwt',
    };
    Map<String, String> fields = {
      'uuid': uuid,
      'timestamp': timestamp,
    };

    request.headers.addAll(headers);

    request.files
        .add(await http.MultipartFile.fromPath('image', imageFile.path));
    request.fields.addAll(fields);

    http.StreamedResponse res;
    try {
      res = await request.send();
    } catch (e) {
      // For any exception
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Server connection error!'),
          ),
        );
      }
      return false;
    }

    if (res.statusCode == 401) {
      ref.read(loginProvider.notifier).logout();
      prefs.setBool('loggedIn', false);
      prefs.setString('jwt', '');
      if (context.mounted) {
        Navigator.popAndPushNamed(context, '/login');
      }
      return false;
    }
    // Success
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Successfully uploaded user data'),
      ));
    }
    return true;
  }

  Future<Map<String, dynamic>?> fetchResult({
    required WidgetRef ref,
    required BuildContext context,
    required DateTime timestamp,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final jwt = prefs.getString('jwt') ?? '';
    final request = createRequest(
      path: '/data/${timestamp.toUtc().toIso8601String()}',
      verb: 'GET',
      jwt: jwt,
    );

    http.StreamedResponse res;
    try {
      res = await request.send();
    } catch (e) {
      // For any exception
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Server connection error!'),
          ),
        );
      }
      return null;
    }

    if (res.statusCode == 404) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Timestamp not found!'),
          ),
        );
      }
      return null;
    }
    if (res.statusCode == 401) {
      ref.read(loginProvider.notifier).logout();
      prefs.setBool('loggedIn', false);
      prefs.setString('jwt', '');
      if (context.mounted) {
        Navigator.popAndPushNamed(context, '/login');
      }
      return null;
    }

    return jsonDecode(await res.stream.bytesToString());
  }
}
