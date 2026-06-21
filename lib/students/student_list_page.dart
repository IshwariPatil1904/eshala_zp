import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_profile_page.dart';
import 'package:zp_school/reports/export_helper.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});
  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  String _searchQuery = '';
  String _filterCategory = 'All';
  String _filterClass = 'All';
  String _filterGender = 'All';
  String _filterDivision = 'All';
  String _filterCaste = ''; 

  static const _categories = ['All', 'Open', 'SC', 'ST', 'OBC', 'VJNT', 'SBC'];
  static const _genders = ['All', 'Male', 'Female', 'Transgender'];
  static const _classes = ['All', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
  static const _divisions = ['All', 'A', 'B', 'C', 'D'];

  Color _catColor(String cat) {
    switch (cat.toUpperCase()) {
      case 'SC': return Colors.orange.shade700;
      case 'ST': return Colors.green.shade700;
      case 'OBC': return Colors.purple.shade700;
      case 'VJNT': return Colors.teal.shade700;
      case 'SBC': return Colors.pink.shade700;
      default: return Colors.blue.shade700;
    }
  }

  void _exportFilteredData(List<QueryDocumentSnapshot> allDocs) {
    final filtered = allDocs.where((doc) {
      final d = doc.data() as Map<String, dynamic>;
      final name = (d['name'] ?? '').toString().toLowerCase();
      final saral = (d['saralId'] ?? '').toString().toLowerCase();
      final mobile = (d['phone'] ?? '').toString().toLowerCase();
      final caste = (d['caste'] ?? '').toString().toLowerCase();
      final matchSearch = _searchQuery.isEmpty || name.contains(_searchQuery) || saral.contains(_searchQuery) || mobile.contains(_searchQuery);
      final matchCat = _filterCategory == 'All' || (d['category'] ?? '').toString() == _filterCategory;
      final matchGender = _filterGender == 'All' || (d['gender'] ?? '').toString() == _filterGender;
      final matchClass = _filterClass == 'All' || (d['class'] ?? '').toString() == _filterClass;
      final matchDiv = _filterDivision == 'All' || (d['division'] ?? '').toString() == _filterDivision;
      final matchCaste = _filterCaste.isEmpty || caste.contains(_filterCaste);
      return matchSearch && matchCat && matchGender && matchClass && matchDiv && matchCaste;
    }).toList();

    final headers = ['Name', 'SARAL ID', 'Class', 'Div', 'Category', 'Gender', 'Phone'];
    final data = filtered.map((doc) {
      final d = doc.data() as Map<String, dynamic>;
      return [
        (d['name'] ?? '').toString(),
        (d['saralId'] ?? '').toString(),
        (d['class'] ?? '').toString(),
        (d['division'] ?? '').toString(),
        (d['category'] ?? '').toString(),
        (d['gender'] ?? '').toString(),
        (d['phone'] ?? '').toString(),
      ];
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Export Student List"),
        content: const Text("Choose export format:"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToPdf(title: "Student List", headers: headers, data: data);
            },
            child: const Text("PDF"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToExcel(sheetName: "Students", headers: headers, data: data);
            },
            child: const Text("Excel"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('students').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        return Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Column(children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search students...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          filled: true, fillColor: Colors.grey.shade50,
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.blue),
                      onPressed: snapshot.hasData ? () => _exportFilteredData(snapshot.data!.docs) : null,
                      tooltip: "Export List",
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterDropdown('Gender', _filterGender, _genders, (v) => setState(() => _filterGender = v!)),
                      const SizedBox(width: 8),
                      _filterDropdown('Class', _filterClass, _classes, (v) => setState(() => _filterClass = v!)),
                      const SizedBox(width: 8),
                      _filterDropdown('Div', _filterDivision, _divisions, (v) => setState(() => _filterDivision = v!)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120, height: 40,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Caste...',
                            prefixIcon: const Icon(Icons.group, size: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: EdgeInsets.zero,
                            filled: true, fillColor: Colors.grey.shade50,
                          ),
                          style: const TextStyle(fontSize: 12),
                          onChanged: (v) => setState(() => _filterCaste = v.toLowerCase()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final selected = _filterCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat),
                          selected: selected,
                          selectedColor: const Color(0xFF1565C0).withOpacity(0.15),
                          checkmarkColor: const Color(0xFF1565C0),
                          labelStyle: TextStyle(
                            color: selected ? const Color(0xFF1565C0) : Colors.black87,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _filterCategory = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: _buildList(snapshot),
            ),
          ],
        );
      }
    );
  }

  Widget _buildList(AsyncSnapshot<QuerySnapshot> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return const Center(child: Text('No students registered yet.'));
    }

    var docs = snapshot.data!.docs.where((doc) {
      final d = doc.data() as Map<String, dynamic>;
      final name = (d['name'] ?? '').toString().toLowerCase();
      final saral = (d['saralId'] ?? '').toString().toLowerCase();
      final mobile = (d['phone'] ?? '').toString().toLowerCase();
      final caste = (d['caste'] ?? '').toString().toLowerCase();
      final matchSearch = _searchQuery.isEmpty || name.contains(_searchQuery) || saral.contains(_searchQuery) || mobile.contains(_searchQuery);
      final matchCat = _filterCategory == 'All' || (d['category'] ?? '').toString() == _filterCategory;
      final matchGender = _filterGender == 'All' || (d['gender'] ?? '').toString() == _filterGender;
      final matchClass = _filterClass == 'All' || (d['class'] ?? '').toString() == _filterClass;
      final matchDiv = _filterDivision == 'All' || (d['division'] ?? '').toString() == _filterDivision;
      final matchCaste = _filterCaste.isEmpty || caste.contains(_filterCaste);
      return matchSearch && matchCat && matchGender && matchClass && matchDiv && matchCaste;
    }).toList();

    if (docs.isEmpty) {
      return const Center(child: Text('No students match your filters.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        final name = data['name'] ?? 'Unknown';
        final cat = data['category'] ?? 'Open';
        final cls = data['class'] ?? '';
        final div = data['division'] ?? '';
        final saralId = data['saralId'] ?? '';
        final phone = data['phone'] ?? '';

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => StudentProfilePage(studentId: doc.id, data: data),
            )),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _catColor(cat).withOpacity(0.15),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _catColor(cat)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 3),
                    Row(children: [
                      if (cls.isNotEmpty) _chip('Class $cls${div.isNotEmpty ? '-$div' : ''}', Colors.blue.shade700),
                      const SizedBox(width: 6),
                      _chip(cat, _catColor(cat)),
                    ]),
                    if (saralId.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text('SARAL: $saralId', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                    ],
                    if (phone.isNotEmpty) Text(phone, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ]),
                ),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _filterDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      height: 40, padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(),
          onChanged: onChanged,
          hint: Text(label, style: const TextStyle(fontSize: 12)),
          style: const TextStyle(fontSize: 12, color: Colors.black),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
  );
}
