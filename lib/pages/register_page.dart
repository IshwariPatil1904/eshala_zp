import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final dobController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final qualificationController = TextEditingController();
  final subjectController = TextEditingController();
  final experienceController = TextEditingController();
  final healthInfoController = TextEditingController();
  final bloodGroupController = TextEditingController();

  String _selectedRole = "teacher"; 
  bool _isLoading = false;

  final Color brandColor = Colors.blue;

  Future<void> _logAction(String uid, String action, String module, String description) async {
    await FirebaseFirestore.instance.collection('audit_logs').add({
      'userId': uid,
      'action': action,
      'module': module,
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // 1. Save Expanded Info to 'users' collection
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': nameController.text.trim(),
        'name': nameController.text.trim(), // Keep for legacy
        'role': _selectedRole,
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'dob': dobController.text.trim(),
        'profilePhoto': '',
        'joiningDate': DateFormat('dd/MM/yyyy').format(DateTime.now()),
        'lastLogin': FieldValue.serverTimestamp(),
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 2. Prepare Detailed Profile Map
      Map<String, dynamic> detailedProfile = {
        'uid': uid,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'role': _selectedRole,
        'dob': dobController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'bloodGroup': bloodGroupController.text.trim(),
        'healthInfo': healthInfoController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // 3. Save to dedicated collection
      if (_selectedRole == "teacher") {
        detailedProfile.addAll({
          'qualification': qualificationController.text.trim(),
          'subject': subjectController.text.trim(),
          'experience': experienceController.text.trim(),
        });
        await FirebaseFirestore.instance.collection('teacher_details').doc(uid).set(detailedProfile);
      } else {
        await FirebaseFirestore.instance.collection('principal_details').doc(uid).set(detailedProfile);
      }

      await _logAction(uid, "User Registered", "Authentication", "New $_selectedRole registered: ${emailController.text}");

      await FirebaseAuth.instance.signOut();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registration Successful! Please Login.")));
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Error")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register Account"), backgroundColor: brandColor, foregroundColor: Colors.white),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _sectionHeader("Personal Information"),
                    _textField(nameController, "Full Name", Icons.person),
                    _textField(dobController, "Date of Birth (YYYY-MM-DD)", Icons.calendar_today),
                    _textField(phoneController, "Phone Number", Icons.phone),
                    _textField(addressController, "Address", Icons.location_on, maxLines: 2),
                    
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(labelText: "Select Role", prefixIcon: Icon(Icons.work_outline), border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: "teacher", child: Text("Teacher")),
                        DropdownMenuItem(value: "principal", child: Text("Principal")),
                      ],
                      onChanged: (val) => setState(() => _selectedRole = val!),
                    ),

                    if (_selectedRole == "teacher") ...[
                      const SizedBox(height: 24),
                      _sectionHeader("Professional Details"),
                      _textField(qualificationController, "Qualifications", Icons.school),
                      _textField(subjectController, "Subject Specialization", Icons.book),
                      _textField(experienceController, "Years of Experience", Icons.history),
                    ],

                    const SizedBox(height: 24),
                    _sectionHeader("Health & Security"),
                    _textField(bloodGroupController, "Blood Group", Icons.bloodtype),
                    _textField(healthInfoController, "Medical History", Icons.medical_services),
                    _textField(emailController, "Email", Icons.email),
                    _textField(passwordController, "Password", Icons.lock, obscureText: true),
                    _textField(confirmPasswordController, "Confirm Password", Icons.lock_reset, obscureText: true),
                    
                    const SizedBox(height: 32),
                    _isLoading ? const CircularProgressIndicator() : ElevatedButton(
                      onPressed: registerUser,
                      style: ElevatedButton.styleFrom(backgroundColor: brandColor, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 56)),
                      child: const Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Align(alignment: Alignment.centerLeft, child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: brandColor))),
    );
  }

  Widget _textField(TextEditingController controller, String label, IconData icon, {int maxLines = 1, bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder()),
        validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
      ),
    );
  }
}
