import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _username;
  bool _initialized = false;

  final Color bg = const Color(0xFF5F216C);
  final Color surface = const Color(0xFF6B2A7A);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _username = ModalRoute.of(context)!.settings.arguments as String;
      context.read<TaskProvider>().loadTasks();
      _initialized = true;
    }
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Supprimer la tâche ?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Cette action est irréversible.',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<TaskProvider>().deleteTask(id);
            },
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Se déconnecter ?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Vous serez redirigé vers l\'écran de connexion.',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                    (route) => false,
              );
            },
            child: const Text('Se déconnecter',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            _buildStatsRow(),
            _buildFilterTabs(),
            Expanded(child: _buildTaskList()),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  // ── APP BAR ──
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, $_username 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Voici vos tâches du jour',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/weather',
                  arguments: _username,
                ),
                child: _iconBtn(Icons.wb_sunny_rounded, const Color(0xFFF59E0B)),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _confirmLogout(context),
                child: _iconBtn(Icons.logout_rounded, Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    );
  }

  // ── STATS ──
  Widget _buildStatsRow() {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Row(
          children: [
            _statCard('Total', provider.totalTasks,
                const Color(0xFFB388FF), Icons.list_alt),
            const SizedBox(width: 10),
            _statCard('En cours', provider.pendingTasks,
                const Color(0xFFFFC107), Icons.pending_actions),
            const SizedBox(width: 10),
            _statCard('Terminées', provider.doneTasks,
                const Color(0xFF69F0AE), Icons.check_circle),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label,
                style: TextStyle(color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  // ── FILTERS ──
  Widget _buildFilterTabs() {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Row(
          children: [
            _filterChip('Toutes', 'all', provider),
            const SizedBox(width: 8),
            _filterChip('En cours', 'pending', provider),
            const SizedBox(width: 8),
            _filterChip('Terminées', 'done', provider),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value, TaskProvider provider) {
    final isActive = provider.filter == value;
    return GestureDetector(
      onTap: () => provider.setFilter(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFD46BFF) : surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // ── LIST ──
  Widget _buildTaskList() {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.tasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_rounded,
                  size: 64,
                  color: Colors.white.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucune tâche',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Appuyez sur + pour en créer une',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
          itemCount: provider.tasks.length,
          itemBuilder: (context, index) {
            final task = provider.tasks[index];
            return TaskCard(
              task: task,
              onTap: () => Navigator.pushNamed(
                context,
                '/task-details',
                arguments: task,
              ),
              onDelete: () => _confirmDelete(context, task.id!),
              onToggle: (val) =>
                  provider.toggleDone(task.id!, val ?? false),
            );
          },
        );
      },
    );
  }

  // ── FAB ──
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: const Color(0xFFD46BFF),
      onPressed: () async {
        await Navigator.pushNamed(context, '/add-task');
        if (context.mounted) {
          context.read<TaskProvider>().loadTasks();
        }
      },
      child: const Icon(Icons.add),
    );
  }
}