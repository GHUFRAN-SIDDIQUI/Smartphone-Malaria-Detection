import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:malaria_app/api_service.dart';
import 'package:sqflite/sqflite.dart';

class LoginState {
  bool loggedIn;
  String jwt;

  LoginState()
      : loggedIn = false,
        jwt = '';
}

class LoginNotifier extends StateNotifier<LoginState> {
  LoginNotifier(super._state);

  void logout() {
    state.loggedIn = false;
    state.jwt = '';
  }

  void login(String jwt) {
    state.loggedIn = true;
    state.jwt = jwt;
  }
}

final loginProvider = StateNotifierProvider<LoginNotifier, LoginState>(
    (ref) => LoginNotifier(LoginState()));

final apiProvider = Provider<ApiService>(
  (ref) => ApiService(),
);

final dbProvider = StateProvider<Database?>((ref) => null);

final themeModeProvider = StateProvider<ThemeMode>(
  (ref) => ThemeMode.light,
);
