import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/viewmodel/user_viewmodel.dart';
import 'package:task_manager/viewmodel/task_viewmodel.dart';
import 'package:task_manager/views/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserViewModel(),
        ),

        ChangeNotifierProvider(
          create: (_) => TaskViewModel(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      home: const Splash(),
    );
  }
}
