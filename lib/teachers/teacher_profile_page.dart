import 'package:flutter/material.dart';

class TeacherProfilePage extends StatelessWidget {
  final Map<String, dynamic> teacherData;

  const TeacherProfilePage({super.key, required this.teacherData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(teacherData['name'] ?? 'Teacher Profile'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  child: Text(
                    (teacherData['name'] as String).isNotEmpty ? (teacherData['name'] as String)[0] : 'T',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                Text(teacherData['name'] ?? '', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text(teacherData['email'] ?? '', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle("Personal Details"),
          _buildInfoCard([
            _infoTile("Date of Birth", teacherData['dob'] ?? 'N/A'),
            _infoTile("Phone", teacherData['phone'] ?? 'N/A'),
            _infoTile("Address", teacherData['address'] ?? 'N/A'),
          ]),
          _buildSectionTitle("Professional Details"),
          _buildInfoCard([
            _infoTile("Qualification", teacherData['qualification'] ?? 'N/A'),
            _infoTile("Subject", teacherData['subject'] ?? 'N/A'),
            _infoTile("Experience", "${teacherData['experience'] ?? 'N/A'} years"),
          ]),
          _buildSectionTitle("Health Details"),
          _buildInfoCard([
            _infoTile("Blood Group", teacherData['bloodGroup'] ?? 'N/A'),
            _infoTile("Medical History", teacherData['healthInfo'] ?? 'N/A'),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(children: children),
    );
  }

  Widget _infoTile(String label, String value) {
    return ListTile(
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    );
  }
}
