import 'dart:ui';
import 'package:flutter/material.dart';
import 'services/firebase_service.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Text Controllers for all fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController studentIdController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController classNameController = TextEditingController();
  final TextEditingController sectionController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController parentNameController = TextEditingController();
  final TextEditingController parentPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  
  // Semester and marks
  int selectedSemester = 1;
  final List<TextEditingController> marksControllers = List.generate(8, (_) => TextEditingController());
  
  // Firebase service and loading state
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void dispose() {
    // Dispose all controllers
    nameController.dispose();
    studentIdController.dispose();
    emailController.dispose();
    phoneController.dispose();
    classNameController.dispose();
    sectionController.dispose();
    dobController.dispose();
    addressController.dispose();
    parentNameController.dispose();
    parentPhoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    
    // Dispose marks controllers
    for (var controller in marksControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare marks data
      Map<String, dynamic> marksData = {};
      for (int i = 0; i < selectedSemester; i++) {
        if (marksControllers[i].text.isNotEmpty) {
          marksData['semester${i + 1}'] = int.tryParse(marksControllers[i].text) ?? 0;
        }
      }

      // Save student data directly to Firestore
      await _firebaseService.addStudentWithoutAuth(
        email: emailController.text.trim(),
        name: nameController.text.trim(),
        studentId: studentIdController.text.trim(),
        className: classNameController.text.trim(),
        section: sectionController.text.trim(),
        phone: phoneController.text.trim(),
        dateOfBirth: dobController.text,
        address: addressController.text.trim(),
        parentName: parentNameController.text.trim(),
        parentPhone: parentPhoneController.text.trim(),
        semester: selectedSemester,
        marks: marksData,
        password: passwordController.text.trim(),
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Clear the form
        _formKey.currentState!.reset();
        _clearAllControllers();
        setState(() {
          selectedSemester = 1;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _clearAllControllers() {
    nameController.clear();
    studentIdController.clear();
    emailController.clear();
    phoneController.clear();
    classNameController.clear();
    sectionController.clear();
    dobController.clear();
    addressController.clear();
    parentNameController.clear();
    parentPhoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    
    for (var controller in marksControllers) {
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Student'),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: Stack(
        children: [
          // Background image
          SizedBox.expand(
            child: Image.asset(
              'assets/veronica.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          SizedBox.expand(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                color: Colors.black.withOpacity(0.05),
              ),
            ),
          ),
          // Main form
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  width: 400,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.deepPurpleAccent.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurpleAccent.withOpacity(0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const Text(
                            'Add Student',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent,
                              shadows: [
                                Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 3,
                                  color: Colors.black26,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          
                          // Basic Information Section
                          _buildSectionHeader('Basic Information'),
                          
                          TextFormField(
                            controller: nameController,
                            decoration: _buildInputDecoration('Full Name', Icons.person),
                            validator: (value) => value == null || value.isEmpty ? 'Name is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: studentIdController,
                            decoration: _buildInputDecoration('Student ID / Roll Number', Icons.badge),
                            validator: (value) => value == null || value.isEmpty ? 'Student ID is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration('Email Address', Icons.email),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Email is required';
                              }
                              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _buildInputDecoration('Phone Number', Icons.phone),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Phone number is required';
                              }
                              if (value.length < 10) {
                                return 'Phone number must be at least 10 digits';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          
                          // Academic Information Section
                          _buildSectionHeader('Academic Information'),
                          
                          TextFormField(
                            controller: classNameController,
                            decoration: _buildInputDecoration('Class/Grade', Icons.school),
                            validator: (value) => value == null || value.isEmpty ? 'Class is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: sectionController,
                            decoration: _buildInputDecoration('Section', Icons.category),
                            validator: (value) => value == null || value.isEmpty ? 'Section is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          // Date of Birth
                          TextFormField(
                            controller: dobController,
                            readOnly: true,
                            decoration: _buildInputDecoration('Date of Birth', Icons.calendar_today),
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime(2005),
                                firstDate: DateTime(1990),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                dobController.text = "${picked.day}/${picked.month}/${picked.year}";
                              }
                            },
                            validator: (value) => value == null || value.isEmpty ? 'Date of birth is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          // Semester Selection
                          DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: 'Current Semester',
                              labelStyle: TextStyle(color: Colors.deepPurpleAccent.shade700, fontWeight: FontWeight.w500),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.5)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: Icon(Icons.timeline, color: Colors.deepPurpleAccent),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            value: selectedSemester,
                            items: List.generate(8, (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text('Semester ${i + 1}'),
                            )),
                            onChanged: (val) {
                              setState(() {
                                selectedSemester = val ?? 1;
                              });
                            },
                            validator: (value) => value == null ? 'Semester is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          // Marks Fields
                          if (selectedSemester > 0) ...[
                            _buildSectionHeader('Academic Performance'),
                            ...List.generate(selectedSemester, (index) {
                                                             return Padding(
                                 padding: const EdgeInsets.only(bottom: 10),
                                 child: TextFormField(
                                   controller: marksControllers[index],
                                   keyboardType: TextInputType.number,
                                   decoration: InputDecoration(
                                     labelText: 'Semester ${index + 1} Marks (0-100)',
                                     labelStyle: TextStyle(color: Colors.deepPurpleAccent.shade700, fontWeight: FontWeight.w500),
                                     border: OutlineInputBorder(
                                       borderRadius: BorderRadius.circular(12),
                                       borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.5)),
                                     ),
                                     enabledBorder: OutlineInputBorder(
                                       borderRadius: BorderRadius.circular(12),
                                       borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.3)),
                                     ),
                                     focusedBorder: OutlineInputBorder(
                                       borderRadius: BorderRadius.circular(12),
                                       borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
                                     ),
                                     filled: true,
                                     fillColor: Colors.white,
                                     prefixIcon: Icon(Icons.grade, color: Colors.deepPurpleAccent),
                                     contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                   ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Marks are required';
                                    }
                                    int? marks = int.tryParse(value);
                                    if (marks == null || marks < 0 || marks > 100) {
                                      return 'Marks must be between 0 and 100';
                                    }
                                    return null;
                                  },
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                          ],
                          
                          // Personal Information Section
                          _buildSectionHeader('Personal Information'),
                          
                          TextFormField(
                            controller: addressController,
                            maxLines: 2,
                            decoration: _buildInputDecoration('Address', Icons.location_on),
                            validator: (value) => value == null || value.isEmpty ? 'Address is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: parentNameController,
                            decoration: _buildInputDecoration('Parent/Guardian Name', Icons.family_restroom),
                            validator: (value) => value == null || value.isEmpty ? 'Parent name is required' : null,
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: parentPhoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _buildInputDecoration('Parent/Guardian Phone', Icons.phone),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Parent phone is required';
                              }
                              if (value.length < 10) {
                                return 'Phone number must be at least 10 digits';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          
                          // Password Section
                          _buildSectionHeader('Account Access'),
                          
                          TextFormField(
                            controller: passwordController,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: TextStyle(color: Colors.deepPurpleAccent.shade700, fontWeight: FontWeight.w500),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.5)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: Icon(Icons.lock, color: Colors.deepPurpleAccent),
                              helperText: 'Required for login access',
                              helperStyle: TextStyle(color: Colors.deepPurpleAccent.shade400),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            obscureText: true,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Password is required';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          
                          TextFormField(
                            controller: confirmPasswordController,
                            decoration: InputDecoration(
                              labelText: 'Confirm Password',
                              labelStyle: TextStyle(color: Colors.deepPurpleAccent.shade700, fontWeight: FontWeight.w500),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.5)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: Icon(Icons.lock_outline, color: Colors.deepPurpleAccent),
                              helperText: 'Confirm your password',
                              helperStyle: TextStyle(color: Colors.deepPurpleAccent.shade400),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            obscureText: true,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (value != passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          
                          // Submit Button
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurpleAccent,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(200, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 8,
                              shadowColor: Colors.deepPurpleAccent.withOpacity(0.4),
                            ),
                            onPressed: _isLoading ? null : _saveStudent,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text('Add Student'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String labelText, IconData icon) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(color: Colors.deepPurpleAccent.shade700, fontWeight: FontWeight.w500),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.deepPurpleAccent.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: Colors.deepPurpleAccent),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.deepPurpleAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.deepPurpleAccent.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurpleAccent.shade700,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}