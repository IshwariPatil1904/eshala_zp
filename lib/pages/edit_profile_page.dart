import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfilePage extends StatefulWidget {
  final String role; // 'teacher' or 'principal'
  const EditProfilePage({super.key, required this.role});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // All Fields
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController dobController;
  late TextEditingController bloodGroupController;
  late TextEditingController healthInfoController;
  
  // Teacher Only
  TextEditingController? qualificationController;
  TextEditingController? subjectController;
  TextEditingController? experienceController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    dobController = TextEditingController();
    bloodGroupController = TextEditingController();
    healthInfoController = TextEditingController();
    
    if (widget.role == 'teacher') {
      qualificationController = TextEditingController();
      subjectController = TextEditingController();
      experienceController = TextEditingController();
    }
    
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    String uid = FirebaseAuth.instance.currentUser!.uid;
    String collection = widget.role == 'teacher' ? 'teacher_details' : 'principal_details';
    
    DocumentSnapshot doc = await FirebaseFirestore.instance.collection(collection).doc(uid).get();
    
    if (doc.exists) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      nameController.text = data['name'] ?? '';
      phoneController.text = data['phone'] ?? '';
      addressController.text = data['address'] ?? '';
      dobController.text = data['dob'] ?? '';
      bloodGroupController.text = data['bloodGroup'] ?? '';
      healthInfoController.text = data['healthInfo'] ?? '';
      
      if (widget.role == 'teacher') {
        qualificationController?.text = data['qualification'] ?? '';
        subjectController?.text = data['subject'] ?? '';
        experienceController?.text = data['experience'] ?? '';
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    String uid = FirebaseAuth.instance.currentUser!.uid;
    String detailCollection = widget.role == 'teacher' ? 'teacher_details' : 'principal_details';

    try {
      // 1. Update basic info in 'users' collection
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': nameController.text.trim(),
      });

      // 2. Prepare Detailed update map
      Map<String, dynamic> updateData = {
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'dob': dobController.text.trim(),
        'bloodGroup': bloodGroupController.text.trim(),
        'healthInfo': healthInfoController.text.trim(),
      };

      if (widget.role == 'teacher') {
        updateData.addAll({
          'qualification': qualificationController?.text.trim(),
          'subject': subjectController?.text.trim(),
          'experience': experienceController?.text.trim(),
        });
      }

      await FirebaseFirestore.instance.collection(detailCollection).doc(uid).update(updateData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All Details Updated Successfully!")));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Update Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Full Profile"), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _sectionLabel("Personal & Contact"),
                    _buildTextField(nameController, "Full Name", Icons.person),
                    _buildTextField(phoneController, "Phone Number", Icons.phone),
                    _buildTextField(dobController, "DOB (YYYY-MM-DD)", Icons.calendar_today),
                    _buildTextField(addressController, "Address", Icons.home, maxLines: 2),
                    
                    if (widget.role == 'teacher') ...[
                      const SizedBox(height: 24),
                      _sectionLabel("Professional Details"),
                      _buildTextField(qualificationController!, "Qualifications", Icons.school),
                      _buildTextField(subjectController!, "Subject", Icons.book),
                      _buildTextField(experienceController!, "Experience (Years)", Icons.work),
                    ],

                    const SizedBox(height: 24),
                    _sectionLabel("Health Details"),
                    _buildTextField(bloodGroupController, "Blood Group", Icons.bloodtype),
                    _buildTextField(healthInfoController, "Health Information", Icons.medical_services),
                    
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 56)),
                      child: const Text("Save All Changes", style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Align(alignment: Alignment.centerLeft, child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue))));
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder()),
        validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
      ),
    );
  }
}
