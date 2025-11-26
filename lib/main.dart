import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'providers/state.dart';
import 'views/home.dart';
import 'views/login_screen.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final prefs = await SharedPreferences.getInstance();
  final themeMode = (prefs.getString('themeMode') ?? 'light') == 'light'
      ? ThemeMode.light
      : ThemeMode.dark;
  final jwt = prefs.getString('jwt') ?? '';
  final loggedIn = prefs.getBool('loggedIn') ?? false;

  final container = ProviderContainer();
  container.read(themeModeProvider.notifier).state = themeMode;
  if (loggedIn) {
    final apiService = container.read(apiProvider);
    final valid = await apiService.verifyToken(jwt: jwt);
    final loginNotifier = container.read(loginProvider.notifier);
    if (valid) {
      loginNotifier.login(jwt);
    } else {
      loginNotifier.logout();
      prefs.setBool('loggedIn', false);
      prefs.setString('jwt', '');
    }
  }

  final database = await openDatabase(
    join(await getDatabasesPath(), 'malaria_db'),
    onCreate: (db, version) {
      return db.execute('CREATE TABLE patient_data(uuid TEXT,'
          'timestamp TEXT, name TEXT, dob TEXT, gender TEXT,'
          'malaria INTEGER, category TEXT, species TEXT, computed INTEGER,'
          'CONSTRAINT PK_entry PRIMARY KEY (uuid, timestamp));');
    },
    version: 1,
  );
  container.read(dbProvider.notifier).state = database;

  FlutterNativeSplash.remove();
  runApp(UncontrolledProviderScope(
    container: container,
    child: const MalariaApp(),
  ));
}

class MalariaApp extends ConsumerWidget {
  const MalariaApp({Key? key}) : super(key: key);

  ThemeData getTheme(Brightness brightness) {
    const Color seedColor = Color(0xFF638DCB);
    return ThemeData(
        brightness: brightness,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: brightness,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: seedColor,
          centerTitle: true,
        ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initRoute = ref.watch(loginProvider).loggedIn ? '/home' : '/login';
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Malaria App',
      initialRoute: initRoute,
      routes: <String, WidgetBuilder>{
        '/home': (context) => const Home(),
        '/login': (context) => const LoginScreen(),
      },
      theme: getTheme(Brightness.light),
      darkTheme: getTheme(Brightness.dark),
      themeMode: themeMode,
    );
  }
}
