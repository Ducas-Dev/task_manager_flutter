import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/utils/button_component.dart';
import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/form_component.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';

import 'package:task_manager/views/compte_page.dart';
import 'package:task_manager/views/list_task_page.dart';

import 'package:task_manager/viewmodel/user_viewmodel.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserViewModel(),
      child: const _LoginPageContent(),
    );
  }
}

class _LoginPageContent extends StatelessWidget {
  const _LoginPageContent();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UserViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 50,
                      width: 150,
                    ),
                  ),

                  h(10),

                  Center(
                    child: TextComponent(
                      text: 'TechFix Manager',
                      fontSize: 25,
                      fw: FontWeight.bold,
                      textAlign: TextAlign.center,
                      color: primary,
                    ),
                  ),

                  h(5),

                  // =====================================================
                  // SOUS-TITRE
                  // =====================================================

                  Center(
                    child: TextComponent(
                      text: 'Connectez-vous pour gérer vos tâches',
                      fontSize: 15,
                      fw: FontWeight.normal,
                      textAlign: TextAlign.center,
                      color: Colors.grey,
                    ),
                  ),

                  h(25),

                  TextComponent(
                    text: "Nom utilisateur",
                    fontSize: 15,
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.usernameController,
                    type: TextInputType.text,
                    placeholder: 'Votre nom d\'utilisateur',
                    icon: Icons.person,
                    showIcon: true,
                  ),

                  h(15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mot de passe',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          // À implémenter plus tard
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text(
                          'Mot de passe oublié ?',
                        ),
                      ),
                    ],
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.passwordController,
                    type: TextInputType.text,
                    placeholder: 'Votre mot de passe',
                    icon: Icons.lock,
                    showIcon: true,
                    password: true,
                  ),

                  h(15),

                  // =====================================================
                  // MESSAGE D'ERREUR
                  // =====================================================

                  if (viewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: TextComponent(
                        text: viewModel.errorMessage!,
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),

                  SizedBox(
                    width: double.infinity,
                    child: ButtonComponent(
                      text: viewModel.isLoading
                          ? "Connexion..."
                          : "Connexion",
                      icon: Icons.login,
                      showIcon: true,
                      onPressed: viewModel.isLoading
                          ? null
                          : () async {
                              final success =
                                  await viewModel.login();

                              if (!context.mounted) return;

                              if (success) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Connexion réussie",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );

                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ListTaskPage(),
                                  ),
                                );
                              }
                            },
                    ),
                  ),

                  h(15),

                  // =====================================================
                  // SÉPARATEUR
                  // =====================================================

                  const Divider(
                    color: Colors.grey,
                    thickness: 1,
                    height: 30,
                  ),

                  h(15),

                  // =====================================================
                  // CRÉER UN COMPTE
                  // =====================================================

                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextComponent(
                          text: "Vous n'avez pas de compte ?",
                          fontSize: 15,
                          fw: FontWeight.normal,
                          color: secondary,
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ComptePage(),
                              ),
                            );
                          },
                          child: TextComponent(
                            text: "Créer un compte",
                            fw: FontWeight.normal,
                            color: primary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
