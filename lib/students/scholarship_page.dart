import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScholarshipPage extends StatelessWidget {
  const ScholarshipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('students').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No students found."));
        }

        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var data = doc.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(data['name'] ?? "Unknown"),
                subtitle: Text("Current Scholarship: ${data['scholarship'] ?? 'None'}"),
                trailing: ElevatedButton(
                  onPressed: () => _showAssignDialog(context, doc.id),
                  child: const Text("Assign"),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAssignDialog(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text("Select Scholarship"),
        children: ["Pre-Matric", "Post-Matric", "Merit-Based", "OBC Scholarship", "None"].map((s) => SimpleDialogOption(
          onPressed: () async {
            await FirebaseFirestore.instance.collection('students').doc(docId).update({'scholarship': s});
            if (context.mounted) Navigator.pop(ctx);
          },
          child: Text(s),
        )).toList(),
      ),
    );
  }
}
