import 'dart:io';

import 'package:flutter/material.dart';

import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/views/login_page.dart';
import 'package:task_manager/viewmodel/user_viewmodel.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final UserViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = UserViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadProfile();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // ===========================================================
  // MODIFIER LA PHOTO DE PROFIL
  // ===========================================================

  Future<void> _changeProfilePhoto() async {
    await _viewModel.pickProfilePhoto();

    if (!mounted) return;

    final image = _viewModel.selectedImage;

    if (image == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Modifier la photo de profil',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.file(
                  image,
                  width: 140,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Voulez-vous utiliser cette image comme photo de profil ?',
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.grey),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),

              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirm != true) {
      _viewModel.cancelPhotoSelection();
      return;
    }

    final success = await _viewModel.updateProfilePhoto();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Photo de profil modifiée avec succès !'
              : _viewModel.profileError ??
                  'Impossible de modifier la photo.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // ===========================================================
  // MODIFIER LE PROFIL
  // ===========================================================

  Future<void> _showEditProfileDialog() async {
    if (_viewModel.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucun utilisateur connecté.'),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    _viewModel.initializeProfile(_viewModel.currentUser!);

    await showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AnimatedBuilder(
          animation: _viewModel,

          builder: (context, child) {
            return AlertDialog(
              backgroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              title: const Text(
                'Modifier mon profil',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    _editField(
                      controller: _viewModel.prenomController,
                      label: 'Prénom',
                      icon: Icons.person_outline,
                    ),

                    const SizedBox(height: 15),

                    _editField(
                      controller: _viewModel.nomController,
                      label: 'Nom',
                      icon: Icons.person,
                    ),

                    const SizedBox(height: 15),

                    _editField(
                      controller: _viewModel.usernameController,
                      label: 'Nom utilisateur',
                      icon: Icons.alternate_email,
                      enabled: false,
                    ),

                    const SizedBox(height: 15),

                    _editField(
                      controller: _viewModel.emailController,
                      label: 'Adresse email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    if (_viewModel.profileError != null) ...[
                      const SizedBox(height: 15),

                      Text(
                        _viewModel.profileError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: _viewModel.isUpdatingProfile
                      ? null
                      : () {
                          _viewModel.cancelProfileUpdate();
                          Navigator.pop(dialogContext);
                        },

                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                ElevatedButton(
                  onPressed: _viewModel.isUpdatingProfile
                      ? null
                      : () async {
                          final success =
                              await _viewModel.updateProfile();

                          if (!mounted ||
                              !dialogContext.mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Profil modifié avec succès !',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  child: _viewModel.isUpdatingProfile
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===========================================================
  // CHAMP DE MODIFICATION
  // ===========================================================

  Widget _editField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,

      enabled: enabled && !_viewModel.isUpdatingProfile,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(
          icon,
          color: primary,
        ),

        filled: true,
        fillColor: Colors.grey.shade50,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,

      builder: (context, child) {
        final user = _viewModel.currentUser;

        final name = user != null
            ? '${user.prenom} ${user.nom}'
            : 'Utilisateur';

        final email = user?.email ?? 'Email non disponible';

        final username = user?.username ?? 'Non disponible';

        return Scaffold(
          backgroundColor: bgColor,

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

          body: _buildBody(
            name: name,
            email: email,
            username: username,
            userExists: user != null,
          ),
        );
      },
    );
  }

  // ===========================================================
  // BODY PRINCIPAL
  // ===========================================================

  Widget _buildBody({
    required String name,
    required String email,
    required String username,
    required bool userExists,
  }) {
    if (_viewModel.isProfileLoading && !userExists) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_viewModel.profileError != null && !userExists) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 55,
              ),

              const SizedBox(height: 15),

              Text(
                _viewModel.profileError!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              ElevatedButton.icon(
                onPressed: () {
                  _viewModel.loadProfile();
                },

                icon: const Icon(Icons.refresh),

                label: const Text('Réessayer'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),

      child: Column(
        children: [
          h(15),

          _profileHeader(
            name: name,
            email: email,
          ),

          h(15),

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

          _sectionTitle(
            title: 'Informations personnelles',
            action: 'Modifier',
            onTap: _showEditProfileDialog,
          ),

          h(10),

          _infoCard(
            name: name,
            email: email,
            username: username,
          ),

          h(20),

          _sectionTitle(title: 'Mon compte'),

          h(10),

          _accountCard(),

          h(20),

          _sectionTitle(title: 'Préférences'),

          h(10),

          _preferencesCard(),

          h(20),

          _logoutButton(),

          h(30),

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
    );
  }

  // ===========================================================
  // PROFILE HEADER AVEC PHOTO
  // ===========================================================

  Widget _profileHeader({
    required String name,
    required String email,
  }) {
    final selectedImage = _viewModel.selectedImage;
    final photoUrl = _viewModel.profileImageUrl;

    ImageProvider? imageProvider;

    if (selectedImage != null) {
      imageProvider = FileImage(selectedImage);
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      imageProvider = NetworkImage(photoUrl);
    }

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
          Stack(
            alignment: Alignment.bottomRight,

            children: [
              Container(
                width: 100,
                height: 100,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: primary.withOpacity(0.2),
                    width: 3,
                  ),
                ),

                child: ClipOval(
                  child: imageProvider != null
                      ? Image(
                          key: ValueKey(
                            selectedImage?.path ?? photoUrl,
                          ),

                          image: imageProvider,

                          width: 100,
                          height: 100,

                          fit: BoxFit.cover,

                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return Container(
                              color: primary.withOpacity(0.10),

                              child: Icon(
                                Icons.person,
                                size: 55,
                                color: primary,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: primary.withOpacity(0.10),

                          child: Icon(
                            Icons.person_rounded,
                            size: 55,
                            color: primary,
                          ),
                        ),
                ),
              ),

              // BOUTON PHOTO

              GestureDetector(
                onTap: _viewModel.isUploadingPhoto
                    ? null
                    : _changeProfilePhoto,

                child: Container(
                  width: 32,
                  height: 32,

                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,

                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                  ),

                  child: _viewModel.isUploadingPhoto
                      ? const Padding(
                          padding: EdgeInsets.all(6),

                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.camera_alt_outlined,
                          size: 15,
                          color: Colors.white,
                        ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          TextComponent(
            text: name,
            fontSize: 19,
            fw: FontWeight.w800,
            color: Colors.black87,
          ),

          const SizedBox(height: 5),

          TextComponent(
            text: email,
            fontSize: 12,
            color: Colors.grey.shade600,
          ),

          const SizedBox(height: 12),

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

  // ===========================================================
  // STAT CARD
  // ===========================================================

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

  // ===========================================================
  // SECTION TITLE
  // ===========================================================

  Widget _sectionTitle({
    required String title,
    String? action,
    VoidCallback? onTap,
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
          GestureDetector(
            onTap: onTap,

            child: Text(
              action,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
          ),
      ],
    );
  }

  // ===========================================================
  // INFORMATIONS PERSONNELLES
  // ===========================================================

  Widget _infoCard({
    required String name,
    required String email,
    required String username,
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
            icon: Icons.alternate_email,
            title: 'Nom utilisateur',
            value: username,
          ),

          _divider(),

          _infoRow(
            icon: Icons.email_outlined,
            title: 'Adresse email',
            value: email,
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // INFO ROW
  // ===========================================================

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

  // ===========================================================
  // ACCOUNT
  // ===========================================================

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

  // ===========================================================
  // PREFERENCES
  // ===========================================================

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

  // ===========================================================
  // MENU ROW
  // ===========================================================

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

  // ===========================================================
  // DÉCONNEXION
  // ===========================================================

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,

      child: OutlinedButton.icon(
        onPressed: () async {
          await _viewModel.logout();

          if (!mounted) return;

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

  // ===========================================================
  // DIVIDER
  // ===========================================================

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
