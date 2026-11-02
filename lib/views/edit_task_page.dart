import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/models/task.dart';
import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/viewmodel/task_viewmodel.dart';

class EditTaskPage extends StatefulWidget {
  final Task task;

  const EditTaskPage({
    super.key,
    required this.task,
  });

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  // ===========================================================
  // CONTRÔLEURS
  // ===========================================================

  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  // ===========================================================
  // VALEURS DU FORMULAIRE
  // ===========================================================

  late String selectedPriority;
  DateTime? startDate;

  // ===========================================================
  // INITIALISATION
  // ===========================================================

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task.title,
    );

    descriptionController = TextEditingController(
      text: widget.task.description,
    );

    selectedPriority = widget.task.priority;
    startDate = widget.task.dueDate;
  }

  // ===========================================================
  // LIBÉRATION DES RESSOURCES
  // ===========================================================

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  // ===========================================================
  // CONSTRUCTION DE LA PAGE
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TaskViewModel>();

    return Scaffold(
      backgroundColor: bgColor,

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
          text: 'Modifier la tâche',
          fontSize: 22,
          fw: FontWeight.w800,
          color: Colors.black87,
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            h(10),

            TextComponent(
              text: 'Modifiez les informations de votre tâche.',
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
                  _fieldLabel(
                    'Nom de la tâche',
                    required: true,
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: titleController,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration(
                      hint: 'Ex : Créer la page de connexion',
                      icon: Icons.task_alt_outlined,
                    ),
                  ),

                  h(18),

                  _fieldLabel(
                    'Description',
                    required: true,
                  ),

                  const SizedBox(height: 7),

                  TextFormField(
                    controller: descriptionController,
                    maxLines: 5,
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
            // ORGANISATION
            // =================================================

            _sectionTitle('Organisation'),

            h(10),

            _formCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Priorité'),

                  const SizedBox(height: 7),

                  _dropdown(
                    value: selectedPriority,
                    items: const [
                      'Faible',
                      'Normale',
                      'Élevée',
                      'Critique',
                    ],
                    icon: Icons.priority_high_rounded,
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        selectedPriority = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            h(20),

            // =================================================
            // PLANIFICATION
            // =================================================

            _sectionTitle('Planification'),

            h(10),

            _formCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Date de début'),

                  const SizedBox(height: 7),

                  _dateField(
                    date: startDate,
                    hint: 'Sélectionner une date',
                    onTap: () async {
                      final date = await _pickDate(
                        context,
                        startDate,
                      );

                      if (date != null && mounted) {
                        setState(() {
                          startDate = date;
                        });
                      }
                    },
                    onClear: startDate == null
                        ? null
                        : () {
                            setState(() {
                              startDate = null;
                            });
                          },
                  ),
                ],
              ),
            ),

            h(25),

            // =================================================
            // AFFICHAGE DES ERREURS
            // =================================================

            if (viewModel.errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.20),
                  ),
                ),

                child: Text(
                  viewModel.errorMessage!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                  ),
                ),
              ),

            // =================================================
            // ENREGISTRER
            // =================================================

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: viewModel.isLoading
                    ? null
                    : _updateTask,

                icon: viewModel.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.save_rounded,
                        size: 19,
                      ),

                label: Text(
                  viewModel.isLoading
                      ? 'Modification...'
                      : 'Enregistrer les modifications',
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
            // ANNULER
            // =================================================

            SizedBox(
              width: double.infinity,
              height: 48,

              child: TextButton(
                onPressed: () {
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
    );
  }

  // =============================================================
  // MODIFIER LA TÂCHE
  // =============================================================

  Future<void> _updateTask() async {
    final viewModel = context.read<TaskViewModel>();

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    // ===========================================================
    // VALIDATION
    // ===========================================================

    if (title.isEmpty) {
      _showMessage('Le titre est obligatoire.');
      return;
    }

    if (description.isEmpty) {
      _showMessage('La description est obligatoire.');
      return;
    }

    // ===========================================================
    // CONSTRUCTION DE LA TÂCHE MODIFIÉE
    // ===========================================================

    final updatedTask = Task(
      id: widget.task.id,
      title: title,
      description: description,
      priority: selectedPriority,
      color: selectedPriority == 'Haute'
          ? 'red'
          : selectedPriority == 'Normale'
              ? 'orange'
              : 'green',
      dueDate: startDate,
    );

    // ===========================================================
    // MISE À JOUR
    // ===========================================================

    final success = await viewModel.updateTask(updatedTask);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tâche modifiée avec succès.'),
            backgroundColor: Colors.green,
          ),
        );

      Navigator.pop(context, true);
    } else {
      _showMessage(
        viewModel.errorMessage ??
            'Impossible de modifier la tâche.',
      );
    }
  }

  // =============================================================
  // MESSAGE
  // =============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
  }

  // =============================================================
  // TITRE DE SECTION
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
  // CARTE DE FORMULAIRE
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
  // LIBELLÉ DU CHAMP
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
  // DÉCORATION DES CHAMPS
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
    );
  }

  // =============================================================
  // LISTE DÉROULANTE
  // =============================================================

  Widget _dropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    final validValue = items.contains(value)
        ? value
        : items.first;

    return DropdownButtonFormField<String>(
      initialValue: validValue,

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
  // CHAMP DE DATE
  // =============================================================

  Widget _dateField({
    required DateTime? date,
    required String hint,
    required VoidCallback onTap,
    VoidCallback? onClear,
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
                date == null
                    ? hint
                    : _formatDate(date),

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

            if (onClear != null)
              IconButton(
                onPressed: onClear,
                tooltip: 'Effacer la date',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Colors.red,
                ),
              )
            else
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
  // SÉLECTEUR DE DATE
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
  // FORMAT DE DATE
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