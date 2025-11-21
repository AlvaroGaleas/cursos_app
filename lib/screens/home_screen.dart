import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/category_model.dart';
import '../services/firestore_services.dart';
import 'course_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _service = FirestoreService();
  String? _filterCategoryId; // null = Ver todos
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    final cats = await _service.getCategories();
    setState(() => _categories = cats);
  }

  // Método auxiliar para mostrar el nombre de la categoría en la tarjeta
  String getCategoryName(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id).name;
    } catch (e) {
      return '---';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Academy Master"), backgroundColor: Colors.indigo, foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseFormScreen())),
      ),
      body: Column(
        children: [
          // --- BARRA DE FILTROS ---
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text("Todos"),
                    selected: _filterCategoryId == null,
                    onSelected: (_) => setState(() => _filterCategoryId = null),
                  ),
                ),
                ..._categories.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat.name),
                    selected: _filterCategoryId == cat.id,
                    onSelected: (sel) => setState(() => _filterCategoryId = sel ? cat.id : null),
                  ),
                ))
              ],
            ),
          ),
          const Divider(height: 1),
          
          // --- LISTA DE CURSOS ---
          Expanded(
            child: StreamBuilder<List<Course>>(
              stream: _service.getCourses(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No hay cursos registrados"));
                }

                // FILTRADO LOCAL
                // (Obtenemos todos del stream, pero solo mostramos los que coinciden)
                final courses = _filterCategoryId == null
                    ? snapshot.data!
                    : snapshot.data!.where((c) => c.categoryId == _filterCategoryId).toList();

                return ListView.builder(
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: Text(course.name[0].toUpperCase()),
                        ),
                        title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4)
                              ),
                              child: Text(
                                getCategoryName(course.categoryId),
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade800),
                              ),
                            )
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'edit', child: Text("Editar")),
                            const PopupMenuItem(value: 'delete', child: Text("Eliminar")),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)));
                            } else if (value == 'delete') {
                              _service.deleteCourse(course.id!);
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}