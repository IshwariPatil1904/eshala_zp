import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class PromotionPage extends StatefulWidget {
  const PromotionPage({super.key});

  @override
  State<PromotionPage> createState() => _PromotionPageState();
}

class _PromotionPageState extends State<PromotionPage> {
  String _selectedClass = '5';
  final List<String> _classes = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
  
  String _nextClass = '6';
  String _nextDivision = 'A';
  final List<String> _divisions = ['A', 'B', 'C', 'D'];

  final Set<String> _selectedStudents = {};
  bool _isPromoting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Promotion"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ── Filter Header ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const Text("From Class: ", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedClass,
                  items: _classes.map((c) => DropdownMenuItem(value: c, child: Text("Class $c"))).toList(),
                  onChanged: (v) => setState(() {
                    _selectedClass = v!;
                    _selectedStudents.clear();
                    // Auto-set next class
                    int current = int.parse(v);
                    if (current < 10) _nextClass = (current + 1).toString();
                  }),
                ),
                const Spacer(),
                Text("${_selectedStudents.length} Selected", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // ── Student List ──────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('students')
                  .where('class', isEqualTo: _selectedClass)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text("No students in this class."));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final id = doc.id;
                    final isSelected = _selectedStudents.contains(id);

                    return CheckboxListTile(
                      title: Text(data['name'] ?? 'No Name'),
                      subtitle: Text("SARAL: ${data['saralId'] ?? 'N/A'} | Div: ${data['division'] ?? 'A'}"),
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val!) _selectedStudents.add(id);
                          else _selectedStudents.remove(id);
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),

          // ── Promotion Footer ──────────────────────────────────────────────
          if (_selectedStudents.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdown("Promote to Class", _nextClass, _classes, (v) => setState(() => _nextClass = v!)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDropdown("Division", _nextDivision, _divisions, (v) => setState(() => _nextDivision = v!)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isPromoting ? null : _confirmPromotion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: _isPromoting 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : Text("Promote ${_selectedStudents.length} Students"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        DropdownButton<String>(
          isExpanded: true,
          value: value,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _confirmPromotion() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Promotion"),
        content: Text("Are you sure you want to promote ${_selectedStudents.length} students from Class $_selectedClass to Class $_nextClass ($_nextDivision)?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _processPromotion();
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  Future<void> _processPromotion() async {
    setState(() => _isPromoting = true);
    final user = FirebaseAuth.instance.currentUser;
    final String currentYear = DateFormat('yyyy').format(DateTime.now());
    final batch = FirebaseFirestore.instance.batch();

    try {
      for (String studentId in _selectedStudents) {
        // 1. Get current student data
        final doc = await FirebaseFirestore.instance.collection('students').doc(studentId).get();
        final data = doc.data() as Map<String, dynamic>;

        // Check if already promoted this year
        final historyCheck = await FirebaseFirestore.instance
            .collection('student_academic_history')
            .where('studentId', isEqualTo: studentId)
            .where('year', isEqualTo: currentYear)
            .get();

        if (historyCheck.docs.isNotEmpty) continue;

        // 2. Create history record
        final historyRef = FirebaseFirestore.instance.collection('student_academic_history').doc();
        batch.set(historyRef, {
          'studentId': studentId,
          'year': currentYear,
          'previousClass': data['class'],
          'previousDivision': data['division'] ?? 'A',
          'newClass': _nextClass,
          'newDivision': _nextDivision,
          'result': 'Passed',
          'promoted': true,
          'promotedBy': user?.uid ?? 'system',
          'promotedAt': FieldValue.serverTimestamp(),
        });

        // 3. Update student document
        batch.update(doc.reference, {
          'class': _nextClass,
          'division': _nextDivision,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Promotion Successful!"), backgroundColor: Colors.green));
        setState(() {
          _selectedStudents.clear();
          _isPromoting = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
        setState(() => _isPromoting = false);
      }
    }
  }
}
