import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class CertificatePage extends StatefulWidget {
  const CertificatePage({super.key});

  @override
  State<CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<CertificatePage> {
  String _userRole = 'teacher';
  String _userName = 'User';
  bool _isLoadingRole = true;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  String? _approvingRequestId; 

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          _userRole = (doc.data()?['role'] ?? 'teacher').toString().toLowerCase();
          _userName = doc.data()?['name'] ?? 'User';
          _isLoadingRole = false;
        });
      }
    }
  }

  Future<void> _logAction(String action, String module, String description) async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('audit_logs').add({
      'userId': user?.uid ?? 'system',
      'action': action,
      'module': module,
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<Uint8List> _generatePDFBytes(Map<String, dynamic> data, String type) async {
    final pdf = pw.Document();
    final date = DateFormat('dd/MM/yyyy').format(DateTime.now());

    Map<String, dynamic> tmpl = {};
    try {
      final tmplDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('certificate_template')
          .get();
      if (tmplDoc.exists) tmpl = tmplDoc.data() as Map<String, dynamic>;
    } catch (_) {}

    final header = (tmpl['header']?.toString().isNotEmpty == true)
        ? tmpl['header'] as String
        : 'ZILLA PARISHAD PRIMARY SCHOOL';
    final subHeader = tmpl['subHeader'] as String? ?? '';
    final footer = tmpl['footer'] as String? ?? '';
    final teacherLabel = (tmpl['teacherSignLabel']?.toString().isNotEmpty == true)
        ? tmpl['teacherSignLabel'] as String
        : 'Class Teacher';
    final principalLabel = (tmpl['principalSignLabel']?.toString().isNotEmpty == true)
        ? tmpl['principalSignLabel'] as String
        : 'Principal';
    final place = tmpl['place'] as String? ?? '';
    final showBorder = tmpl['showBorder'] as bool? ?? true;
    final showSeal = tmpl['showSeal'] as bool? ?? true;
    final colorName = tmpl['borderColor'] as String? ?? 'blue';

    final rawBody = (tmpl['bodyTemplate']?.toString().isNotEmpty == true)
        ? tmpl['bodyTemplate'] as String
        : 'This is to certify that {{name}} is a bonafide student of '
          'Class {{class}} with Student ID {{saralId}} in our school. '
          'This certificate is issued for the purpose of {{type}}.';

    final body = rawBody
        .replaceAll('{{name}}', data['name']?.toString() ?? '')
        .replaceAll('{{class}}', data['class']?.toString() ?? '')
        .replaceAll('{{saralId}}', data['saralId']?.toString() ?? data['studentId']?.toString() ?? '')
        .replaceAll('{{studentId}}', data['studentId']?.toString() ?? '')
        .replaceAll('{{type}}', type);

    PdfColor accentColor;
    switch (colorName) {
      case 'green': accentColor = PdfColors.green800; break;
      case 'red': accentColor = PdfColors.red800; break;
      case 'black': accentColor = PdfColors.black; break;
      case 'purple': accentColor = PdfColors.purple; break;
      default: accentColor = PdfColors.blue800;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(36),
            decoration: showBorder ? pw.BoxDecoration(border: pw.Border.all(color: accentColor, width: 3)) : null,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(header, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: accentColor), textAlign: pw.TextAlign.center),
                if (subHeader.isNotEmpty) ...[pw.SizedBox(height: 4), pw.Text(subHeader, style: const pw.TextStyle(fontSize: 13), textAlign: pw.TextAlign.center)],
                pw.SizedBox(height: 6),
                pw.Divider(color: accentColor, thickness: 1.5),
                pw.SizedBox(height: 16),
                pw.Text(type.toUpperCase(), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
                pw.SizedBox(height: 30),
                pw.Align(alignment: pw.Alignment.centerRight, child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [pw.Text("Date: $date"), if (place.isNotEmpty) pw.Text("Place: $place")])),
                pw.SizedBox(height: 30),
                pw.Paragraph(text: body, style: const pw.TextStyle(fontSize: 15)),
                if (footer.isNotEmpty) ...[pw.SizedBox(height: 14), pw.Text(footer, style: const pw.TextStyle(fontSize: 11), textAlign: pw.TextAlign.center)],
                pw.Spacer(),
                if (showSeal)
                  pw.Align(alignment: pw.Alignment.centerLeft, child: pw.Container(width: 80, height: 80, decoration: pw.BoxDecoration(border: pw.Border.all(color: accentColor), shape: pw.BoxShape.circle), child: pw.Center(child: pw.Text('SEAL', style: pw.TextStyle(fontSize: 10, color: accentColor))))),
                pw.SizedBox(height: 10),
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                  pw.Column(children: [pw.Container(width: 130, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))), pw.Text(teacherLabel, style: const pw.TextStyle(fontSize: 12))]),
                  pw.Column(children: [pw.Container(width: 130, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))), pw.Text(principalLabel, style: const pw.TextStyle(fontSize: 12))]),
                ]),
              ],
            ),
          );
        },
      ),
    );
    return pdf.save();
  }

  Future<void> _approveRequest(DocumentSnapshot requestDoc) async {
    final data = requestDoc.data() as Map<String, dynamic>;
    final studentId = data['studentId'];
    final type = data['certificateType'];
    final studentName = data['studentName'] ?? 'this student';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Certificate'),
        content: Text('Generate and approve "$type" for $studentName?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), onPressed: () => Navigator.pop(ctx, true), child: const Text('Approve', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _approvingRequestId = requestDoc.id);
    
    // 1. Immediately Update Firestore Status to 'approved'
    // This ensures the Teacher dashboard updates in real-time without waiting for Storage/Generation.
    await requestDoc.reference.update({
      'status': 'approved',
      'approvalDate': FieldValue.serverTimestamp(),
      'approvedByPrincipalId': FirebaseAuth.instance.currentUser?.uid,
    });

    try {
      final studentDoc = await FirebaseFirestore.instance.collection('students').doc(studentId).get();
      if (!studentDoc.exists) throw "Student not found";
      final studentData = studentDoc.data() as Map<String, dynamic>;

      // 2. Generate PDF Bytes
      final pdfBytes = await _generatePDFBytes(studentData, type);
      
      // 3. Immediately trigger Download/Print dialog
      await Printing.layoutPdf(onLayout: (format) async => pdfBytes);

      // 4. Background: Upload to Storage & Update URL
      final ref = FirebaseStorage.instance.ref().child('certificates/${requestDoc.id}.pdf');
      await ref.putData(pdfBytes);
      final downloadUrl = await ref.getDownloadURL();

      await requestDoc.reference.update({'certificatePdfUrl': downloadUrl});

      // 5. Store in permanent collection
      await FirebaseFirestore.instance.collection('student_certificates').add({
        'studentId': studentId,
        'studentName': studentName,
        'certificateType': type,
        'issuedBy': _userName,
        'issueDate': DateFormat('dd/MM/yyyy').format(DateTime.now()),
        'pdfUrl': downloadUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _logAction("Certificate Approved", "Certificates", "Approved $type for $studentName");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Certificate approved & ready!'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Approval Error: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _approvingRequestId = null);
    }
  }

  Future<void> _rejectRequest(DocumentSnapshot requestDoc) async {
    await requestDoc.reference.update({'status': 'rejected'});
    await _logAction("Certificate Rejected", "Certificates", "Rejected request for ${(requestDoc.data() as Map)['studentName']}");
  }

  void _showCertificateOptions(Map<String, dynamic> data, String docId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_userRole == 'principal' ? "Generate Certificate" : "Request Certificate"),
          content: Column(mainAxisSize: MainAxisSize.min, children: [_typeTile("Bonafide Certificate", data, docId), _typeTile("Leaving Certificate", data, docId), _typeTile("Scholarship Certificate", data, docId)]),
        );
      },
    );
  }

  Widget _typeTile(String type, Map<String, dynamic> data, String docId) {
    return ListTile(
      title: Text(type),
      onTap: () async {
        Navigator.pop(context);
        if (_userRole == 'principal') {
          final bytes = await _generatePDFBytes(data, type);
          await Printing.layoutPdf(onLayout: (format) async => bytes);
          await _logAction("Certificate Generated", "Certificates", "Generated $type for ${data['name']}");
        } else {
          _sendCertificateRequest(data, docId, type);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRole) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Certificates Hub"),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          bottom: const TabBar(indicatorColor: Colors.white, tabs: [Tab(icon: Icon(Icons.people), text: "Students"), Tab(icon: Icon(Icons.history), text: "Requests")]),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: "Search by student name...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { setState(() { _searchCtrl.clear(); _searchQuery = ''; }); }) : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),
            Expanded(child: TabBarView(children: [_buildStudentsTab(), _buildRequestsTab()])),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('students').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery);
        }).toList();
        if (docs.isEmpty) return const Center(child: Text("No Students Found"));
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: ListTile(title: Text(data['name'] ?? "No Name"), subtitle: Text("ID: ${data['saralId'] ?? data['studentId'] ?? ''} | Class: ${data['class'] ?? ''}"), trailing: Icon(_userRole == 'principal' ? Icons.picture_as_pdf : Icons.send, color: Colors.blue), onTap: () => _showCertificateOptions(data, doc.id)));
          },
        );
      },
    );
  }

  Widget _buildRequestsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('certificate_requests').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['studentName'] ?? '').toString().toLowerCase();
          final type = (data['certificateType'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || type.contains(_searchQuery);
        }).toList();
        if (docs.isEmpty) return const Center(child: Text("No Requests Found"));
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'pending';
            final pdfUrl = data['certificatePdfUrl'] ?? data['downloadUrl'];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ExpansionTile(
                title: Text(data['studentName'] ?? 'Unknown'),
                subtitle: Text("${data['certificateType']} | Status: $status"),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Requested by: ${data['requestedBy']}"),
                        const SizedBox(height: 10),
                        if (status == 'pending' && _userRole == 'principal')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(onPressed: _approvingRequestId == doc.id ? null : () => _rejectRequest(doc), child: const Text("Reject", style: TextStyle(color: Colors.red))),
                              const SizedBox(width: 10),
                              _approvingRequestId == doc.id
                                ? const SizedBox(width: 90, height: 36, child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))))
                                : ElevatedButton.icon(icon: const Icon(Icons.check_circle_outline, size: 18), label: const Text("Approve"), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), onPressed: () => _approveRequest(doc)),
                            ],
                          ),
                        if (status == 'approved' && pdfUrl != null)
                          Center(child: ElevatedButton.icon(icon: const Icon(Icons.download), label: const Text("Generate / Download PDF"), onPressed: () async { try { final bytes = await FirebaseStorage.instance.refFromURL(pdfUrl).getData(); if (bytes != null) { await Printing.layoutPdf(onLayout: (_) async => bytes); } } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error fetching PDF: $e"))); } })),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
