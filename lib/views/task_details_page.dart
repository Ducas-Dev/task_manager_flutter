import 'package:flutter/material.dart';

import 'package:task_manager/models/task.dart';
import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/text_component.dart';

class TaskDetailsPage extends StatelessWidget {
  final Task task;

  const TaskDetailsPage({
    super.key,
    required this.task,
  });

  // =============================================================
  // COULEUR DE PRIORITÉ
  // =============================================================

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Faible':
        return Colors.green;

      case 'Normale':
        return Colors.blue;

      case 'Élevée':
        return Colors.orange;

      case 'Critique':
        return Colors.red;

      default:
        return Colors.blue;
    }
  }

  // =============================================================
  // FORMAT DATE
  // =============================================================

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Non définie';
    }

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

  // =============================================================
  // BUILD
  // =============================================================

  @override
  Widget build(BuildContext context) {
    final Color priorityColor =
        _getPriorityColor(task.priority);

    return Scaffold(
      backgroundColor: bgColor,

      // =========================================================
      // APP BAR
      // =========================================================

      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,

        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.black87,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const TextComponent(
          text: 'Détails de la tâche',
          fontSize: 20,
          fw: FontWeight.w700,
          color: Colors.black87,
        ),
      ),

      // =========================================================
      // BODY
      // =========================================================

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ===================================================
            // INFORMATIONS PRINCIPALES
            // ===================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.025),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // TITRE

                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // DESCRIPTION

                  Text(
                    task.description.isEmpty
                        ? 'Aucune description disponible.'
                        : task.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PRIORITÉ

                  _badge(
                    task.priority,
                    priorityColor,
                    Icons.flag_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===================================================
            // INFORMATIONS DE LA TÂCHE
            // ===================================================

            _sectionCard(
              title: 'Informations générales',
              icon: Icons.info_outline_rounded,

              child: Column(
                children: [
                  // IDENTIFIANT

                  _infoRow(
                    icon: Icons.tag_rounded,
                    label: 'Identifiant',
                    value: task.id?.toString() ??
                        'Non disponible',
                  ),

                  const Divider(height: 24),

                  // TITRE

                  _infoRow(
                    icon: Icons.task_alt_rounded,
                    label: 'Nom de la tâche',
                    value: task.title,
                  ),

                  const Divider(height: 24),

                  // PRIORITÉ

                  _infoRow(
                    icon: Icons.flag_outlined,
                    label: 'Priorité',
                    value: task.priority,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===================================================
            // PLANIFICATION
            // ===================================================

            _sectionCard(
              title: 'Planification',
              icon: Icons.calendar_month_outlined,

              child: Column(
                children: [
                  // DATE DE DÉBUT

                  _infoRow(
                    icon: Icons.play_circle_outline_rounded,
                    label: 'Date de début',
                    value: _formatDate(task.dueDate),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===================================================
            // DESCRIPTION DÉTAILLÉE
            // ===================================================

            _sectionCard(
              title: 'Description',
              icon: Icons.notes_rounded,

              child: SizedBox(
                width: double.infinity,

                child: Text(
                  task.description.isEmpty
                      ? 'Aucune description disponible.'
                      : task.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // CARTE DE SECTION
  // =============================================================

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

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

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: primary,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }

  // =============================================================
  // LIGNE D'INFORMATION
  // =============================================================

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Container(
          width: 36,
          height: 36,

          decoration: BoxDecoration(
            color: primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),

          child: Icon(
            icon,
            size: 18,
            color: primary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),

              const SizedBox(height: 4),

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
    );
  }

  // =============================================================
  // BADGE
  // =============================================================

  Widget _badge(
    String text,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 13,
            color: color,
          ),

          const SizedBox(width: 6),

          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}