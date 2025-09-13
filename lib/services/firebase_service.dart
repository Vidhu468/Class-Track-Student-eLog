import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add student to Firestore
  Future<void> addStudent({
    required String email,
    required String name,
    required String studentId,
    required String className,
  }) async {
    try {
      await _firestore.collection('students').doc(email).set({
        'email': email,
        'name': name,
        'studentId': studentId,
        'className': className,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add student: $e');
    }
  }

  // Add student without authentication (direct to Firestore)
  Future<void> addStudentWithoutAuth({
    required String email,
    required String name,
    required String studentId,
    required String className,
    required String section,
    required String phone,
    required String dateOfBirth,
    required String address,
    required String parentName,
    required String parentPhone,
    required int semester,
    required Map<String, dynamic> marks,
    required String password,
  }) async {
    try {
      await _firestore.collection('students').doc(email).set({
        'email': email,
        'name': name,
        'studentId': studentId,
        'className': className,
        'section': section,
        'phone': phone,
        'dateOfBirth': dateOfBirth,
        'address': address,
        'parentName': parentName,
        'parentPhone': parentPhone,
        'semester': semester,
        'marks': marks,
        'password': password,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add student: $e');
    }
  }

  // Add teacher to Firestore
  Future<void> addTeacher({
    required String email,
    required String name,
    required String teacherId,
    required String subject,
  }) async {
    try {
      await _firestore.collection('teachers').doc(email).set({
        'email': email,
        'name': name,
        'teacherId': teacherId,
        'subject': subject,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add teacher: $e');
    }
  }

  // Add additional teacher details to Firestore
  Future<void> addTeacherDetails({
    required String email,
    required String phone,
    required String designation,
    required String dob,
    required String joiningDate,
    required String qualification,
    required String experience,
  }) async {
    try {
      await _firestore.collection('teachers').doc(email).update({
        'phone': phone,
        'designation': designation,
        'dateOfBirth': dob,
        'joiningDate': joiningDate,
        'qualification': qualification,
        'experience': experience,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add teacher details: $e');
    }
  }

  // Add teacher without authentication (direct to Firestore)
  Future<void> addTeacherWithoutAuth({
    required String email,
    required String name,
    required String teacherId,
    required String subject,
    required String phone,
    required String designation,
    required String dob,
    required String joiningDate,
    required String qualification,
    required String experience,
    String? password,
  }) async {
    try {
      await _firestore.collection('teachers').doc(email).set({
        'email': email,
        'name': name,
        'teacherId': teacherId,
        'subject': subject,
        'phone': phone,
        'designation': designation,
        'dateOfBirth': dob,
        'joiningDate': joiningDate,
        'qualification': qualification,
        'experience': experience,
        'password': password,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add teacher: $e');
    }
  }

  // Get student data
  Future<Map<String, dynamic>?> getStudentData(String email) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('students').doc(email).get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      throw Exception('Failed to get student data: $e');
    }
  }

  // Get teacher data
  Future<Map<String, dynamic>?> getTeacherData(String email) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('teachers').doc(email).get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      throw Exception('Failed to get teacher data: $e');
    }
  }

  // Get all students
  Stream<QuerySnapshot> getAllStudents() {
    return _firestore.collection('students').snapshots();
  }

  // Get all teachers
  Stream<QuerySnapshot> getAllTeachers() {
    return _firestore.collection('teachers').snapshots();
  }

  // Update student data
  Future<void> updateStudentData(String email, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('students').doc(email).update(data);
    } catch (e) {
      throw Exception('Failed to update student data: $e');
    }
  }

  // Update teacher data
  Future<void> updateTeacherData(String email, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('teachers').doc(email).update(data);
    } catch (e) {
      throw Exception('Failed to update teacher data: $e');
    }
  }

  // Delete student
  Future<void> deleteStudent(String email) async {
    try {
      await _firestore.collection('students').doc(email).delete();
    } catch (e) {
      throw Exception('Failed to delete student: $e');
    }
  }

  // Delete teacher
  Future<void> deleteTeacher(String email) async {
    try {
      await _firestore.collection('teachers').doc(email).delete();
    } catch (e) {
      throw Exception('Failed to delete teacher: $e');
    }
  }
} 