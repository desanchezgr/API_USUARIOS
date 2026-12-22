import 'package:flutter/material.dart';
import '../note_model.dart';
import '../database_helper.dart';
import '../screens/note_editor_screen.dart';

class NotesListScreen extends StatefulWidget {
  final VoidCallback onDarkModeChanged;

  const NotesListScreen({required this.onDarkModeChanged, super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  late Future<List<Note>> _notesFuture;

  @override
  initState() {
    super.initState();
    _notesFuture = _loadNotes();
  }

  Future<List<Note>> _loadNotes() async {
    final db = DatabaseHelper();
    final maps = await db.getAllNotes();
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  Future<void> _deleteNote(int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar nota'),
        content: const Text('¿Estás seguro de que quieres eliminar esta nota?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final db = DatabaseHelper();
      await db.deleteNote(id);
      setState(() {
        _notesFuture = _loadNotes();
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nota eliminada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Notas'),
        actions: [
          // Dark mode toggle
          IconButton(
            icon: Icon(isDark
                ? Icons.wb_sunny
                : Icons.nightlight_outlined),
            tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
            onPressed: () {
              widget.onDarkModeChanged();
              // Also update local state for immediate UI feedback
              if (!mounted) return;
              setState(() {});
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEditor(context, null),
        tooltip: 'Crear nueva nota',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Note>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final notes = snapshot.data ?? [];

          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.note_outlined,
                    size: 64,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay notas aún',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      _navigateToEditor(context, null);
                    },
                    child: const Text('Crear primera nota'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              final isImportant = note.important;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: isImportant ? Colors.amber[50] : null,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isImportant ? Colors.amber : Colors.indigo,
                    child: Icon(
                      isImportant ? Icons.star : Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    note.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isImportant ? Colors.amber[800] : null,
                    ),
                  ),
                  subtitle: Text(
                    'Fecha: ${_formatDate(note.date)} • ${note.content.length > 20 ? note.content.substring(0, 20) + '...' : note.content}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit button
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Editar nota',
                        onPressed: () => _navigateToEditor(context, note),
                      ),
                      // Delete button
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Eliminar nota',
                        onPressed: () => _deleteNote(note.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(int date) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(date);
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  void _navigateToEditor(BuildContext context, Note? note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(note: note),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _notesFuture = _loadNotes();
      });
    }
  }
}