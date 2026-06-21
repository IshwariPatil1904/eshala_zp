import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Fund Type Metadata
// ─────────────────────────────────────────────────────────────────────────────
class FundTypeInfo {
  final String name;
  final String category;
  final String source;
  final String purpose;
  final String eligibility;
  final String typicalRange;

  const FundTypeInfo({
    required this.name,
    required this.category,
    required this.source,
    required this.purpose,
    required this.eligibility,
    required this.typicalRange,
  });
}

const List<FundTypeInfo> kFundTypes = [
  FundTypeInfo(
    name: 'Samagra Shiksha Abhiyan (SSA)',
    category: 'Infrastructure',
    source: 'Central + State Government',
    purpose: 'Infrastructure improvement, quality enhancement & teacher training',
    eligibility: 'All ZP schools with valid UDISE code',
    typicalRange: '₹50,000 – ₹10,00,000',
  ),
  FundTypeInfo(
    name: 'Mid-Day Meal Scheme',
    category: 'Welfare',
    source: 'Ministry of Education, GoI',
    purpose: 'Provide nutritious lunch to enrolled students every school day',
    eligibility: 'All students enrolled in Class 1–8',
    typicalRange: 'Per-student daily allocation',
  ),
  FundTypeInfo(
    name: 'School Maintenance Grant',
    category: 'Maintenance',
    source: 'Zilla Parishad / State Government',
    purpose: 'Building repairs, electrical, plumbing & routine maintenance',
    eligibility: 'ZP schools with structural maintenance needs',
    typicalRange: '₹10,000 – ₹50,000',
  ),
  FundTypeInfo(
    name: 'School Development Grant',
    category: 'Development',
    source: 'State Government',
    purpose: 'Teaching aids, sports equipment, library & school events',
    eligibility: 'All ZP primary & upper-primary schools',
    typicalRange: '₹25,000 – ₹2,00,000',
  ),
  FundTypeInfo(
    name: 'Digital Education Initiative',
    category: 'Digital',
    source: 'MahaIT / Central Scheme',
    purpose: 'Smart classrooms, projectors, computer labs & internet connectivity',
    eligibility: 'Schools with minimum 100 students & electricity connection',
    typicalRange: '₹50,000 – ₹5,00,000',
  ),
  FundTypeInfo(
    name: 'Scholarship Fund (SC/ST/OBC)',
    category: 'Scholarship',
    source: 'Social Justice & Special Assistance Dept.',
    purpose: 'Financial support for students from reserved categories',
    eligibility: 'SC/ST/OBC students with income certificate',
    typicalRange: '₹500 – ₹5,00,000 per student per year',
  ),
  FundTypeInfo(
    name: 'Girls Education Fund',
    category: 'Girls Welfare',
    source: 'State Women & Child Development Dept.',
    purpose: 'Incentivise girl child education, provide uniforms & stationery',
    eligibility: 'Girl students in Class 1–10',
    typicalRange: '₹5,000 – ₹50,000',
  ),
  FundTypeInfo(
    name: 'Infrastructure Development Fund',
    category: 'Infrastructure',
    source: 'MLA/MP Local Area Development Fund',
    purpose: 'New classrooms, toilets, boundary walls & compound',
    eligibility: 'Schools with approved project plans from ZP',
    typicalRange: '₹1,00,000 – ₹20,00,000',
  ),
  FundTypeInfo(
    name: 'Teacher Training Fund',
    category: 'Training',
    source: 'DIET / State Education Dept.',
    purpose: 'Professional development workshops, subject training & seminars',
    eligibility: 'Permanent & contractual teachers of ZP schools',
    typicalRange: '₹10,000 – ₹1,00,000',
  ),
  FundTypeInfo(
    name: 'Special Needs Education Fund (CWSN)',
    category: 'Inclusive Education',
    source: 'RPWD / Samagra Shiksha',
    purpose: 'Assistive devices, resource teachers & barrier-free infrastructure',
    eligibility: 'Schools with enrolled CWSN students',
    typicalRange: '₹20,000 – ₹3,00,000',
  ),
];

const List<String> kExpenseCategories = [
  'Infrastructure / Construction',
  'Furniture & Equipment',
  'Mid-Day Meal',
  'Books & Stationery',
  'Digital & Technology',
  'Salary / Honorarium',
  'Scholarship Disbursement',
  'Maintenance & Repairs',
  'Training & Development',
  'Special Needs Support',
  'Other',
];

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
String _fmt(double v) => '₹${NumberFormat('#,##,###').format(v)}';

// ─────────────────────────────────────────────────────────────────────────────
// FundsPage — Main Widget
// ─────────────────────────────────────────────────────────────────────────────
class FundsPage extends StatefulWidget {
  final bool isReadOnly;
  const FundsPage({super.key, this.isReadOnly = false});
  @override
  State<FundsPage> createState() => _FundsPageState();
}

class _FundsPageState extends State<FundsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // ── Add Fund controllers ─────────────────────────────────────────────────
  int _selectedFundIndex = 0;
  final _fundIdCtrl       = TextEditingController();
  final _fundAmountCtrl   = TextEditingController();
  final _issuedByCtrl     = TextEditingController();
  final _issueDateCtrl    = TextEditingController();
  final _expiryDateCtrl   = TextEditingController();
  final _fundRemarksCtrl  = TextEditingController();
  String _fundStatus      = 'Active';

  // ── Add Expense controllers ──────────────────────────────────────────────
  final _expPurposeCtrl  = TextEditingController();
  final _expAmountCtrl   = TextEditingController();
  final _expBillNoCtrl   = TextEditingController();
  final _expVendorCtrl   = TextEditingController();
  final _expBillDateCtrl = TextEditingController();
  String _expCategory    = kExpenseCategories[0];

  XFile? _pickedBill;
  bool _isLoading = false;

  // ── Dispose ──────────────────────────────────────────────────────────────
  @override
  void dispose() {
    for (final c in [
      _fundIdCtrl, _fundAmountCtrl, _issuedByCtrl, _issueDateCtrl,
      _expiryDateCtrl, _fundRemarksCtrl, _expPurposeCtrl, _expAmountCtrl,
      _expBillNoCtrl, _expVendorCtrl, _expBillDateCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Actions
  // ─────────────────────────────────────────────────────────────────────────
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

  Future<void> _pickBillImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (img != null) setState(() => _pickedBill = img);
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );
    if (picked != null) ctrl.text = DateFormat('dd/MM/yyyy').format(picked);
  }

  Future<void> _submitFund() async {
    final info = kFundTypes[_selectedFundIndex];
    if (_fundAmountCtrl.text.isEmpty) {
      _snack('Please enter the fund amount', isError: true);
      return;
    }
    final val = double.tryParse(_fundAmountCtrl.text) ?? 0;
    if (val <= 0) { _snack('Amount must be greater than 0', isError: true); return; }

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    try {
      final batch = _firestore.batch();
      final fundRef = _firestore.collection('funds_received').doc();
      final summaryRef = _firestore.collection('funds_summary').doc('total');

      batch.set(fundRef, {
        'fundName'      : info.name,
        'schemeType'    : info.name, 
        'fundId'        : _fundIdCtrl.text.trim(),
        'category'      : info.category,
        'source'        : info.source,
        'purpose'       : info.purpose,
        'amount'        : val,
        'issuedBy'      : _issuedByCtrl.text.trim(),
        'issueDate'     : _issueDateCtrl.text.trim(),
        'expiryDate'    : _expiryDateCtrl.text.trim(),
        'status'        : _fundStatus,
        'remarks'       : _fundRemarksCtrl.text.trim(),
        'createdBy'     : user?.uid ?? 'unknown',
        'createdAt'     : FieldValue.serverTimestamp(),
      });
      
      // Update running totals
      batch.set(summaryRef, {
        'total_received': FieldValue.increment(val),
        'total_available': FieldValue.increment(val),
      }, SetOptions(merge: true));

      await batch.commit();
      await _logAction("Fund Added", "Funds", "Received ₹$val for ${info.name}");
      
      _fundAmountCtrl.clear();
      _snack('✅ Fund received successfully!');
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitExpense() async {
    if (_expAmountCtrl.text.isEmpty || _expPurposeCtrl.text.isEmpty) {
      _snack('Please fill Purpose and Amount', isError: true);
      return;
    }
    final val = double.tryParse(_expAmountCtrl.text) ?? 0;
    if (val <= 0) { _snack('Amount must be greater than 0', isError: true); return; }

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    try {
      // Balance check
      final snap = await _firestore.collection('funds_summary').doc('total').get();
      final available = (snap.data()?['total_available'] ?? 0).toDouble();

      if (val > available) {
        setState(() => _isLoading = false);
        _snack('Insufficient funds!', isError: true);
        return;
      }

      String? imageUrl;
      if (_pickedBill != null) {
        final ref = _storage.ref().child('fund_bills/bill_${DateTime.now().millisecondsSinceEpoch}.jpg');
        final bytes = await _pickedBill!.readAsBytes();
        await ref.putData(bytes);
        imageUrl = await ref.getDownloadURL();
      }

      final batch = _firestore.batch();
      final expRef = _firestore.collection('funds_expenses').doc();
      final summaryRef = _firestore.collection('funds_summary').doc('total');

      batch.set(expRef, {
        'purpose'   : _expPurposeCtrl.text.trim(),
        'amount'    : val,
        'billNo'    : _expBillNoCtrl.text.trim(),
        'vendor'    : _expVendorCtrl.text.trim(),
        'category'  : _expCategory,
        'billDate'  : _expBillDateCtrl.text.trim(),
        'billImageUrl' : imageUrl,
        'createdBy' : user?.uid ?? 'unknown',
        'createdAt' : FieldValue.serverTimestamp(),
      });
      
      // Update running totals
      batch.set(summaryRef, {
        'total_available' : FieldValue.increment(-val),
        'total_spent'     : FieldValue.increment(val),
      }, SetOptions(merge: true));

      await batch.commit();
      await _logAction("Expense Added", "Funds", "Spent ₹$val for ${_expPurposeCtrl.text.trim()}");

      _expPurposeCtrl.clear();
      _expAmountCtrl.clear();
      setState(() { _pickedBill = null; _isLoading = false; });
      _snack('✅ Expense recorded!');
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      _snack('Error: $e', isError: true);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    int tabCount = widget.isReadOnly ? 3 : 5;
    
    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isReadOnly ? 'Funds Summary' : 'Funds Management',
            style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1565C0),
          elevation: 0,
          surfaceTintColor: Colors.white,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: const Color(0xFF1565C0),
            indicatorWeight: 3,
            labelColor: const Color(0xFF1565C0),
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
            dividerColor: Colors.grey.shade200,
            tabs: [
              const Tab(text: 'Summary'),
              if (!widget.isReadOnly) const Tab(text: 'Add Fund'),
              const Tab(text: 'View Funds'),
              if (!widget.isReadOnly) const Tab(text: 'Add Expense'),
              const Tab(text: 'Expenses'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCentered(_buildSummaryTab()),
            if (!widget.isReadOnly) _buildCentered(_buildAddFundTab()),
            _buildCentered(_buildViewFundsTab()),
            if (!widget.isReadOnly) _buildCentered(_buildAddExpenseTab()),
            _buildCentered(_buildViewExpensesTab()),
          ],
        ),
      ),
    );
  }

  Widget _buildCentered(Widget child) {
    return Center(child: SizedBox(width: 600, child: child));
  }

  Widget _buildSummaryTab() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('funds_summary').doc('total').snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data() as Map<String, dynamic>? ?? {};
        final double received = (data['total_received'] ?? 0).toDouble();
        final double spent = (data['total_spent'] ?? 0).toDouble();
        final double avail = received - spent; 

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _summaryCard('Total Funds Received', received, const Color(0xFF1565C0), Icons.account_balance),
            const SizedBox(height: 12),
            _summaryCard('Total Expenses', spent, Colors.red.shade700, Icons.shopping_cart),
            const SizedBox(height: 12),
            _summaryCard('Available Balance', avail, const Color(0xFF2E7D32), Icons.savings),
          ],
        );
      },
    );
  }

  Widget _summaryCard(String title, double amount, Color color, IconData icon) {
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), 
        side: BorderSide(color: color.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(_fmt(amount), style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFundTab() {
    final info = kFundTypes[_selectedFundIndex];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField<int>(
          value: _selectedFundIndex,
          decoration: const InputDecoration(labelText: 'Fund Scheme Type', border: OutlineInputBorder()),
          items: List.generate(kFundTypes.length, (i) => DropdownMenuItem(value: i, child: Text(kFundTypes[i].name))),
          onChanged: (v) => setState(() => _selectedFundIndex = v!),
        ),
        const SizedBox(height: 16),
        _buildInfoBox(info),
        _textField(_fundIdCtrl, 'Fund ID (Reference No.)'),
        _textField(_fundAmountCtrl, 'Amount Received (₹)', kb: TextInputType.number),
        _textField(_issuedByCtrl, 'Issued By (e.g. ZP Authority)'),
        Row(children: [
          Expanded(child: _dateField(_issueDateCtrl, 'Issue Date')),
          const SizedBox(width: 12),
          Expanded(child: _dateField(_expiryDateCtrl, 'Expiry Date')),
        ]),
        const SizedBox(height: 24),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
          onPressed: _isLoading ? null : _submitFund,
          child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Receive Fund'),
        ),
      ],
    );
  }

  Widget _buildInfoBox(FundTypeInfo info) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Category: ${info.category}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
        Text('Purpose: ${info.purpose}', style: const TextStyle(fontSize: 12)),
        Text('Typical Range: ${info.typicalRange}', style: const TextStyle(fontSize: 12, color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildViewFundsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('funds_received').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.docs.isEmpty) return const Center(child: Text("No funds received yet."));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.docs.length,
          itemBuilder: (context, i) {
            final d = snap.data!.docs[i].data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(d['fundName'] ?? 'Fund', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Issued By: ${d['issuedBy']}\nDate: ${d['issueDate']}'),
                isThreeLine: true,
                trailing: Text(_fmt((d['amount'] ?? 0).toDouble()), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAddExpenseTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _textField(_expPurposeCtrl, 'Purpose of Expense'),
        _textField(_expAmountCtrl, 'Amount Spent (₹)', kb: TextInputType.number),
        _textField(_expBillNoCtrl, 'Bill Number'),
        _textField(_expVendorCtrl, 'Vendor Name'),
        DropdownButtonFormField<String>(
          value: _expCategory,
          decoration: const InputDecoration(labelText: 'Expense Category', border: OutlineInputBorder()),
          items: kExpenseCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _expCategory = v!),
        ),
        const SizedBox(height: 16),
        _dateField(_expBillDateCtrl, 'Bill Date'),
        const SizedBox(height: 16),
        _imagePicker(),
        const SizedBox(height: 24),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
          onPressed: _isLoading ? null : _submitExpense,
          child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Record Expense'),
        ),
      ],
    );
  }

  Widget _buildViewExpensesTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('funds_expenses').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.docs.isEmpty) return const Center(child: Text("No expenses recorded yet."));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.docs.length,
          itemBuilder: (context, i) {
            final d = snap.data!.docs[i].data() as Map<String, dynamic>;
            final billImg = d['billImageUrl'] ?? d['billImage'];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: billImg != null 
                  ? GestureDetector(
                      onTap: () => _showImagePreview(billImg),
                      child: Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(image: NetworkImage(billImg), fit: BoxFit.cover),
                        ),
                      ),
                    )
                  : const Icon(Icons.receipt, size: 40),
                title: Text(d['purpose'] ?? 'Expense', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Bill No: ${d['billNo']}\nCategory: ${d['category']}'),
                isThreeLine: true,
                trailing: Text('-${_fmt((d['amount'] ?? 0).toDouble())}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            );
          },
        );
      },
    );
  }

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(url, fit: BoxFit.contain),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
          ],
        ),
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String label, {TextInputType kb = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(controller: ctrl, keyboardType: kb, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())),
    );
  }

  Widget _dateField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      readOnly: true,
      onTap: () => _pickDate(ctrl),
      decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_today, size: 18), border: const OutlineInputBorder()),
    );
  }

  Widget _imagePicker() {
    return GestureDetector(
      onTap: _pickBillImage,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.shade50
        ),
        child: _pickedBill != null 
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 40), Text('Bill Image Selected', style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold))]))
          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, color: Colors.grey, size: 30), SizedBox(height: 8), Text('Upload Bill / Receipt Image', style: TextStyle(color: Colors.grey))]),
      ),
    );
  }
}
