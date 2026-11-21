import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/viewmodel/user_viewmodel.dart';

import 'login_page.dart';
import 'list_task_page.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {

  @override
  void initState() {
    super.initState();

    checkUserSession();
  }

  Future<void> checkUserSession() async {

    final userViewModel = context.read<UserViewModel>();

    try {

      await userViewModel.restoreSession();

      if (!mounted) return;

      if (userViewModel.isAuthenticated) {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const ListTaskPage(),
          ),
        );

      } else {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
      }

    } catch (e) {

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: SizedBox(
          width: 200,
          height: 240,

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 10),

              const Text(
                'Une application de gestion de tâches',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              const CircularProgressIndicator(
                color: Colors.blue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
