import 'package:flutter/material.dart';
import '../note_model.dart';
import '../database_helper.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late int _dateValue;
  late bool _importantValue;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (widget.note != null) {
      // Editing existing note
      _isEditing = true;
      _titleController = TextEditingController(text: widget.note!.title);
      _contentController =
          TextEditingController(text: widget.note!.content);
      _dateValue = widget.note!.date;
      _importantValue = widget.note!.important;
    } else {
      // Creating new note
      _isEditing = false;
      _titleController = TextEditingController();
      _contentController = TextEditingController();
      // Usar fecha actual como timestamp
      _dateValue = DateTime.now().millisecondsSinceEpoch;
      _importantValue = false;
    }
  }

  Future<void> _saveNote() async {
    final note = Note(
      id: widget.note?.id ?? 0,
      title: _titleController.text,
      content: _contentController.text,
      date: _dateValue,
      important: _importantValue,
    );

    final db = DatabaseHelper();
    await db.insertNote(note);

    // Return success to parent
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isEditing
            ? const Text('Editar nota')
            : const Text('Nueva nota'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: _isEditing ? 'Guardar cambios' : 'Guardar nota',
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date field - hidden, using current timestamp
            Text(
              'Fecha: ${_formatDate(_dateValue)}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),

            // Important toggle
            ListTile(
              title: const Text('Importante'),
              trailing: _importantValue
                  ? Icon(Icons.star, color: Colors.amber)
                  : const Icon(Icons.star_border),
              onTap: () {
                setState(() {
                  _importantValue = !_importantValue;
                });
              },
            ),
            const Divider(height: 32),

            // Title field
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Título',
                hintText: 'Ingresa el título de la nota',
                border: OutlineInputBorder(),
                prefixIcon: const Icon(Icons.title),
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 16),

            // Content field
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Contenido',
                  hintText: 'Escribe el contenido de tu nota',
                  border: OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.note),
                ),
                maxLines: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(int date) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(date);
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}