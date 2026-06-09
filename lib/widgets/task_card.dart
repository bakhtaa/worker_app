import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<bool?> onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
    required this.onToggle,
  });

  Color _priorityColor() {
    switch (task.priority) {
      case 'high':   return const Color(0xFFEF4444);
      case 'medium': return const Color(0xFFF59E0B);
      default:       return const Color(0xFF10B981);
    }
  }

  String _priorityLabel() {
    switch (task.priority) {
      case 'high':   return 'Haute';
      case 'medium': return 'Moyenne';
      default:       return 'Basse';
    }
  }

  IconData _priorityIcon() {
    switch (task.priority) {
      case 'high':   return Icons.keyboard_double_arrow_up_rounded;
      case 'medium': return Icons.drag_handle_rounded;
      default:       return Icons.keyboard_double_arrow_down_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isDone
                ? Colors.white.withOpacity(0.05)
                : color.withOpacity(0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Barre de priorité gauche
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: task.isDone ? Colors.white24 : color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            // Checkbox
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Checkbox(
                value: task.isDone,
                onChanged: onToggle,
                activeColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                side: BorderSide(color: Colors.white.withOpacity(0.3)),
              ),
            ),

            // Contenu
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Titre
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: task.isDone
                            ? Colors.white38
                            : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Description courte
                    if (task.description.isNotEmpty)
                      Text(
                        task.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 8),

                    // Tags : priorité + date
                    Row(
                      children: [
                        _tag(
                          icon: _priorityIcon(),
                          label: _priorityLabel(),
                          color: color,
                        ),
                        const SizedBox(width: 8),
                        _tag(
                          icon: Icons.calendar_today_rounded,
                          label: task.dueDate,
                          color: Colors.white38,
                        ),
                        if (task.imagePath != null) ...[
                          const SizedBox(width: 8),
                          _tag(
                            icon: Icons.image_outlined,
                            label: 'Image',
                            color: const Color(0xFF6366F1),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bouton supprimer
            IconButton(
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.white24,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}