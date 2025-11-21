import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';
import '../models/category_model.dart';

class FirestoreService {
  final CollectionReference _coursesRef = FirebaseFirestore.instance.collection('cursos');
  final CollectionReference _categoriesRef = FirebaseFirestore.instance.collection('categories');

  // --- CATEGORÍAS (Solo Lectura) ---
  Future<List<Category>> getCategories() async {
    final snapshot = await _categoriesRef.get();
    return snapshot.docs.map((doc) => Category.fromSnapshot(doc)).toList();
  }

  // --- CURSOS (CRUD Completo) ---

  // Create
  Future<void> addCourse(Course course) {
    return _coursesRef.add(course.toMap());
  }

  // Read (Stream para tiempo real)
  Stream<List<Course>> getCourses() {
    return _coursesRef.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Course.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Update
  Future<void> updateCourse(Course course) {
    return _coursesRef.doc(course.id).update(course.toMap());
  }

  // Delete
  Future<void> deleteCourse(String id) {
    return _coursesRef.doc(id).delete();
  }
}