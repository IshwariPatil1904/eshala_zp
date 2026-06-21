import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:zp_school/reports/export_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _templateFormKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // ── School Info Controllers ──────────────────────────────────────────────
  final _schoolNameCtrl = TextEditingController();
  final _udiseCodeCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _talukaCtrl = TextEditingController();

  // ── Academic Year Controllers ──────────────────────────────────────────
  final _academicYearCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();

  // ── Certificate Template Controllers ──────────────────────────────────
  final _certHeaderCtrl = TextEditingController();
  final _certSubHeaderCtrl = TextEditingController();
  final _certBodyCtrl = TextEditingController();
  final _certFooterCtrl = TextEditingController();
  final _certTeacherSignLabelCtrl = TextEditingController();
  final _certPrincipalSignLabelCtrl = TextEditingController();
  final _certPlaceCtrl = TextEditingController();
  bool _certShowBorder = true;
  bool _certShowSeal = true;
  String _certBorderColor = 'blue';

  final List<String> _borderColors = ['blue', 'green', 'red', 'black', 'purple'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSettings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [
      _schoolNameCtrl, _udiseCodeCtrl, _addressCtrl, _districtCtrl,
      _talukaCtrl, _academicYearCtrl, _startDateCtrl, _endDateCtrl,
      _certHeaderCtrl, _certSubHeaderCtrl, _certBodyCtrl, _certFooterCtrl,
      _certTeacherSignLabelCtrl, _certPrincipalSignLabelCtrl, _certPlaceCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('school_config')
          .get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        _schoolNameCtrl.text = data['schoolName'] ?? '';
        _udiseCodeCtrl.text  = data['udiseCode'] ?? '';
        _addressCtrl.text    = data['address'] ?? '';
        _districtCtrl.text   = data['district'] ?? '';
        _talukaCtrl.text     = data['taluka'] ?? '';
        _academicYearCtrl.text = data['academicYear'] ?? '';
        _startDateCtrl.text  = data['startDate'] ?? '';
        _endDateCtrl.text    = data['endDate'] ?? '';
      }

      // Load certificate template
      final tmplDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('certificate_template')
          .get();
      if (tmplDoc.exists) {
        final t = tmplDoc.data() as Map<String, dynamic>;
        _certHeaderCtrl.text              = t['header'] ?? '';
        _certSubHeaderCtrl.text           = t['subHeader'] ?? '';
        _certBodyCtrl.text                = t['bodyTemplate'] ?? '';
        _certFooterCtrl.text              = t['footer'] ?? '';
        _certTeacherSignLabelCtrl.text    = t['teacherSignLabel'] ?? 'Class Teacher';
        _certPrincipalSignLabelCtrl.text  = t['principalSignLabel'] ?? 'Principal';
        _certPlaceCtrl.text               = t['place'] ?? '';
        _certShowBorder = t['showBorder'] ?? true;
        _certShowSeal   = t['showSeal'] ?? true;
        _certBorderColor = t['borderColor'] ?? 'blue';
      } else {
        // Defaults
        _certHeaderCtrl.text             = 'ZILLA PARISHAD PRIMARY SCHOOL';
        _certSubHeaderCtrl.text          = '';
        _certBodyCtrl.text               =
            'This is to certify that {{name}} is a bonafide student of '
            'Class {{class}} with Student ID {{saralId}} in our school. '
            'This certificate is issued for the purpose of {{type}}.';
        _certFooterCtrl.text             = 'This certificate is issued as per school records.';
        _certTeacherSignLabelCtrl.text   = 'Class Teacher';
        _certPrincipalSignLabelCtrl.text = 'Principal';
        _certPlaceCtrl.text              = '';
        _certShowBorder = true;
        _certShowSeal   = true;
        _certBorderColor = 'blue';
      }
    } catch (e) {
      debugPrint("Error loading settings: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSchoolSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('settings')
          .doc('school_config')
          .set({
        'schoolName':    _schoolNameCtrl.text.trim(),
        'udiseCode':     _udiseCodeCtrl.text.trim(),
        'address':       _addressCtrl.text.trim(),
        'district':      _districtCtrl.text.trim(),
        'taluka':        _talukaCtrl.text.trim(),
        'academicYear':  _academicYearCtrl.text.trim(),
        'startDate':     _startDateCtrl.text.trim(),
        'endDate':       _endDateCtrl.text.trim(),
        'updatedAt':     FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('School settings saved!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveCertificateTemplate() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('settings')
          .doc('certificate_template')
          .set({
        'header':              _certHeaderCtrl.text.trim(),
        'subHeader':           _certSubHeaderCtrl.text.trim(),
        'bodyTemplate':        _certBodyCtrl.text.trim(),
        'footer':              _certFooterCtrl.text.trim(),
        'teacherSignLabel':    _certTeacherSignLabelCtrl.text.trim(),
        'principalSignLabel':  _certPrincipalSignLabelCtrl.text.trim(),
        'place':               _certPlaceCtrl.text.trim(),
        'showBorder':          _certShowBorder,
        'showSeal':            _certShowSeal,
        'borderColor':         _certBorderColor,
        'updatedAt':           FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('✅ Certificate template saved!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _previewCertificate() async {
    // Build a sample PDF using current template fields
    final pdf = pw.Document();
    final date = DateFormat('dd/MM/yyyy').format(DateTime.now());

    PdfColor borderPdfColor;
    switch (_certBorderColor) {
      case 'green':  borderPdfColor = PdfColors.green800; break;
      case 'red':    borderPdfColor = PdfColors.red800;   break;
      case 'black':  borderPdfColor = PdfColors.black;    break;
      case 'purple': borderPdfColor = PdfColors.purple;   break;
      default:       borderPdfColor = PdfColors.blue800;
    }

    final sampleBody = (_certBodyCtrl.text.isNotEmpty
            ? _certBodyCtrl.text
            : 'This is to certify that {{name}} is a bonafide student.')
        .replaceAll('{{name}}', 'Rahul Patil')
        .replaceAll('{{class}}', '7th')
        .replaceAll('{{saralId}}', 'MH123456')
        .replaceAll('{{studentId}}', 'MH123456')
        .replaceAll('{{type}}', 'Bonafide Certificate');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(36),
            decoration: _certShowBorder
                ? pw.BoxDecoration(
                    border: pw.Border.all(color: borderPdfColor, width: 3))
                : null,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // Header
                pw.Text(
                  _certHeaderCtrl.text.isNotEmpty
                      ? _certHeaderCtrl.text
                      : 'ZILLA PARISHAD PRIMARY SCHOOL',
                  style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: borderPdfColor),
                  textAlign: pw.TextAlign.center,
                ),
                if (_certSubHeaderCtrl.text.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    _certSubHeaderCtrl.text,
                    style: const pw.TextStyle(fontSize: 13),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
                pw.SizedBox(height: 6),
                pw.Divider(color: borderPdfColor, thickness: 1.5),
                pw.SizedBox(height: 16),

                // Certificate type title
                pw.Text(
                  'BONAFIDE CERTIFICATE',
                  style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline),
                ),
                pw.SizedBox(height: 30),

                // Date + Place
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text('Date: $date'),
                ),
                if (_certPlaceCtrl.text.isNotEmpty)
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text('Place: ${_certPlaceCtrl.text}'),
                  ),
                pw.SizedBox(height: 30),

                // Body
                pw.Paragraph(
                  text: sampleBody,
                  style: const pw.TextStyle(fontSize: 15),
                ),

                // Footer note
                if (_certFooterCtrl.text.isNotEmpty) ...[
                  pw.SizedBox(height: 16),
                  pw.Text(
                    _certFooterCtrl.text,
                    style: const pw.TextStyle(fontSize: 11),
                    textAlign: pw.TextAlign.center,
                  ),
                ],

                pw.Spacer(),

                // Seal placeholder
                if (_certShowSeal)
                  pw.Align(
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Container(
                      width: 80,
                      height: 80,
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: borderPdfColor),
                        shape: pw.BoxShape.circle,
                      ),
                      child: pw.Center(
                        child: pw.Text('SEAL',
                            style: pw.TextStyle(
                                fontSize: 10, color: borderPdfColor)),
                      ),
                    ),
                  ),
                pw.SizedBox(height: 10),

                // Signatures
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(children: [
                      pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(
                              border: pw.Border(
                                  bottom: pw.BorderSide()))),
                      pw.Text(
                          _certTeacherSignLabelCtrl.text.isNotEmpty
                              ? _certTeacherSignLabelCtrl.text
                              : 'Class Teacher',
                          style: const pw.TextStyle(fontSize: 12)),
                    ]),
                    pw.Column(children: [
                      pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(
                              border: pw.Border(
                                  bottom: pw.BorderSide()))),
                      pw.Text(
                          _certPrincipalSignLabelCtrl.text.isNotEmpty
                              ? _certPrincipalSignLabelCtrl.text
                              : 'Principal',
                          style: const pw.TextStyle(fontSize: 12)),
                    ]),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    if (mounted) {
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    }
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) ctrl.text = DateFormat('dd/MM/yyyy').format(picked);
  }

  Future<void> _showBackupDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Database Backup"),
        content: const Text("Choose a backup option:"),
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.storage, color: Colors.blue),
                title: const Text("Full JSON Backup"),
                onTap: () {
                  Navigator.pop(context);
                  _performFullBackup();
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, color: Colors.green),
                title: const Text("Monthly PDF Summary"),
                onTap: () {
                  Navigator.pop(context);
                  _performMonthlyBackup();
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Future<void> _performFullBackup() async {
    setState(() => _isLoading = true);
    try {
      final collections = [
        'students', 'users', 'funds_received', 'funds_expenses',
        'certificate_requests'
      ];
      Map<String, dynamic> fullBackup = {};
      for (var col in collections) {
        final snap =
            await FirebaseFirestore.instance.collection(col).get();
        fullBackup[col] = snap.docs.map((d) => d.data()).toList();
      }
      final bytes =
          Uint8List.fromList(utf8.encode(jsonEncode(fullBackup)));
      await Printing.sharePdf(
          bytes: bytes,
          filename:
              'ZP_eShala_Full_Backup_${DateFormat('yyyyMMdd').format(DateTime.now())}.json');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Backup failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _performMonthlyBackup() async {
    setState(() => _isLoading = true);
    try {
      final studentSnap =
          await FirebaseFirestore.instance.collection('students').get();
      final fundSumSnap = await FirebaseFirestore.instance
          .collection('funds_summary')
          .doc('total')
          .get();
      final fundData =
          fundSumSnap.data() as Map<String, dynamic>? ?? {};
      final headers = ['Statistic', 'Value'];
      final data = [
        ['Total Students', studentSnap.docs.length.toString()],
        ['Funds Received', '₹${fundData['total_received'] ?? 0}'],
        ['Funds Spent', '₹${fundData['total_spent'] ?? 0}'],
        ['Available Balance', '₹${fundData['total_available'] ?? 0}'],
        ['Backup Month', DateFormat('MMMM yyyy').format(DateTime.now())],
      ];
      await ExportHelper.exportToPdf(
          title: "Monthly School Summary", headers: headers, data: data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Monthly report failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Settings"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.school), text: "School Info"),
            Tab(icon: Icon(Icons.description), text: "Certificate"),
            Tab(icon: Icon(Icons.backup), text: "Data"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSchoolInfoTab(),
                _buildCertificateTab(),
                _buildDataTab(),
              ],
            ),
    );
  }

  // ── Tab 1: School Info ─────────────────────────────────────────────────
  Widget _buildSchoolInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader("School Information", Icons.school),
            _buildTextField(_schoolNameCtrl, "School Name", Icons.business),
            _buildTextField(_udiseCodeCtrl, "UDISE Code", Icons.fingerprint),
            _buildTextField(_addressCtrl, "Full Address", Icons.location_on,
                maxLines: 2),
            Row(children: [
              Expanded(
                  child: _buildTextField(
                      _districtCtrl, "District", Icons.map)),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildTextField(
                      _talukaCtrl, "Taluka", Icons.explore)),
            ]),
            const SizedBox(height: 20),
            _sectionHeader("Academic Year", Icons.calendar_today),
            _buildTextField(_academicYearCtrl,
                "Current Academic Year (e.g. 2024-25)", Icons.date_range),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _startDateCtrl,
                  readOnly: true,
                  onTap: () => _pickDate(_startDateCtrl),
                  decoration: const InputDecoration(
                      labelText: "Start Date",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.event)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _endDateCtrl,
                  readOnly: true,
                  onTap: () => _pickDate(_endDateCtrl),
                  decoration: const InputDecoration(
                      labelText: "End Date",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.event_available)),
                ),
              ),
            ]),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveSchoolSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade800,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Save School Settings",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Tab 2: Certificate Template ────────────────────────────────────────
  Widget _buildCertificateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader("Certificate Template", Icons.description),

          // Info box
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: const Text(
              'Use placeholders in the body text:\n'
              '  {{name}} — Student name\n'
              '  {{class}} — Class\n'
              '  {{saralId}} — SARAL ID\n'
              '  {{type}} — Certificate type',
              style: TextStyle(fontSize: 13, height: 1.7),
            ),
          ),

          _sectionHeader("Header & Footer", Icons.title),
          _buildFieldRaw(_certHeaderCtrl, "School Header (top of certificate)",
              Icons.corporate_fare),
          _buildFieldRaw(_certSubHeaderCtrl,
              "Sub-header (address / medium etc.)", Icons.subtitles),
          _buildFieldRaw(_certFooterCtrl,
              "Footer note (bottom of certificate)", Icons.wrap_text),

          const SizedBox(height: 8),
          _sectionHeader("Certificate Body", Icons.text_snippet),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextField(
              controller: _certBodyCtrl,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Body text template",
                hintText:
                    'This is to certify that {{name}} is a bonafide student...',
                border: const OutlineInputBorder(),
                prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 56),
                    child: Icon(Icons.article)),
              ),
            ),
          ),

          _sectionHeader("Place & Signatures", Icons.edit),
          _buildFieldRaw(_certPlaceCtrl, "Place (e.g. Pune)", Icons.place),
          Row(children: [
            Expanded(
                child: _buildFieldRaw(_certTeacherSignLabelCtrl,
                    "Teacher signature label", Icons.person)),
            const SizedBox(width: 10),
            Expanded(
                child: _buildFieldRaw(_certPrincipalSignLabelCtrl,
                    "Principal signature label", Icons.manage_accounts)),
          ]),

          const SizedBox(height: 8),
          _sectionHeader("Appearance", Icons.design_services),

          // Border toggle
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: SwitchListTile(
              title: const Text("Show Border",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text("Decorative border around the certificate"),
              value: _certShowBorder,
              activeColor: Colors.blue.shade800,
              onChanged: (v) => setState(() => _certShowBorder = v),
            ),
          ),
          const SizedBox(height: 8),

          // Seal toggle
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: SwitchListTile(
              title: const Text("Show School Seal Placeholder",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text("Circular seal area at bottom-left"),
              value: _certShowSeal,
              activeColor: Colors.blue.shade800,
              onChanged: (v) => setState(() => _certShowSeal = v),
            ),
          ),
          const SizedBox(height: 12),

          // Border color
          Text("Border / Accent Color",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                  fontSize: 15)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: _borderColors.map((colorName) {
              final c = _colorFromName(colorName);
              final selected = _certBorderColor == colorName;
              return GestureDetector(
                onTap: () => setState(() => _certBorderColor = colorName),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? Colors.black87 : Colors.transparent,
                      width: 3,
                    ),
                    boxShadow: selected
                        ? [BoxShadow(color: c.withOpacity(0.4), blurRadius: 8)]
                        : [],
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Action buttons
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.preview),
                label: const Text("Preview PDF"),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: BorderSide(color: Colors.blue.shade800),
                    foregroundColor: Colors.blue.shade800),
                onPressed: _previewCertificate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Save Template"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48)),
                onPressed: _saveCertificateTemplate,
              ),
            ),
          ]),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── Tab 3: Data Management ─────────────────────────────────────────────
  Widget _buildDataTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionHeader("Data Management", Icons.backup),
        _buildActionCard(
          "Backup Database",
          "Export all records to JSON or PDF format.",
          Icons.cloud_download,
          _showBackupDialog,
        ),
        const SizedBox(height: 12),
        _buildActionCard(
          "Monthly PDF Summary",
          "Generate a monthly report with all statistics.",
          Icons.summarize,
          _performMonthlyBackup,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────
  Color _colorFromName(String name) {
    switch (name) {
      case 'green':  return Colors.green.shade800;
      case 'red':    return Colors.red.shade800;
      case 'black':  return Colors.black;
      case 'purple': return Colors.purple;
      default:       return Colors.blue.shade800;
    }
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Icon(icon, color: Colors.blue.shade800),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800)),
      ]),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
      ),
    );
  }

  Widget _buildFieldRaw(TextEditingController ctrl, String label, IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildActionCard(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue.shade800),
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
