class Note {
  static const String columnId = 'id';
  static const String columnTitle = 'titulo';
  static const String columnContent = 'contenido';
  static const String columnDate = 'fecha'; // Almacenado como número (timestamp)
  static const String columnImportant = 'importante'; // Guardado como 0 o 1

  final int id;
  final String title;
  final String content;
  final int date; // Almacenado como número (timestamp en milisegundos)
  final bool important; // Guardado como 0 o 1

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.important,
  });

  // Convertir de la base de datos a objeto Note (fromMap)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map[columnId] as int,
      title: map[columnTitle] as String,
      content: map[columnContent] as String,
      date: map[columnDate] as int,
      important: (map[columnImportant] as int) == 1,
    );
  }

  // Convertir de objeto Note a mapa para la base de datos (toMap)
  Map<String, dynamic> toMap() {
    return {
      columnId: id,
      columnTitle: title,
      columnContent: content,
      columnDate: date,
      columnImportant: important ? 1 : 0,
    };
  }

  // String representation for debugging
  @override
  String toString() {
    return 'Note(id: $id, title: $title, date: $date, important: $important)';
  }
}