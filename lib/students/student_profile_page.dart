import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'update_student_page.dart';
import 'package:zp_school/scholarship/student_scholarships_page.dart';

class StudentProfilePage extends StatelessWidget {
  final String studentId;
  final Map<String, dynamic> data;

  const StudentProfilePage({super.key, required this.studentId, required this.data});

  @override
  Widget build(BuildContext context) {
    final name = data['name'] ?? 'Unknown';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('Student Profile'),
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Student',
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => UpdateStudentPage(studentId: studentId, currentData: data),
              )),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Delete Student',
              onPressed: () => _confirmDelete(context),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Details"),
              Tab(text: "Academic History"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDetailsTab(context, name, initial),
            _buildHistoryTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab(BuildContext context, String name, String initial) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Header ────────────────────────────────────────────────────────
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: const Color(0xFF1565C0),
                child: Text(initial, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  if ((data['saralId']?.toString().isNotEmpty ?? false))
                    _badge('SARAL: ${data['saralId']}', const Color(0xFF1565C0)),
                  _badge(data['category'] ?? 'Open', _catColor(data['category'] ?? '')),
                  _badge(data['gender'] ?? '', Colors.teal),
                ],
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),

        // ── Action Buttons ────────────────────────────────────────────────
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => StudentScholarshipsPage(studentId: studentId, studentData: data),
              )),
              icon: const Icon(Icons.card_giftcard),
              label: const Text('Scholarships'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),

        // ── Sections ─────────────────────────────────────────────────────
        _section('General Profile', Icons.person, [
          _row('Full Name', data['name']),
          _row('Aadhaar Number', data['aadhaarNumber']),
          _row('Date of Birth', data['dob']),
          _row('Gender', data['gender']),
          _row('Mother Tongue', data['motherTongue']),
          _row('Religion', data['religion']),
          _row('Caste', data['caste']),
          _row('Category', data['category']),
          _row('Blood Group', data['bloodGroup']),
        ]),

        _section('Family Details', Icons.family_restroom, [
          _row("Father's Name", data['fatherName']),
          _row("Mother's Name", data['motherName']),
          _row('Guardian', data['guardianName']),
          _row('Occupation', data['parentOccupation']),
          _row('Annual Income', data['annualIncome'] != null ? '₹${data['annualIncome']}' : null),
          _row('BPL Status', data['bplStatus']),
          if (data['bplStatus'] == 'Yes') _row('BPL Card No.', data['bplCardNumber']),
          _row('Minority Status', data['minorityStatus']),
        ]),

        _section('Contact & Address', Icons.location_on, [
          _row('House No.', data['houseNo']),
          _row('Village', data['village']),
          _row('Taluka', data['taluka']),
          _row('District', data['district']),
          _row('Pincode', data['pincode']),
          _row('Primary Mobile', data['phone']),
          _row('Secondary Mobile', data['phone2']),
        ]),

        _section('Academic (SARAL)', Icons.school, [
          _row('SARAL ID', data['saralId']),
          _row('PEN Number', data['penNumber']),
          _row('Admission Date', data['admissionDate']),
          _row('Student Type', data['studentType']),
          _row('Previous School', data['previousSchool']),
          _row('Entry Standard', data['entryStandard']),
          _row('Current Class', data['class']),
          _row('Division', data['division']),
          _row('Medium', data['medium']),
          _row('Previous Year %', data['prevYearPercentage']),
        ]),

        _section('Bank Details (DBT)', Icons.account_balance, [
          _row('Account Holder', data['bankAccountHolder']),
          _row('Bank Name', data['bankName']),
          _row('Account Number', data['bankAccountNumber']),
          _row('IFSC Code', data['ifscCode']),
        ]),

        _section('Health & CWSN', Icons.health_and_safety, [
          _row('CWSN Status', data['cwsnStatus']),
          if (data['cwsnStatus'] == 'Yes') ...[
            _row('Disability Type', data['disabilityType']),
            _row('Disability %', data['disabilityPercentage']),
          ],
          _row('Height (cm)', data['height']),
          _row('Weight (kg)', data['weight']),
        ]),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('student_academic_history')
          .where('studentId', isEqualTo: studentId)
          .orderBy('promotedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No academic history found."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final history = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: const Icon(Icons.history, color: Colors.blue),
                ),
                title: Text("Year: ${history['year']}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("From Class ${history['previousClass']} to Class ${history['newClass']} (${history['newDivision']})"),
                    Text("Result: ${history['result']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    final rows = children.where((w) => w is! SizedBox).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(children: [
              Icon(icon, size: 18, color: const Color(0xFF1565C0)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
            ]),
          ),
          const Divider(height: 1),
          ...children,
        ]),
      ),
    );
  }

  Widget _row(String label, dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 140, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13))),
        Expanded(child: Text(value.toString(), style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
      ]),
    );
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
  );

  Color _catColor(String cat) {
    switch (cat.toUpperCase()) {
      case 'SC': return Colors.orange.shade700;
      case 'ST': return Colors.green.shade700;
      case 'OBC': return Colors.purple.shade700;
      case 'VJNT': return Colors.teal.shade700;
      default: return Colors.blue.shade700;
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student?'),
        content: const Text('This action cannot be undone. All student data will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('students').doc(studentId).delete();
              if (context.mounted) { Navigator.pop(ctx); Navigator.pop(context); }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
