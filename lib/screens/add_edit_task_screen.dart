import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../services/image_service.dart';

class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageService = ImageService();

  String _priority = 'medium';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  String? _imagePath;
  bool _isLoading = false;
  bool _isEdit = false;
  Task? _existingTask;

  final Color bg = const Color(0xFF5F216C);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Task && !_isEdit) {
      _existingTask = arg;
      _isEdit = true;
      _titleCtrl.text = arg.title;
      _descCtrl.text = arg.description;
      _priority = arg.priority;
      _imagePath = arg.imagePath;
      _dueDate = DateTime.tryParse(arg.dueDate) ?? _dueDate;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── DATE ──
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFD46BFF),
              surface: Color(0xFF6B2A7A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  // ── IMAGE ──
  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF6B2A7A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Ajouter une image',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _tile(
              icon: Icons.image_search_rounded,
              color: const Color(0xFFD46BFF),
              title: 'Unsplash',
              subtitle: 'Photos gratuites',
              onTap: () async {
                Navigator.pop(context);
                final result =
                await Navigator.pushNamed(context, '/unsplash');
                if (result is String) setState(() => _imagePath = result);
              },
            ),
            _tile(
              icon: Icons.photo_library_outlined,
              color: const Color(0xFF22C55E),
              title: 'Galerie',
              subtitle: 'Depuis appareil',
              onTap: () async {
                Navigator.pop(context);
                final path = await _imageService.pickFromGallery();
                if (path != null) setState(() => _imagePath = path);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.15),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.5))),
    );
  }

  // ── SAVE ──
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final task = Task(
        id: _isEdit ? _existingTask!.id : null,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priority: _priority,
        dueDate: DateFormat('yyyy-MM-dd').format(_dueDate),
        imagePath: _imagePath,
        isDone: _isEdit ? _existingTask!.isDone : false,
      );

      final provider = context.read<TaskProvider>();
      _isEdit
          ? await provider.updateTask(task)
          : await provider.addTask(task);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(_isEdit ? 'Modifier tâche' : 'Nouvelle tâche'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _section("Informations"),
            _field(_titleCtrl, "Titre", required: true),
            const SizedBox(height: 10),
            _field(_descCtrl, "Description", maxLines: 3),
            const SizedBox(height: 20),
            _section("Priorité"),
            _prioritySelector(),
            const SizedBox(height: 20),
            _section("Date"),
            _datePicker(),
            const SizedBox(height: 20),
            _section("Image"),
            _imagePicker(),
            const SizedBox(height: 30),
            _saveBtn(),
          ],
        ),
      ),
    );
  }

  // ── UI COMPONENTS ──

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        color: Colors.white.withOpacity(0.6),
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _field(
      TextEditingController c,
      String h, {
        int maxLines = 1,
        bool required = false,
      }) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      validator: required
          ? (v) {
        if (v == null || v.trim().isEmpty) return 'Champ obligatoire';
        if (v.trim().length < 3) return 'Minimum 3 caractères';
        return null;
      }
          : null,
      decoration: InputDecoration(
        hintText: h,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        errorStyle: const TextStyle(color: Colors.redAccent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _prioritySelector() {
    return Row(
      children: [
        _chip('low', Colors.green, 'Basse'),
        const SizedBox(width: 8),
        _chip('medium', Colors.orange, 'Moyenne'),
        const SizedBox(width: 8),
        _chip('high', Colors.red, 'Haute'),
      ],
    );
  }

  Widget _chip(String value, Color color, String label) {
    final selected = _priority == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.25) : Colors.white10,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : Colors.transparent,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.white70,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _datePicker() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                color: Color(0xFFD46BFF), size: 18),
            const SizedBox(width: 10),
            Text(
              DateFormat('yyyy-MM-dd').format(_dueDate),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  // ── IMAGE PICKER ──
  Widget _imagePicker() {
    return Column(
      children: [
        if (_imagePath != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _imagePath!.startsWith('http')
                ? Image.network(
              _imagePath!,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: 160,
                  color: Colors.white10,
                  child: const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFFD46BFF)),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => _imagePlaceholder(),
            )
                : Image.file(
              File(_imagePath!),
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD46BFF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined,
                            color: Color(0xFFD46BFF), size: 16),
                        SizedBox(width: 6),
                        Text('Changer',
                            style: TextStyle(color: Color(0xFFD46BFF))),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _imagePath = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            color: Colors.redAccent, size: 16),
                        SizedBox(width: 6),
                        Text('Supprimer',
                            style: TextStyle(color: Colors.redAccent)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ] else
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo,
                        color: Colors.white70, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'Ajouter une image',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.4)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 160,
      color: Colors.white10,
      child: const Center(
        child: Icon(Icons.broken_image_outlined,
            color: Colors.white24, size: 40),
      ),
    );
  }

  Widget _saveBtn() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD46BFF),
          disabledBackgroundColor:
          const Color(0xFFD46BFF).withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2.5),
        )
            : Text(
          _isEdit ? 'Enregistrer les modifications' : 'Créer la tâche',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}