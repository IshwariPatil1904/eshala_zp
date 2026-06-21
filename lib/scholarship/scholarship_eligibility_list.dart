import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'scholarship_model.dart';
import 'package:zp_school/reports/export_helper.dart';

class ScholarshipEligibilityList extends StatelessWidget {
  final ScholarshipScheme scheme;
  const ScholarshipEligibilityList({super.key, required this.scheme});

  void _exportData(BuildContext context, List<QueryDocumentSnapshot> docs) {
    final eligible = docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>?;
      return data != null && isEligible(data, scheme);
    }).toList();

    final headers = ['Student Name', 'Class', 'Category', 'Income'];
    final data = eligible.map((doc) {
      final d = doc.data() as Map<String, dynamic>;
      return [
        (d['name'] ?? '').toString(),
        (d['class'] ?? '').toString(),
        (d['category'] ?? '').toString(),
        '₹${d['annualIncome'] ?? '0'}',
      ];
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Export ${scheme.title}"),
        content: const Text("Choose export format:"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToPdf(title: "Eligible Students: ${scheme.title}", headers: headers, data: data);
            },
            child: const Text("PDF"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToExcel(sheetName: "Scholarship", headers: headers, data: data);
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
      stream: FirebaseFirestore.instance.collection('students').snapshots(),
      builder: (context, snapshot) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            title: Text(scheme.title),
            backgroundColor: scheme.color,
            foregroundColor: Colors.white,
            actions: [
              if (snapshot.hasData)
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _exportData(context, snapshot.data!.docs),
                  tooltip: "Export List",
                ),
            ],
          ),
          body: _buildBody(snapshot),
        );
      }
    );
  }

  Widget _buildBody(AsyncSnapshot<QuerySnapshot> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(child: Text("Error: ${snapshot.error}"));
    }

    final docs = snapshot.data?.docs ?? [];
    final eligibleStudents = docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) return false;
      return isEligible(data, scheme);
    }).toList();

    if (eligibleStudents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text("No eligible students found for this scheme.", 
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return Center(
      child: SizedBox(
        width: 600,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: eligibleStudents.length,
          itemBuilder: (context, index) {
            final doc = eligibleStudents[index];
            final data = doc.data() as Map<String, dynamic>;
            final name = data['name'] ?? 'Unknown Student';
            
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.color.withOpacity(0.1),
                  child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', 
                    style: TextStyle(color: scheme.color, fontWeight: FontWeight.bold)),
                ),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Class: ${data['class'] ?? '-'} | Income: ₹${data['annualIncome'] ?? '0'}"),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            );
          },
        ),
      ),
    );
  }
}
