import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:task_manager/models/task.dart';
import 'package:task_manager/utils/colors.dart';
import 'package:task_manager/utils/space.dart';
import 'package:task_manager/utils/text_component.dart';
import 'package:task_manager/views/add_task_page.dart';
import 'package:task_manager/views/edit_task_page.dart';
import 'package:task_manager/views/profil_page.dart';
import 'package:task_manager/views/task_details_page.dart';
import 'package:task_manager/viewmodel/task_viewmodel.dart';

class ListTaskPage extends StatefulWidget {
  const ListTaskPage({super.key});

  @override
  State<ListTaskPage> createState() => _ListTaskPageState();
}

class _ListTaskPageState extends State<ListTaskPage> {
  // =============================================================
  // VARIABLES RECHERCHE / FILTRE
  // =============================================================

  final TextEditingController _searchController =
      TextEditingController();

  String _selectedFilter = 'Toutes';

  // =============================================================
  // INITIALISATION
  // =============================================================

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TaskViewModel>().loadTasks();
    });
  }

  void _onSearchChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =============================================================
  // DISPOSE
  // =============================================================

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();

    super.dispose();
  }

  // =============================================================
  // BUILD
  // =============================================================

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TaskViewModel>();

    final filteredTasks = _getFilteredTasks(viewModel.tasks);

    return Scaffold(
      backgroundColor: bgColor,

      // =========================================================
      // APP BAR
      // =========================================================

      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextComponent(
              text: 'Mes tâches',
              fontSize: 24,
              fw: FontWeight.w800,
              color: Colors.black87,
            ),

            const SizedBox(height: 3),

            TextComponent(
              text: 'Organisez votre travail efficacement',
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ],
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
              child: IconButton(
                tooltip: 'Mon profil',
                icon: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.black87,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),

      // =========================================================
      // BODY
      // =========================================================

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            h(15),

            // ===================================================
            // STATISTIQUES
            // ===================================================

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.task_alt_rounded,
                    value: viewModel.tasks.length.toString(),
                    label: 'Total',
                    color: primary,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _statCard(
                    icon: Icons.flag_outlined,
                    value: viewModel.tasks
                        .where(
                          (task) => task.priority == 'Critique',
                        )
                        .length
                        .toString(),
                    label: 'Critiques',
                    color: Colors.red,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _statCard(
                    icon: Icons.calendar_today_outlined,
                    value: viewModel.tasks
                        .where(
                          (task) => task.dueDate != null,
                        )
                        .length
                        .toString(),
                    label: 'Planifiées',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            h(20),

            // ===================================================
            // RECHERCHE
            // ===================================================

            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Rechercher une tâche...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade500,
                  ),

                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Effacer la recherche',
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.grey.shade500,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : Icon(
                          Icons.tune_rounded,
                          color: primary,
                        ),

                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
              ),
            ),

            h(15),

            // ===================================================
            // FILTRES PAR PRIORITÉ
            // ===================================================

            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _filterChip('Toutes'),
                  _filterChip('Faible'),
                  _filterChip('Normale'),
                  _filterChip('Élevée'),
                  _filterChip('Critique'),
                ],
              ),
            ),

            h(18),

            // ===================================================
            // TITRE DE SECTION
            // ===================================================

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextComponent(
                    text: _selectedFilter == 'Toutes'
                        ? 'Toutes les tâches'
                        : 'Priorité : $_selectedFilter',
                    fontSize: 17,
                    fw: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(width: 8),

                TextComponent(
                  text:
                      '${filteredTasks.length} tâche${filteredTasks.length > 1 ? 's' : ''}',
                  fontSize: 12,
                  fw: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ],
            ),

            h(12),

            // ===================================================
            // LISTE DES TÂCHES
            // ===================================================

            Expanded(
              child: _buildTaskList(
                viewModel,
                filteredTasks,
              ),
            ),
          ],
        ),
      ),

      // =========================================================
      // BOUTON AJOUTER
      // =========================================================

      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        elevation: 4,
        tooltip: 'Ajouter une tâche',

        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTaskPage(),
            ),
          );

          if (!mounted) return;

          await context.read<TaskViewModel>().loadTasks();
        },

        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
        ),
      ),
    );
  }

  // =============================================================
  // FILTRER LES TÂCHES
  // =============================================================

  List<Task> _getFilteredTasks(List<Task> tasks) {
    final search = _searchController.text.trim().toLowerCase();

    return tasks.where((task) {
      final matchesSearch = search.isEmpty ||
          task.title.toLowerCase().contains(search) ||
          task.description.toLowerCase().contains(search);

      if (!matchesSearch) {
        return false;
      }

      if (_selectedFilter == 'Toutes') {
        return true;
      }

      return task.priority == _selectedFilter;
    }).toList();
  }

  // =============================================================
  // CONSTRUIRE LA LISTE
  // =============================================================

  Widget _buildTaskList(
    TaskViewModel viewModel,
    List<Task> filteredTasks,
  ) {
    if (viewModel.isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: primary,
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 45,
                color: Colors.red,
              ),

              const SizedBox(height: 12),

              Text(
                'Une erreur est survenue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: () {
                  context.read<TaskViewModel>().loadTasks();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    // ===========================================================
    // AUCUNE TÂCHE
    // ===========================================================

    if (filteredTasks.isEmpty) {
      final bool hasSearch = _searchController.text.isNotEmpty;

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasSearch
                    ? Icons.search_off_rounded
                    : Icons.task_outlined,
                size: 55,
                color: Colors.grey.shade300,
              ),

              const SizedBox(height: 12),

              Text(
                hasSearch
                    ? 'Aucune tâche trouvée'
                    : 'Aucune tâche',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                hasSearch
                    ? 'Essayez avec un autre mot-clé.'
                    : _selectedFilter == 'Toutes'
                        ? 'Ajoutez votre première tâche.'
                        : 'Aucune tâche avec cette priorité.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),

              if (hasSearch) ...[
                const SizedBox(height: 15),

                TextButton(
                  onPressed: () {
                    _searchController.clear();
                  },
                  child: const Text('Effacer la recherche'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: filteredTasks.length,

      itemBuilder: (context, index) {
        final task = filteredTasks[index];

        return _taskCard(
          task: task,
          title: task.title,
          description: task.description,
          priority: task.priority,
          startDate: _formatTaskDate(task.dueDate),
          priorityColor: _getPriorityColor(task.priority),
        );
      },
    );
  }

  // =============================================================
  // DÉTAILS DE LA TÂCHE
  // =============================================================

  void _showTaskDetails(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsPage(
          task: task,
        ),
      ),
    );
  }

  // =============================================================
  // MODIFIER UNE TÂCHE
  // =============================================================

  Future<void> _editTask(Task task) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskPage(
          task: task,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await context.read<TaskViewModel>().loadTasks();
    }
  }

  // =============================================================
  // SUPPRIMER UNE TÂCHE
  // =============================================================

  Future<void> _deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer la tâche'),

          content: Text(
            'Voulez-vous vraiment supprimer "${task.title}" ?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    if (task.id == null) {
      _showMessage(
        'Impossible de supprimer cette tâche : identifiant absent.',
        isError: true,
      );
      return;
    }

    final viewModel = context.read<TaskViewModel>();

    final success = await viewModel.deleteTask(task.id!);

    if (!mounted) return;

    if (success) {
      _showMessage('Tâche supprimée.');
    } else {
      _showMessage(
        viewModel.errorMessage ??
            'Impossible de supprimer la tâche.',
        isError: true,
      );
    }
  }

  // =============================================================
  // AFFICHER UN MESSAGE
  // =============================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
  }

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
  // FORMATTER LA DATE
  // =============================================================

  String _formatTaskDate(DateTime? date) {
    if (date == null) {
      return '--';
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
  // CARTE STATISTIQUE
  // =============================================================

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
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
              size: 18,
              color: color,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // FILTRE
  // =============================================================

  Widget _filterChip(String text) {
    final bool selected = _selectedFilter == text;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = text;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 17),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? primary : Colors.grey.shade200,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  // =============================================================
  // CARTE D'UNE TÂCHE
  // =============================================================

  Widget _taskCard({
    required Task task,
    required String title,
    required String description,
    required String priority,
    required String startDate,
    required Color priorityColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),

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
          // =====================================================
          // TITRE ET DESCRIPTION
          // =====================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 42,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              IconButton(
                tooltip: 'Voir les détails',
                onPressed: () => _showTaskDetails(task),
                icon: Icon(
                  Icons.visibility_outlined,
                  color: primary,
                  size: 21,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // =====================================================
          // PRIORITÉ
          // =====================================================

          _priorityBadge(
            priority,
            priorityColor,
          ),

          const SizedBox(height: 16),

          // =====================================================
          // DATE DE DÉBUT ET ACTIONS
          // =====================================================

          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.grey.shade500,
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  startDate == '--'
                      ? 'Date de début non définie'
                      : 'Début : $startDate',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),

              // MODIFIER
              InkWell(
                onTap: () => _editTask(task),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: primary,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // SUPPRIMER
              InkWell(
                onTap: () => _deleteTask(task),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 17,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =============================================================
  // BADGE PRIORITÉ
  // =============================================================

  Widget _priorityBadge(
    String priority,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 12,
            color: color,
          ),

          const SizedBox(width: 5),

          Text(
            priority,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}