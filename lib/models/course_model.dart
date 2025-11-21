class Course {
  String? id;
  final String name;
  final String description;
  final String categoryId; // Relación con la categoría

  Course({
    this.id,
    required this.name,
    required this.description,
    required this.categoryId,
  });

  // Convertir de Firebase a Objeto
  factory Course.fromMap(Map<String, dynamic> map, String id) {
    return Course(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      categoryId: map['categoryId'] ?? '',
    );
  }

  // Convertir de Objeto a Mapa (Para guardar en Firebase)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'categoryId': categoryId,
      'createdAt': DateTime.now(), // Útil para ordenar
    };
  }
}