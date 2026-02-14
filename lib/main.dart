import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:to_do_list/ui/screens/home_screen.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  //deleteDb();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'to do list app',
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  routes: [GoRoute(path: '/', builder: (context, state) => HomeScreen())],
);

// Future<void> deleteDb() async {
//   final databasePath = await getDatabasesPath();
//   final path = join(databasePath, 'tasks_database');

//   await deleteDatabase(path);
// }
