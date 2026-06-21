import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'teacher_profile_page.dart';

class TeacherListPage extends StatefulWidget {
  const TeacherListPage({super.key});

  @override
  State<TeacherListPage> createState() => _TeacherListPageState();
}

class _TeacherListPageState extends State<TeacherListPage> {
  String _searchQuery = '';
  String _selectedSubject = 'All';
  String _experienceRange = 'All';

  final List<String> _subjects = [
    'All', 'Marathi', 'Hindi', 'English', 'Mathematics', 'Science', 'Social Studies', 'Arts', 'Sports'
  ];

  final List<String> _expRanges = [
    'All', '0-5 Years', '5-10 Years', '10-15 Years', '15+ Years'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registered Teachers"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ── Search & Filter Bar ──────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name or subject...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterDropdown(
                        "Subject", 
                        _selectedSubject, 
                        _subjects, 
                        (val) => setState(() => _selectedSubject = val!)
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildFilterDropdown(
                        "Experience", 
                        _experienceRange, 
                        _expRanges, 
                        (val) => setState(() => _experienceRange = val!)
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Teacher List ──────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('teacher_details').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No teachers found."));
                }

                // Filtering Logic
                var filteredDocs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String name = (data['name'] ?? '').toString().toLowerCase();
                  String subject = (data['subject'] ?? '').toString().toLowerCase();
                  String expStr = (data['experience'] ?? '0').toString();
                  int exp = int.tryParse(expStr.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

                  bool matchesSearch = name.contains(_searchQuery) || subject.contains(_searchQuery);
                  bool matchesSubject = _selectedSubject == 'All' || (data['subject'] ?? '') == _selectedSubject;
                  
                  bool matchesExp = true;
                  if (_experienceRange != 'All') {
                    if (_experienceRange == '0-5 Years') matchesExp = exp <= 5;
                    else if (_experienceRange == '5-10 Years') matchesExp = exp > 5 && exp <= 10;
                    else if (_experienceRange == '10-15 Years') matchesExp = exp > 10 && exp <= 15;
                    else if (_experienceRange == '15+ Years') matchesExp = exp > 15;
                  }

                  return matchesSearch && matchesSubject && matchesExp;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text("No teachers match the filters."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    var doc = filteredDocs[index];
                    var data = doc.data() as Map<String, dynamic>;

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            (data['name'] as String).isNotEmpty ? data['name'][0].toUpperCase() : 'T',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                        ),
                        title: Text(data['name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text("Subject: ${data['subject'] ?? 'N/A'}"),
                            Text("Qualification: ${data['qualification'] ?? 'N/A'}"),
                            Text("Experience: ${data['experience'] ?? '0'} Years"),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TeacherProfilePage(teacherData: data),
                            ),
                          );
                        },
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

  Widget _buildFilterDropdown(String hint, String value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
      onChanged: onChanged,
    );
  }
}
