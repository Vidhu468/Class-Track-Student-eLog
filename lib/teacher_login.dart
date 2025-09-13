import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'teacher_profile.dart';

class TeacherLoginPage extends StatefulWidget {
  const TeacherLoginPage({super.key});

  @override
  State<TeacherLoginPage> createState() => _TeacherLoginPageState();
}

class _TeacherLoginPageState extends State<TeacherLoginPage> {
  final TextEditingController _teacherIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _teacherIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Query Firestore to find teacher by teacher ID
      final QuerySnapshot result = await FirebaseFirestore.instance
          .collection('teachers')
          .where('teacherId', isEqualTo: _teacherIdController.text.trim())
          .get();

      if (result.docs.isEmpty) {
        _showErrorSnackBar('Teacher ID not found');
        return;
      }

      final teacherData = result.docs.first.data() as Map<String, dynamic>;
      final storedPassword = teacherData['password'] as String?;

      // Check if password matches
      if (storedPassword == null || storedPassword != _passwordController.text.trim()) {
        _showErrorSnackBar('Invalid password');
        return;
      }

      // Login successful - navigate to teacher profile
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TeacherProfilePage(teacherData: teacherData),
          ),
        );
      }
    } catch (e) {
      _showErrorSnackBar('Login failed: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image with blur
          SizedBox.expand(
            child: Image.asset(
              'assets/Teal.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          SizedBox.expand(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                color: Colors.black.withOpacity(0.05), // Slight overlay for contrast
              ),
            ),
          ),
          // Main content
          Center(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Glassmorphic hexagon card
                ClipPath(
                  clipper: VeryRoundedHexagonClipper(),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: 400,
                      height: 450, // Increased height for form
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.25),
                            blurRadius: 32,
                            offset: const Offset(0, 28),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(48),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 70),
                            const Text(
                              'Teacher Login',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Teacher ID Field
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Stack(
                                children: [
                                  Container(
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.22),
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 60, right: 16),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextFormField(
                                          controller: _teacherIdController,
                                          style: const TextStyle(color: Colors.black),
                                          decoration: const InputDecoration(
                                            hintText: 'Teacher ID',
                                            border: InputBorder.none,
                                            hintStyle: TextStyle(color: Colors.black54),
                                          ),
                                          validator: (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return 'Please enter Teacher ID';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    top: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 54,
                                      height: 54,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.person, color: Colors.black87, size: 28), // Teacher icon
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Password Field
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Stack(
                                children: [
                                  Container(
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.22),
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 60, left: 16),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextFormField(
                                          controller: _passwordController,
                                          obscureText: _obscurePassword,
                                          style: const TextStyle(color: Colors.black),
                                          decoration: InputDecoration(
                                            hintText: 'Password',
                                            border: InputBorder.none,
                                            hintStyle: const TextStyle(color: Colors.black54),
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                                color: Colors.black54,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _obscurePassword = !_obscurePassword;
                                                });
                                              },
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return 'Please enter password';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 54,
                                      height: 54,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.lock, color: Colors.black87, size: 28),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            // Login Button
                            Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF185A9D),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(140, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 6,
                                  shadowColor: Colors.black.withOpacity(0.18),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                onPressed: _isLoading ? null : _handleLogin,
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Text('LOGIN'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Help text
                            const Text(
                              'Enter your Teacher ID and password',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Teacher icon at top vertex
                Positioned(
                  top: 0,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF43CEA2),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    // Match the icon as in the first page (book for teacher)
                    child: const Icon(Icons.menu_book, size: 44, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Very Rounded Hexagon Clipper for the glassmorphic card
class VeryRoundedHexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double r = 60; // More rounded corners

    Path path = Path();

    // Points for hexagon
    final points = [
      Offset(w * 0.5, 0),
      Offset(w, h * 0.18),
      Offset(w, h * 0.82),
      Offset(w * 0.5, h),
      Offset(0, h * 0.82),
      Offset(0, h * 0.18),
    ];

    path.moveTo(points[0].dx, points[0].dy + r);

    for (int i = 0; i < points.length; i++) {
      final next = points[(i + 1) % points.length];
      path.quadraticBezierTo(
        points[i].dx,
        points[i].dy,
        next.dx,
        next.dy,
      );
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}