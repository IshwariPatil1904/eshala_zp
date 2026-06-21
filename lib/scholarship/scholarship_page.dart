import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'scholarship_model.dart';
import 'scholarship_eligibility_list.dart';

class ScholarshipPage extends StatelessWidget {
  const ScholarshipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Scholarship Hub'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header banner ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: SizedBox(
                width: 600,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Scholarship Eligibility Engine',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'Select a scheme to view eligible students.',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('students').snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.data?.docs.length ?? 0;
                        return Row(
                          children: [
                            _statBadge(Icons.people_alt, '$count', 'Students'),
                            const SizedBox(width: 8),
                            _statBadge(Icons.card_giftcard, '${allScholarshipSchemes.length}', 'Schemes'),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Centered Small Grid (3 Columns) ────────────────────────────────
          Expanded(
            child: Center(
              child: SizedBox(
                width: 600,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('students').snapshots(),
                  builder: (context, snapshot) {
                    final students = (snapshot.data?.docs ?? [])
                        .map((d) => d.data() as Map<String, dynamic>?)
                        .where((s) => s != null)
                        .cast<Map<String, dynamic>>()
                        .toList();

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, // Increased to 3 for smaller cards
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.7, // Adjusted for narrower cards
                      ),
                      itemCount: allScholarshipSchemes.length,
                      itemBuilder: (context, index) {
                        final scheme = allScholarshipSchemes[index];
                        final eligibleCount = students.where((s) => isEligible(s, scheme)).length;
                        return _SchemeCard(
                          scheme: scheme,
                          eligibleCount: eligibleCount,
                          hasData: snapshot.hasData,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBadge(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(width: 2),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 8)),
        ],
      ),
    );
  }
}

class _SchemeCard extends StatelessWidget {
  final ScholarshipScheme scheme;
  final int eligibleCount;
  final bool hasData;

  const _SchemeCard({required this.scheme, required this.eligibleCount, required this.hasData});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ScholarshipEligibilityList(scheme: scheme)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: scheme.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16, // Smaller icon
                          backgroundColor: scheme.color.withOpacity(0.1),
                          child: Icon(scheme.icon, color: scheme.color, size: 16),
                        ),
                        const Spacer(),
                        if (hasData)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: eligibleCount > 0 ? Colors.green.shade50 : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$eligibleCount',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: eligibleCount > 0 ? Colors.green.shade700 : Colors.grey),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      scheme.title, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11), 
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      scheme.criteria, 
                      style: TextStyle(fontSize: 8, color: scheme.color, fontWeight: FontWeight.w600), 
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
