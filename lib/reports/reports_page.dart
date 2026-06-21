import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:zp_school/reports/export_helper.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Analytics & Reports"),
          backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.school), text: "Students"),
              Tab(icon: Icon(Icons.account_balance), text: "Funds"),
              Tab(icon: Icon(Icons.group), text: "Teachers"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _StudentReports(),
            _FundsReports(),
            _TeacherReports(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Student Reports Section
// ─────────────────────────────────────────────────────────────────────────────
class _StudentReports extends StatelessWidget {
  const _StudentReports();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('students').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        
        Map<String, int> genderData = {};
        Map<String, int> categoryData = {};
        Map<String, int> classData = {};

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final g = (data['general']?['gender'] ?? data['gender'] ?? 'Unknown').toString();
          final c = (data['general']?['category'] ?? data['category'] ?? 'Unknown').toString();
          final cl = (data['academic']?['class'] ?? data['class'] ?? '0').toString();

          genderData[g] = (genderData[g] ?? 0) + 1;
          categoryData[c] = (categoryData[c] ?? 0) + 1;
          classData[cl] = (classData[cl] ?? 0) + 1;
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildExportHeader(context, "Student Data", () => _showExportDialog(context, docs)),
            _buildCard("Gender Distribution", _PieChart(data: genderData, colors: [Colors.blue, Colors.pink, Colors.purple])),
            _buildCard("Category Distribution", _BarChart(data: categoryData, color: Colors.orange)),
            _buildCard("Class Wise Student Count", _BarChart(data: classData, color: Colors.green)),
          ],
        );
      },
    );
  }

  void _showExportDialog(BuildContext context, List<QueryDocumentSnapshot> docs) {
    final headers = ['Name', 'Gender', 'Category', 'Class', 'Phone'];
    final data = docs.map((doc) {
      final d = doc.data() as Map<String, dynamic>;
      return [
        (d['general']?['name'] ?? d['name'] ?? '').toString(),
        (d['general']?['gender'] ?? d['gender'] ?? '').toString(),
        (d['general']?['category'] ?? d['category'] ?? '').toString(),
        (d['academic']?['class'] ?? d['class'] ?? '').toString(),
        (d['contact']?['phone'] ?? d['phone'] ?? '').toString(),
      ];
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Export Student Data"),
        content: const Text("Choose export format:"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToPdf(title: "Student Statistics Report", headers: headers, data: data);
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Funds Reports Section
// ─────────────────────────────────────────────────────────────────────────────
class _FundsReports extends StatelessWidget {
  const _FundsReports();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('funds_received').snapshots(),
      builder: (context, receivedSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('funds_expenses').snapshots(),
          builder: (context, expenseSnapshot) {
            if (!receivedSnapshot.hasData || !expenseSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('funds_summary').doc('total').snapshots(),
              builder: (context, summarySnapshot) {
                final data = summarySnapshot.data?.data() as Map<String, dynamic>? ?? {};
                final received = (data['total_received'] ?? 0).toDouble();
                final spent = (data['total_spent'] ?? 0).toDouble();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildExportHeader(context, "Financial Summary", () => _showExportDialog(context, receivedSnapshot.data!.docs, expenseSnapshot.data!.docs)),
                    _buildCard("Budget Allocation (Received vs Spent)", 
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sections: [
                              PieChartSectionData(value: received, title: "Received", color: Colors.blue, radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              PieChartSectionData(value: spent, title: "Spent", color: Colors.red, radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      )
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _statBox("Received", received, Colors.blue),
                        const SizedBox(width: 12),
                        _statBox("Spent", spent, Colors.red),
                      ],
                    )
                  ],
                );
              }
            );
          }
        );
      },
    );
  }

  void _showExportDialog(BuildContext context, List<QueryDocumentSnapshot> received, List<QueryDocumentSnapshot> expenses) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Export Funds Report"),
        content: const Text("Select report to export:"),
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text("Funds Received (Excel)"),
                onTap: () {
                  Navigator.pop(context);
                  final headers = ['Fund Name', 'Amount', 'Issued By', 'Date'];
                  final data = received.map((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    return [
                      (d['fundName'] ?? '').toString(),
                      (d['amount'] ?? '0').toString(),
                      (d['issuedBy'] ?? '').toString(),
                      (d['issueDate'] ?? '').toString(),
                    ];
                  }).toList();
                  ExportHelper.exportToExcel(sheetName: "Funds_Received", headers: headers, data: data);
                },
              ),
              ListTile(
                title: const Text("Expenses (Excel)"),
                onTap: () {
                  Navigator.pop(context);
                  final headers = ['Purpose', 'Amount', 'Bill No', 'Category', 'Date'];
                  final data = expenses.map((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    return [
                      (d['purpose'] ?? '').toString(),
                      (d['amount'] ?? '0').toString(),
                      (d['billNo'] ?? '').toString(),
                      (d['category'] ?? '').toString(),
                      (d['billDate'] ?? '').toString(),
                    ];
                  }).toList();
                  ExportHelper.exportToExcel(sheetName: "Expenses", headers: headers, data: data);
                },
              ),
              ListTile(
                title: const Text("Financial Summary (PDF)"),
                onTap: () {
                  Navigator.pop(context);
                  // Summary PDF
                  final headers = ['Type', 'Total Amount'];
                  final data = [
                    ['Total Funds Received', received.fold(0.0, (sum, doc) => sum + (doc.data() as Map<String, dynamic>)['amount']).toString()],
                    ['Total Expenses', expenses.fold(0.0, (sum, doc) => sum + (doc.data() as Map<String, dynamic>)['amount']).toString()],
                  ];
                  ExportHelper.exportToPdf(title: "Financial Summary Report", headers: headers, data: data);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, double val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.3))),
        child: Column(children: [Text(label), Text("₹${val.toInt()}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color))]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Teacher Reports Section
// ─────────────────────────────────────────────────────────────────────────────
class _TeacherReports extends StatelessWidget {
  const _TeacherReports();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('teacher_details').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        Map<String, int> subjectData = {};
        Map<String, int> experienceData = {};

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final sub = (data['subject'] ?? 'Other').toString();
          final exp = "${data['experience'] ?? '0'} Years";

          subjectData[sub] = (subjectData[sub] ?? 0) + 1;
          experienceData[exp] = (experienceData[exp] ?? 0) + 1;
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildExportHeader(context, "Teacher Data", () => _showExportDialog(context, docs)),
            _buildCard("Subject Distribution", _PieChart(data: subjectData, colors: Colors.accents)),
            _buildCard("Experience Histogram", _BarChart(data: experienceData, color: Colors.purple)),
          ],
        );
      },
    );
  }

  void _showExportDialog(BuildContext context, List<QueryDocumentSnapshot> docs) {
    final headers = ['Name', 'Subject', 'Qualification', 'Experience'];
    final data = docs.map((doc) {
      final d = doc.data() as Map<String, dynamic>;
      return [
        (d['name'] ?? '').toString(),
        (d['subject'] ?? '').toString(),
        (d['qualification'] ?? '').toString(),
        (d['experience'] ?? '0').toString(),
      ];
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Export Teacher Data"),
        content: const Text("Choose export format:"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToPdf(title: "Teacher Statistics Report", headers: headers, data: data);
            },
            child: const Text("PDF"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ExportHelper.exportToExcel(sheetName: "Teachers", headers: headers, data: data);
            },
            child: const Text("Excel"),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable Chart Widgets
// ─────────────────────────────────────────────────────────────────────────────
class _PieChart extends StatelessWidget {
  final Map<String, int> data;
  final List<Color> colors;
  const _PieChart({required this.data, required this.colors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: data.entries.map((e) {
            int index = data.keys.toList().indexOf(e.key);
            return PieChartSectionData(
              value: e.value.toDouble(),
              title: "${e.key}\n(${e.value})",
              color: colors[index % colors.length],
              radius: 60,
              titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final Map<String, int> data;
  final Color color;
  const _BarChart({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          barGroups: data.entries.map((e) {
            int index = data.keys.toList().indexOf(e.key);
            return BarChartGroupData(x: index, barRods: [BarChartRodData(toY: e.value.toDouble(), color: color, width: 20)]);
          }).toList(),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, _) {
              if (val.toInt() < data.length) return Text(data.keys.elementAt(val.toInt()), style: const TextStyle(fontSize: 8));
              return const Text("");
            })),
          ),
        ),
      ),
    );
  }
}

// ── Shared UI Helpers ────────────────────────────────────────────────────────
Widget _buildCard(String title, Widget chart) {
  return Card(
    margin: const EdgeInsets.only(bottom: 16),
    elevation: 2,
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      chart,
    ])),
  );
}

Widget _buildExportHeader(BuildContext context, String title, VoidCallback onExport) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      IconButton(icon: const Icon(Icons.download, color: Colors.blue), onPressed: onExport, tooltip: "Export Options"),
    ]),
  );
}
