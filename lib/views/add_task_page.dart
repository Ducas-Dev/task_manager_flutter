import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/viewmodel/task_viewmodel.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  // ===========================================================
  // FORM KEY
  // ===========================================================

  final _formKey = GlobalKey<FormState>();

  // ===========================================================
  // CONTROLLERS
  // ===========================================================

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  // ===========================================================
  // DISPOSE
  // ===========================================================

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TaskViewModel>();

    return Scaffold(
      backgroundColor: bgColor,

      // =======================================================
      // APP BAR
      // =======================================================

      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: Colors.black87,
          ),
        ),
        title: TextComponent(
          text: 'Nouvelle tâche',
          fontSize: 22,
          fw: FontWeight.w800,
          color: Colors.black87,
        ),
      ),

      // =======================================================
      // BODY
      // =======================================================

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              h(10),

              // =================================================
              // INTRODUCTION
              // =================================================

              TextComponent(
                text: 'Ajoutez une nouvelle tâche à votre liste.',
                fontSize: 13,
                color: Colors.grey.shade600,
              ),

              h(20),

              // =================================================
              // INFORMATIONS GÉNÉRALES
              // =================================================

              _sectionTitle('Informations générales'),

              h(10),

              _formCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITRE

                    _fieldLabel(
                      'Nom de la tâche',
                      required: true,
                    ),

                    const SizedBox(height: 7),

                    TextFormField(
                      controller: titleController,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Le nom de la tâche est obligatoire';
                        }

                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: 'Ex : Créer la page de connexion',
                        icon: Icons.task_alt_outlined,
                      ),
                    ),

                    h(18),

                    // DESCRIPTION

                    _fieldLabel(
                      'Description',
                      required: true,
                    ),

                    const SizedBox(height: 7),

                    TextFormField(
                      controller: descriptionController,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'La description est obligatoire';
                        }

                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: 'Décrivez la tâche à réaliser...',
                        icon: Icons.notes_outlined,
                      ),
                    ),
                  ],
                ),
              ),

              h(20),

              // =================================================
              // PRIORITÉ
              // =================================================

              _sectionTitle('Priorité'),

              h(10),

              _formCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel(
                      'Niveau de priorité',
                      required: true,
                    ),

                    const SizedBox(height: 7),

                    _dropdown(
                      value: viewModel.priority,
                      items: const [
                        'Faible',
                        'Normale',
                        'Élevée',
                        'Critique',
                      ],
                      icon: Icons.priority_high_rounded,
                      onChanged: (value) {
                        if (value != null) {
                          viewModel.setPriority(value);
                        }
                      },
                    ),
                  ],
                ),
              ),

              h(20),

              // =================================================
              // DATE D'ÉCHÉANCE
              // =================================================

              _sectionTitle('Planification'),

              h(10),

              _formCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Date d’échéance'),

                    const SizedBox(height: 7),

                    _dateField(
                      date: viewModel.dueDate,
                      hint: 'Choisir une date d’échéance',
                      onTap: () async {
                        final date = await _pickDate(
                          context,
                          viewModel.dueDate,
                        );

                        if (!mounted || date == null) {
                          return;
                        }

                        viewModel.setDueDate(date);
                      },
                    ),

                    if (viewModel.dueDate != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            viewModel.setDueDate(null);
                          },
                          icon: const Icon(
                            Icons.close,
                            size: 16,
                          ),
                          label: const Text(
                            'Supprimer la date',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              h(25),

              // =================================================
              // BOUTON AJOUTER
              // =================================================

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: viewModel.isLoading
                      ? null
                      : _submitForm,
                  icon: viewModel.isLoading
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.add_task_rounded,
                          size: 19,
                        ),
                  label: Text(
                    viewModel.isLoading
                        ? 'Enregistrement...'
                        : 'Ajouter la tâche',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        primary.withOpacity(0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // =================================================
              // BOUTON ANNULER
              // =================================================

              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Annuler',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              h(25),
            ],
          ),
        ),
      ),
    );
  }

  // =============================================================
  // SUBMIT FORM
  // =============================================================

  Future<void> _submitForm() async {
    final viewModel = context.read<TaskViewModel>();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await viewModel.addTask(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche ajoutée avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      viewModel.resetForm();

      titleController.clear();
      descriptionController.clear();

      Navigator.pop(context);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          viewModel.errorMessage ?? 'Une erreur est survenue',
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  // =============================================================
  // SECTION TITLE
  // =============================================================

  Widget _sectionTitle(String title) {
    return TextComponent(
      text: title,
      fontSize: 17,
      fw: FontWeight.w700,
      color: Colors.black87,
    );
  }

  // =============================================================
  // FORM CARD
  // =============================================================

  Widget _formCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // =============================================================
  // LABEL
  // =============================================================

  Widget _fieldLabel(
    String text, {
    bool required = false,
  }) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  // =============================================================
  // INPUT DECORATION
  // =============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12,
        color: Colors.grey.shade400,
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: Colors.grey.shade500,
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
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
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.3,
        ),
      ),
    );
  }

  // =============================================================
  // DROPDOWN
  // =============================================================

  Widget _dropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: items.contains(value) ? value : items.first,
      decoration: _inputDecoration(
        hint: '',
        icon: icon,
      ),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: Colors.grey.shade600,
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // =============================================================
  // DATE FIELD
  // =============================================================

  Widget _dateField({
    required DateTime? date,
    required String hint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Colors.grey.shade500,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                date == null ? hint : _formatDate(date),
                style: TextStyle(
                  fontSize: 12,
                  color: date == null
                      ? Colors.grey.shade400
                      : Colors.black87,
                  fontWeight: date == null
                      ? FontWeight.normal
                      : FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // DATE PICKER
  // =============================================================

  Future<DateTime?> _pickDate(
    BuildContext context,
    DateTime? currentDate,
  ) {
    final now = DateTime.now();

    return showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primary,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // =============================================================
  // FORMAT DATE
  // =============================================================

  String _formatDate(DateTime date) {
    const months = [
      'Jan.',
      'Fév.',
      'Mars',
      'Avr.',
      'Mai',
      'Juin',
      'Juil.',
      'Août',
      'Sept.',
      'Oct.',
      'Nov.',
      'Déc.',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
