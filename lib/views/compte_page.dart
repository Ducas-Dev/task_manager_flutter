import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/utils/button_component.dart';
import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/form_component.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/views/login_page.dart';
import 'package:task_manager/viewmodel/user_viewmodel.dart';

class ComptePage extends StatelessWidget {
  const ComptePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserViewModel(),
      child: const _ComptePageContent(),
    );
  }
}

class _ComptePageContent extends StatelessWidget {
  const _ComptePageContent();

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
                  // LOGO
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 50,
                      width: 150,
                    ),
                  ),

                  h(10),

                  // TITRE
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

                  // SOUS-TITRE
                  Center(
                    child: TextComponent(
                      text: 'Créez un compte pour gérer vos tâches',
                      fontSize: 15,
                      fw: FontWeight.normal,
                      textAlign: TextAlign.center,
                      color: Colors.grey,
                    ),
                  ),

                  h(25),

                  // NOM COMPLET
                  TextComponent(
                    text: "Nom",
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.nomController,
                    type: TextInputType.text,
                    placeholder: "Votre nom",
                    icon: Icons.person,
                    showIcon: true,
                  ),

                  h(15),

                  // NOM COMPLET
                  TextComponent(
                    text: "Prénom",
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.prenomController,
                    type: TextInputType.text,
                    placeholder: "Votre prénom",
                    icon: Icons.person,
                    showIcon: true,
                  ),


                  // EMAIL
                  TextComponent(
                    text: "Adresse e-mail",
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.emailController,
                    type: TextInputType.emailAddress,
                    placeholder: "Votre adresse e-mail",
                    icon: Icons.email,
                    showIcon: true,
                  ),

                  h(15),

                  // MOT DE PASSE
                  TextComponent(
                    text: "Mot de passe",
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.passwordController,
                    type: TextInputType.text,
                    placeholder: 'Votre mot de passe',
                    icon: Icons.password,
                    showIcon: true,
                    password: true,
                    showIconSuffix: true,
                    iconSuffix: Icons.remove_red_eye,
                  ),

                  h(15),

                  // CONFIRMATION MOT DE PASSE
                  TextComponent(
                    text: "Confirmer le mot de passe",
                    fw: FontWeight.bold,
                  ),

                  h(2),

                  FormComponent(
                    controller: viewModel.passwordConfirmController,
                    type: TextInputType.text,
                    placeholder: "Confirmer le mot de passe",
                    icon: Icons.lock_clock,
                    showIcon: true,
                    password: true,
                  ),

                  h(15),

                  // MESSAGE D'ERREUR
                  if (viewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: TextComponent(
                        text: viewModel.errorMessage!,
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),

                  // BOUTON CREER COMPTE
                  SizedBox(
                    width: double.infinity,
                    child: ButtonComponent(
                      text: viewModel.isLoading
                          ? "Création..."
                          : "Créer un compte",
                      icon: Icons.person_add,
                      showIcon: true,
                      onPressed: viewModel.isLoading
                          ? null
                          : () async {
                              final success =
                                  await viewModel.register();

                              if (!context.mounted) return;

                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Compte créé avec succès",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );

                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const LoginPage(),
                                  ),
                                );
                              }
                            },
                    ),
                  ),

                  h(15),

                  // LIEN VERS LOGIN
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextComponent(
                          text: "Vous avez déjà un compte ?",
                          fontSize: 15,
                          fw: FontWeight.normal,
                          color: secondary,
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          child: TextComponent(
                            text: "Se connecter",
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
