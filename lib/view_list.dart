import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firebase_service.dart';
import 'teacher_profile.dart';
import 'student_profile.dart';

class ViewListPage extends StatefulWidget {
  final String viewType; // 'teachers' or 'students'
  
  const ViewListPage({super.key, required this.viewType});

  @override
  State<ViewListPage> createState() => _ViewListPageState();
}

class _ViewListPageState extends State<ViewListPage> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _dataList = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('Loading ${widget.viewType} data...'); // Debug print
      
      if (widget.viewType == 'teachers') {
        final teachersStream = _firebaseService.getAllTeachers();
        teachersStream.listen(
          (QuerySnapshot snapshot) {
            print('Teachers snapshot received: ${snapshot.docs.length} docs'); // Debug print
            setState(() {
              _dataList = snapshot.docs.map((doc) {
                Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                data['id'] = doc.id;
                return data;
              }).toList();
              _isLoading = false;
            });
          },
          onError: (error) {
            print('Error loading teachers: $error'); // Debug print
            setState(() {
              _errorMessage = 'Error loading teachers: $error';
              _isLoading = false;
            });
          },
        );
      } else {
        final studentsStream = _firebaseService.getAllStudents();
        studentsStream.listen(
          (QuerySnapshot snapshot) {
            print('Students snapshot received: ${snapshot.docs.length} docs'); // Debug print
            setState(() {
              _dataList = snapshot.docs.map((doc) {
                Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                data['id'] = doc.id;
                return data;
              }).toList();
              _isLoading = false;
            });
          },
          onError: (error) {
            print('Error loading students: $error'); // Debug print
            setState(() {
              _errorMessage = 'Error loading students: $error';
              _isLoading = false;
            });
          },
        );
      }
    } catch (e) {
      print('Exception in _loadData: $e'); // Debug print
      setState(() {
        _errorMessage = 'Exception: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('View ${widget.viewType == 'teachers' ? 'Teachers' : 'Students'}'),
        backgroundColor: widget.viewType == 'teachers' 
            ? Colors.purple 
            : Colors.deepPurpleAccent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error: $_errorMessage',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.red.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _dataList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.viewType == 'teachers' 
                                ? Icons.people_outline
                                : Icons.school_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No ${widget.viewType == 'teachers' ? 'teachers' : 'students'} found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add some ${widget.viewType == 'teachers' ? 'teachers' : 'students'} first!',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: Column(
                        children: [
                          // Results count
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            color: Colors.grey.shade50,
                            child: Text(
                              '${_dataList.length} ${widget.viewType == 'teachers' ? 'Teachers' : 'Students'} found',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                          // List
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _dataList.length,
                              itemBuilder: (context, index) {
                                final item = _dataList[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: widget.viewType == 'teachers' 
                                          ? Colors.purple.withOpacity(0.2)
                                          : Colors.deepPurpleAccent.withOpacity(0.2),
                                      child: Icon(
                                        widget.viewType == 'teachers' 
                                            ? Icons.person
                                            : Icons.school,
                                        color: widget.viewType == 'teachers' 
                                            ? Colors.purple
                                            : Colors.deepPurpleAccent,
                                      ),
                                    ),
                                    title: Text(
                                      item['name'] ?? 'N/A',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'ID: ${widget.viewType == 'teachers' ? (item['teacherId'] ?? 'N/A') : (item['studentId'] ?? 'N/A')}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          'Email: ${item['email'] ?? 'N/A'}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        if (widget.viewType == 'teachers') ...[
                                          if (item['subject'] != null)
                                            Text(
                                              'Subject: ${item['subject']}',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 14,
                                              ),
                                            ),
                                        ] else ...[
                                          if (item['className'] != null)
                                            Text(
                                              'Class: ${item['className']} - ${item['section'] ?? 'N/A'}',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 14,
                                              ),
                                            ),
                                        ],
                                      ],
                                    ),
                                    isThreeLine: true,
                                    onTap: () {
                                      if (widget.viewType == 'teachers') {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => TeacherProfilePage(teacherData: item),
                                          ),
                                        );
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => StudentProfilePage(studentData: item),
                                          ),
                                        );
                                      }
                                    },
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