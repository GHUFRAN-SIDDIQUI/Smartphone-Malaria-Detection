import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:malaria_app/providers/state.dart';
import 'package:malaria_app/views/fetch_record.dart';
import 'package:malaria_app/views/patient_registration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends ConsumerStatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home>
    with SingleTickerProviderStateMixin {
  static const List<Tab> tabs = <Tab>[
    Tab(text: 'Registration'),
    Tab(text: 'Records'),
  ];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: tabs.length);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: <Widget>[
          IconButton(
            onPressed: () async {
              final themeNotifier = ref.read(themeModeProvider.notifier);
              var switchedTheme = themeProvider == ThemeMode.light
                  ? ThemeMode.dark
                  : ThemeMode.light;
              themeNotifier.state = switchedTheme;
              final prefs = await SharedPreferences.getInstance();
              prefs.setString('themeMode',
                  switchedTheme == ThemeMode.light ? 'light' : 'dark');
            },
            icon: Icon(themeProvider == ThemeMode.light
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined),
          ),
          IconButton(
            onPressed: () {
              ref.read(loginProvider.notifier).logout();
              Navigator.popAndPushNamed(context, '/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
        bottom: TabBar(
          tabs: tabs,
          controller: _tabController,
        ),
      ),
      body: TabBarView(controller: _tabController, children: const <Widget>[
        PatientRegistration(),
        FetchRecord(),
      ]),
    );
  }
}
