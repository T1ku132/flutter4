import 'package:flutter/material.dart';

void main() {
  runApp(const NotesApp());
}

class Note {
  final int id;
  String text;
  bool isImportant;

  Note({required this.id, required this.text, this.isImportant = false});
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Note> _notes = [];
  int _nextId = 0;
  int? _editingId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Note? _findNote(int? id) {
    if (id == null) return null;
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  void _saveNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      final editing = _findNote(_editingId);
      if (editing == null) {
        _notes.add(Note(id: _nextId++, text: text));
      } else {
        editing.text = text;
      }
      _editingId = null;
      _controller.clear();
    });
  }

  void _startEdit(Note note) {
    setState(() {
      _editingId = note.id;
      _controller.text = note.text;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _controller.clear();
    });
  }

  void _deleteNote(Note note) {
    setState(() {
      _notes.remove(note);
      if (_editingId == note.id) {
        _editingId = null;
        _controller.clear();
      }
    });
  }

  void _toggleImportant(Note note) {
    setState(() {
      note.isImportant = !note.isImportant;
    });
  }

  void _restoreNote(Note note) {
    if (!note.isImportant) return;
    setState(() {
      note.isImportant = false;
    });
  }

  void _openNote(Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteViewScreen(note: note)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editingId == null ? 'Заметки' : 'Редактирование заметки'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Введите текст заметки',
                border: OutlineInputBorder(),
              ),
              maxLines: null,
              onSubmitted: (_) => _saveNote(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveNote,
                    child: Text(
                      _editingId == null ? 'Сохранить' : 'Сохранить изменения',
                    ),
                  ),
                ),
                if (_editingId != null) ...[
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _cancelEdit,
                    child: const Text('Отмена'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('Заметок пока нет'))
                  : ListView.builder(
                itemCount: _notes.length,
                itemBuilder: (context, index) {
                  final note = _notes[index];
                  return Dismissible(
                    key: ValueKey(note.id),
                    direction: DismissDirection.horizontal,

                    background: Container(
                      color: Colors.amber,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 20),
                      child: const Icon(Icons.star_outline,
                          color: Colors.white),
                    ),

                    secondaryBackground: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.startToEnd) {
                        _restoreNote(note);
                        return false;
                      }
                      return true;
                    },
                    onDismissed: (_) => _deleteNote(note),
                    child: GestureDetector(
                      onTap: () => _openNote(note),
                      onDoubleTap: () => _toggleImportant(note),
                      onLongPress: () => _startEdit(note),
                      child: Card(
                        color: note.isImportant
                            ? Colors.amber.shade100
                            : null,
                        child: ListTile(
                          leading: note.isImportant
                              ? const Text('⭐️',
                              style: TextStyle(fontSize: 20))
                              : null,
                          title: Text(
                            note.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blue),
                                onPressed: () => _startEdit(note),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _deleteNote(note),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoteViewScreen extends StatelessWidget {
  final Note note;

  const NoteViewScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(note.isImportant ? 'Важная заметка ⭐️' : 'Заметка'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            note.text,
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}