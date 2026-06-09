import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key});

  final Color bg = const Color(0xFF5F216C);
  final Color surface = const Color(0xFF6B2A7A);

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':   return const Color(0xFFEF4444);
      case 'medium': return const Color(0xFFF59E0B);
      default:       return const Color(0xFF10B981);
    }
  }

  String _priorityLabel(String priority) {
    switch (priority) {
      case 'high':   return 'Haute';
      case 'medium': return 'Moyenne';
      default:       return 'Basse';
    }
  }

  IconData _priorityIcon(String priority) {
    switch (priority) {
      case 'high':   return Icons.keyboard_double_arrow_up_rounded;
      case 'medium': return Icons.drag_handle_rounded;
      default:       return Icons.keyboard_double_arrow_down_rounded;
    }
  }

  void _confirmDelete(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Supprimer la tâche ?',
            style: TextStyle(color: Colors.white)),
        content: Text('Cette action est irréversible.',
            style: TextStyle(color: Colors.white.withOpacity(0.6))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<TaskProvider>().deleteTask(task.id!);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _openFullImage(BuildContext context, String imagePath) {
    final isUrl = imagePath.startsWith('http');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: isUrl
                  ? Image.network(imagePath)
                  : Image.file(File(imagePath)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = ModalRoute.of(context)!.settings.arguments as Task;
    final priorityColor = _priorityColor(task.priority);

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, task, priorityColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(task),
                  const SizedBox(height: 20),
                  _buildInfoCard(task, priorityColor),
                  const SizedBox(height: 16),
                  _buildDescriptionCard(task),
                  if (task.imagePath != null) ...[
                    const SizedBox(height: 16),
                    _buildImageCard(context, task),
                  ],
                  const SizedBox(height: 24),
                  _buildActionButtons(context, task),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SliverAppBar ──
  Widget _buildSliverAppBar(
      BuildContext context, Task task, Color priorityColor) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: bg,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded,
              color: Colors.redAccent),
          onPressed: () => _confirmDelete(context, task),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                priorityColor.withOpacity(0.4),
                bg,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
              child: Text(
                task.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Badge statut ──
  Widget _buildStatusBadge(Task task) {
    final isDone = task.isDone;
    final color = isDone
        ? const Color(0xFF69F0AE)
        : const Color(0xFFFFC107);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone
                ? Icons.check_circle_rounded
                : Icons.pending_actions_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            isDone ? 'Terminée' : 'En cours',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Carte infos ──
  Widget _buildInfoCard(Task task, Color priorityColor) {
    String formattedDate = task.dueDate;
    try {
      final parsed = DateTime.parse(task.dueDate);
      formattedDate =
          DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(parsed);
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _infoRow(
            icon: _priorityIcon(task.priority),
            iconColor: priorityColor,
            label: 'Priorité',
            value: _priorityLabel(task.priority),
            valueColor: priorityColor,
          ),
          _divider(),
          _infoRow(
            icon: Icons.calendar_today_rounded,
            iconColor: const Color(0xFFD46BFF),
            label: 'Échéance',
            value: formattedDate,
          ),
          if (task.imagePath != null) ...[
            _divider(),
            _infoRow(
              icon: Icons.image_outlined,
              iconColor: const Color(0xFFB388FF),
              label: 'Image',
              value: task.imagePath!.startsWith('http')
                  ? 'Unsplash'
                  : 'Locale',
              valueColor: const Color(0xFFB388FF),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 13)),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      Divider(color: Colors.white.withOpacity(0.1), height: 1);

  // ── Carte description ──
  Widget _buildDescriptionCard(Task task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFD46BFF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.notes_rounded,
                    color: Color(0xFFD46BFF), size: 18),
              ),
              const SizedBox(width: 12),
              const Text('Description',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            task.description.isEmpty
                ? 'Aucune description ajoutée.'
                : task.description,
            style: TextStyle(
              color: task.description.isEmpty
                  ? Colors.white24
                  : Colors.white.withOpacity(0.75),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── Carte image ──
  Widget _buildImageCard(BuildContext context, Task task) {
    final isUrl = task.imagePath!.startsWith('http');

    final imageWidget = isUrl
        ? Image.network(
      task.imagePath!,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 200,
          color: surface,
          child: const Center(
            child: CircularProgressIndicator(
                color: Color(0xFFD46BFF)),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        height: 200,
        color: surface,
        child: const Center(
          child: Icon(Icons.broken_image_outlined,
              color: Colors.white24, size: 48),
        ),
      ),
    )
        : Image.file(
      File(task.imagePath!),
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: 200,
        color: surface,
        child: const Center(
          child: Icon(Icons.broken_image_outlined,
              color: Colors.white24, size: 48),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB388FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.image_outlined,
                      color: Color(0xFFB388FF), size: 18),
                ),
                const SizedBox(width: 12),
                const Text('Image associée',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _openFullImage(context, task.imagePath!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB388FF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isUrl
                              ? Icons.open_in_new_rounded
                              : Icons.fullscreen_rounded,
                          color: const Color(0xFFB388FF),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isUrl ? 'Unsplash' : 'Plein écran',
                          style: const TextStyle(
                              color: Color(0xFFB388FF), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _openFullImage(context, task.imagePath!),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: imageWidget,
            ),
          ),
        ],
      ),
    );
  }

  // ── Boutons d'action ──
  Widget _buildActionButtons(BuildContext context, Task task) {
    return Row(
      children: [
        // ── Modifier ──
        Expanded(
          child: _actionButton(
            label: 'Modifier',
            icon: Icons.edit_rounded,
            color: const Color(0xFFD46BFF),
            onTap: () async {
              await Navigator.pushNamed(
                context,
                '/add-task',
                arguments: task,
              );
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(width: 12),
        // ── Terminer / Réouvrir ──
        Expanded(
          child: _actionButton(
            label: task.isDone ? 'Réouvrir' : 'Terminer',
            icon: task.isDone
                ? Icons.restart_alt_rounded
                : Icons.check_circle_outline_rounded,
            color: task.isDone
                ? const Color(0xFFFFC107)
                : const Color(0xFF69F0AE),
            onTap: () async {
              await context
                  .read<TaskProvider>()
                  .toggleDone(task.id!, !task.isDone);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}