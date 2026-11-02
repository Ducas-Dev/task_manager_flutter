import 'package:flutter/material.dart';

import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/services/user_session.dart';
import 'package:task_manager/views/login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // =========================================================
    // UTILISATEUR CONNECTÉ
    // =========================================================

    final user = UserSession.currentUser;

    final String name = user != null ? '${user.prenom} ${user.nom}' : 'Utilisateur';

    final String email = user?.email ?? 'Email non disponible';


    return Scaffold(
      backgroundColor: bgColor,

      // =========================================================
      // APP BAR
      // =========================================================

      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,

        title: TextComponent(
          text: 'Mon profil',
          fontSize: 24,
          fw: FontWeight.w800,
          color: Colors.black87,
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Icon(
                Icons.settings_outlined,
                color: Colors.grey.shade700,
                size: 20,
              ),
            ),
          ),
        ],
      ),

      // =========================================================
      // BODY
      // =========================================================

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ),

        child: Column(
          children: [
            h(15),

            // ===================================================
            // PROFIL PRINCIPAL
            // ===================================================

            _profileHeader(
              name: name,
              email: email,
            ),

            h(15),

            // ===================================================
            // STATISTIQUES
            // ===================================================

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    value: '24',
                    label: 'Tâches',
                    icon: Icons.task_alt_rounded,
                    color: primary,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _statCard(
                    value: '18',
                    label: 'Terminées',
                    icon: Icons.check_circle_outline_rounded,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _statCard(
                    value: '75%',
                    label: 'Réussite',
                    icon: Icons.trending_up_rounded,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            h(20),

            // ===================================================
            // INFORMATIONS PERSONNELLES
            // ===================================================

            _sectionTitle(
              title: 'Informations personnelles',
              action: 'Modifier',
            ),

            h(10),

            _infoCard(
              name: name,
              email: email,
            ),

            h(20),

            // ===================================================
            // COMPTE
            // ===================================================

            _sectionTitle(
              title: 'Mon compte',
            ),

            h(10),

            _accountCard(),

            h(20),

            // ===================================================
            // PRÉFÉRENCES
            // ===================================================

            _sectionTitle(
              title: 'Préférences',
            ),

            h(10),

            _preferencesCard(),

            h(20),

            // ===================================================
            // DÉCONNEXION
            // ===================================================

            _logoutButton(context),

            h(30),

            // ===================================================
            // VERSION
            // ===================================================

            Text(
              'Task Manager',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade400,
              ),
            ),

            h(30),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // PROFILE HEADER
  // =============================================================

  Widget _profileHeader({
    required String name,
    required String email,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: Colors.grey.shade200,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        children: [
          // ===================================================
          // AVATAR
          // ===================================================

          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 92,
                height: 92,

                decoration: BoxDecoration(
                  color: primary.withOpacity(0.10),
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: primary.withOpacity(0.15),
                    width: 3,
                  ),
                ),

                child: Icon(
                  Icons.person_rounded,
                  size: 52,
                  color: primary,
                ),
              ),

              Container(
                width: 28,
                height: 28,

                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                ),

                child: const Icon(
                  Icons.camera_alt_outlined,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ===================================================
          // NOM DYNAMIQUE
          // ===================================================

          TextComponent(
            text: name,
            fontSize: 19,
            fw: FontWeight.w800,
            color: Colors.black87,
          ),

          const SizedBox(height: 5),

          // ===================================================
          // EMAIL DYNAMIQUE
          // ===================================================

          TextComponent(
            text: email,
            fontSize: 12,
            color: Colors.grey.shade600,
          ),

          const SizedBox(height: 12),

          // ===================================================
          // ROLE
          // ===================================================

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),

            decoration: BoxDecoration(
              color: primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 14,
                  color: primary,
                ),

                const SizedBox(width: 5),

                Text(
                  'Utilisateur actif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // STAT CARD
  // =============================================================

  Widget _statCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,

            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),

            child: Icon(
              icon,
              size: 17,
              color: color,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // SECTION TITLE
  // =============================================================

  Widget _sectionTitle({
    required String title,
    String? action,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextComponent(
          text: title,
          fontSize: 17,
          fw: FontWeight.w700,
          color: Colors.black87,
        ),

        if (action != null)
          Text(
            action,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primary,
            ),
          ),
      ],
    );
  }

  // =============================================================
  // INFORMATIONS
  // =============================================================

  Widget _infoCard({
    required String name,
    required String email,
  }) {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        children: [
          _infoRow(
            icon: Icons.person_outline_rounded,
            title: 'Nom complet',
            value: name,
          ),

          _divider(),

          _infoRow(
            icon: Icons.email_outlined,
            title: 'Adresse email',
            value: email,
          ),

          _divider(),

          _infoRow(
            icon: Icons.phone_outlined,
            title: 'Téléphone',
            value: 'Non renseigné',
          ),

          _divider(),

          _infoRow(
            icon: Icons.location_on_outlined,
            title: 'Localisation',
            value: 'Non renseignée',
          ),
        ],
      ),
    );
  }

  // =============================================================
  // INFO ROW
  // =============================================================

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),

      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,

            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(
              icon,
              size: 19,
              color: Colors.grey.shade700,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // ACCOUNT
  // =============================================================

  Widget _accountCard() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        children: [
          _menuRow(
            icon: Icons.lock_outline_rounded,
            title: 'Mot de passe',
            subtitle: 'Modifier votre mot de passe',
          ),

          _divider(),

          _menuRow(
            icon: Icons.security_outlined,
            title: 'Sécurité',
            subtitle: 'Paramètres de sécurité',
          ),

          _divider(),

          _menuRow(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Gérer vos notifications',
          ),
        ],
      ),
    );
  }

  // =============================================================
  // PREFERENCES
  // =============================================================

  Widget _preferencesCard() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        children: [
          _menuRow(
            icon: Icons.language_rounded,
            title: 'Langue',
            subtitle: 'Français',
            showArrow: false,
          ),

          _divider(),

          _menuRow(
            icon: Icons.dark_mode_outlined,
            title: 'Mode sombre',
            subtitle: 'Utiliser le thème sombre',
            showSwitch: true,
          ),

          _divider(),

          _menuRow(
            icon: Icons.help_outline_rounded,
            title: 'Aide et support',
            subtitle: 'Besoin d’aide ?',
          ),
        ],
      ),
    );
  }

  // =============================================================
  // MENU ROW
  // =============================================================

  Widget _menuRow({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showArrow = true,
    bool showSwitch = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),

      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,

            decoration: BoxDecoration(
              color: primary.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(
              icon,
              size: 19,
              color: primary,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          if (showSwitch)
            Switch(
              value: false,
              activeColor: primary,
              onChanged: (_) {},
            )
          else if (showArrow)
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade400,
              size: 22,
            ),
        ],
      ),
    );
  }

  // =============================================================
  // LOGOUT BUTTON
  // =============================================================

  Widget _logoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () {
          UserSession.logout();

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginPage(),
            ),
            (route) => false,
          );
        },

        icon: const Icon(
          Icons.logout_rounded,
          color: Colors.red,
        ),

        label: const Text(
          'Se déconnecter',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),

        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: Colors.red.shade200,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // DIVIDER
  // =============================================================

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 0.7,
      indent: 65,
      endIndent: 15,
      color: Colors.grey.shade200,
    );
  }
}
