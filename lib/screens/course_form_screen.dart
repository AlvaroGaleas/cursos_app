import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/category_model.dart';
import '../services/firestore_services.dart';

class CourseFormScreen extends StatefulWidget {
  final Course? course; // Si es null, creamos nuevo
  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final FirestoreService _service = FirestoreService();

  String? _selectedCategoryId;
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.course != null) {
      _nameController.text = widget.course!.name;
      _descController.text = widget.course!.description;
      _selectedCategoryId = widget.course!.categoryId;
    }
  }

  void _loadCategories() async {
    final cats = await _service.getCategories();
    
    setState(() {      
      _categories = cats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null ? 'Nuevo Curso' : 'Editar Curso'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Curso', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 15),
              
              // Dropdown Categorías
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                items: _categories.map((cat) {
                  return DropdownMenuItem(value: cat.id, child: Text(cat.name));
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategoryId = val),
                validator: (v) => v == null ? 'Selecciona una categoría' : null,
              ),
              
              const SizedBox(height: 15),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50)
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final course = Course(
                      id: widget.course?.id, // Mantener ID si existe
                      name: _nameController.text,
                      description: _descController.text,
                      categoryId: _selectedCategoryId!,
                    );

                    if (widget.course == null) {
                      await _service.addCourse(course);
                    } else {
                      await _service.updateCourse(course);
                    }
                    if (!mounted) return;
                    Navigator.pop(context);
                  }
                },
                child: const Text("Guardar Curso"),
              )
            ],
          ),
        ),
      ),
    );
  }
}