import 'package:flutter/material.dart';
import 'scholarship_model.dart';
import 'scholarship_eligibility_list.dart';

/// Shows all scholarship schemes that a specific student is eligible for.
/// Accessed from the Student Profile page — a reverse-lookup of scholarships.
class StudentScholarshipsPage extends StatelessWidget {
  final Map<String, dynamic> studentData;
  final String studentId;

  const StudentScholarshipsPage({
    super.key,
    required this.studentId,
    required this.studentData,
  });

  @override
  Widget build(BuildContext context) {
    final name = studentData['name']?.toString() ?? 'Student';
    final category = studentData['category']?.toString() ?? 'N/A';
    final gender = studentData['gender']?.toString() ?? '-';
    final income =
        double.tryParse(studentData['annualIncome']?.toString() ?? '0') ?? 0;
    final marks = double.tryParse(
            (studentData['prevYearPercentage'] ??
                    studentData['prevPercent'] ??
                    '0')
                .toString()) ??
        0;
    final cls =
        int.tryParse(studentData['class']?.toString() ?? '0') ?? 0;

    final eligible = allScholarshipSchemes
        .where((s) => isEligible(studentData, s))
        .toList();
    final ineligible = allScholarshipSchemes
        .where((s) => !isEligible(studentData, s))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('$name\'s Scholarships'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Student profile card ──────────────────────────────────────────
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.12),
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _tag('Class $cls', Colors.indigo),
                            _tag(category, Colors.orange),
                            _tag(gender, Colors.blueGrey),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${_formatIncome(income)} income  •  ${marks.toStringAsFixed(1)}% marks',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Eligible schemes ──────────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.check_circle,
                  color: Color(0xFF2E7D32), size: 18),
              const SizedBox(width: 6),
              Text(
                '${eligible.length} Eligible Scheme${eligible.length == 1 ? '' : 's'}',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (eligible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'This student does not currently meet the eligibility criteria for any scheme.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...eligible.map((scheme) =>
                _buildSchemeRow(context, scheme, eligible: true)),

          const SizedBox(height: 24),

          // ── Not eligible schemes ──────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.cancel,
                  color: Colors.redAccent, size: 18),
              const SizedBox(width: 6),
              Text(
                '${ineligible.length} Not Eligible',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...ineligible.map((scheme) =>
              _buildSchemeRow(context, scheme, eligible: false)),
        ],
      ),
    );
  }

  Widget _buildSchemeRow(BuildContext context, ScholarshipScheme scheme,
      {required bool eligible}) {
    return Card(
      elevation: eligible ? 2 : 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: eligible
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ScholarshipEligibilityList(scheme: scheme),
                  ),
                )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Left colour strip
              Container(
                width: 4,
                height: 44,
                decoration: BoxDecoration(
                  color: eligible
                      ? scheme.color
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 18,
                backgroundColor: eligible
                    ? scheme.color.withValues(alpha: 0.12)
                    : Colors.grey.shade100,
                child: Icon(scheme.icon,
                    size: 18,
                    color:
                        eligible ? scheme.color : Colors.grey.shade400),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scheme.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: eligible
                                ? Colors.black87
                                : Colors.grey.shade500)),
                    Text(scheme.criteria,
                        style: TextStyle(
                            fontSize: 10,
                            color: eligible
                                ? Colors.grey.shade600
                                : Colors.grey.shade400),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Icon(
                eligible
                    ? Icons.check_circle
                    : Icons.do_not_disturb_alt,
                color: eligible
                    ? const Color(0xFF2E7D32)
                    : Colors.red.shade300,
                size: 20,
              ),
              if (eligible) ...[
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_ios,
                    size: 12, color: Colors.grey),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  String _formatIncome(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}

