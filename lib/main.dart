import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/utils/routeur.dart';
import 'package:task_manager/views/splash.dart';
import 'package:task_manager/viewmodel/task_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskViewModel(),
      child: const TechFix(),
    ),
  );
}

class TechFix extends StatelessWidget {
  const TechFix({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: Routeur.routeInitiale,
      home: const Scaffold(
        body: Splash(),
      ),
    );
  }
}
