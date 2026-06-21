import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Update Student Page — pre-fills all SARAL fields from existing Firestore doc
// ─────────────────────────────────────────────────────────────────────────────
class UpdateStudentPage extends StatefulWidget {
  final String studentId;
  final Map<String, dynamic> currentData;

  const UpdateStudentPage({super.key, required this.studentId, required this.currentData});

  @override
  State<UpdateStudentPage> createState() => _UpdateStudentPageState();
}

class _UpdateStudentPageState extends State<UpdateStudentPage> {
  late Map<String, dynamic> d;
  int _currentStep = 0;
  bool _isLoading  = false;

  // ── Controllers ──────────────────────────────────────────────────────────
  late final TextEditingController _nameCtrl, _aadhaarCtrl, _dobCtrl;
  late String _gender, _motherTongue, _category, _bloodGroup;
  late final TextEditingController _religionCtrl, _casteCtrl;

  late final TextEditingController _fatherNameCtrl, _motherNameCtrl, _guardianCtrl;
  late final TextEditingController _occupationCtrl, _incomeCtrl, _bplCardCtrl;
  late String _bplStatus, _minorityStatus;

  late final TextEditingController _houseNoCtrl, _villageCtrl, _talukaCtrl;
  late final TextEditingController _districtCtrl, _pincodeCtrl, _mobileCtrl, _mobile2Ctrl;

  late final TextEditingController _saralIdCtrl, _penCtrl, _admDateCtrl;
  late String _studentType, _medium;
  late final TextEditingController _prevSchoolCtrl, _entryStdCtrl;
  late final TextEditingController _classCtrl, _divisionCtrl, _prevPercentCtrl;

  late final TextEditingController _bankHolderCtrl, _bankNameCtrl, _accountCtrl, _ifscCtrl;

  late String _cwsnStatus, _disabilityType;
  late final TextEditingController _disabilityPctCtrl, _heightCtrl, _weightCtrl;

  @override
  void initState() {
    super.initState();
    d = widget.currentData;

    // Section 1
    _nameCtrl       = TextEditingController(text: d['name'] ?? '');
    _aadhaarCtrl    = TextEditingController(text: d['aadhaarNumber'] ?? '');
    _dobCtrl        = TextEditingController(text: d['dob'] ?? '');
    _gender         = _pick(d['gender'], ['Male', 'Female', 'Transgender']);
    _motherTongue   = _pick(d['motherTongue'], ['Marathi', 'Hindi', 'Urdu', 'English', 'Kannada', 'Telugu', 'Tamil', 'Gujarati', 'Other']);
    _religionCtrl   = TextEditingController(text: d['religion'] ?? '');
    _casteCtrl      = TextEditingController(text: d['caste'] ?? '');
    _category       = _pick(d['category'], ['Open', 'SC', 'ST', 'OBC', 'VJNT', 'SBC']);
    _bloodGroup     = _pick(d['bloodGroup'], ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']);

    // Section 2
    _fatherNameCtrl = TextEditingController(text: d['fatherName'] ?? '');
    _motherNameCtrl = TextEditingController(text: d['motherName'] ?? '');
    _guardianCtrl   = TextEditingController(text: d['guardianName'] ?? '');
    _occupationCtrl = TextEditingController(text: d['parentOccupation'] ?? '');
    _incomeCtrl     = TextEditingController(text: d['annualIncome'] ?? '');
    _bplStatus      = _pick(d['bplStatus'], ['No', 'Yes']);
    _bplCardCtrl    = TextEditingController(text: d['bplCardNumber'] ?? '');
    _minorityStatus = _pick(d['minorityStatus'], ['None', 'Linguistic Minority', 'Religious Minority']);

    // Section 3
    _houseNoCtrl  = TextEditingController(text: d['houseNo'] ?? '');
    _villageCtrl  = TextEditingController(text: d['village'] ?? '');
    _talukaCtrl   = TextEditingController(text: d['taluka'] ?? '');
    _districtCtrl = TextEditingController(text: d['district'] ?? '');
    _pincodeCtrl  = TextEditingController(text: d['pincode'] ?? '');
    _mobileCtrl   = TextEditingController(text: d['phone'] ?? '');
    _mobile2Ctrl  = TextEditingController(text: d['phone2'] ?? '');

    // Section 4
    _saralIdCtrl   = TextEditingController(text: d['saralId'] ?? '');
    _penCtrl       = TextEditingController(text: d['penNumber'] ?? '');
    _admDateCtrl   = TextEditingController(text: d['admissionDate'] ?? '');
    _studentType   = _pick(d['studentType'], ['Fresh', 'Transfer', 'Repeater']);
    _prevSchoolCtrl = TextEditingController(text: d['previousSchool'] ?? '');
    _entryStdCtrl  = TextEditingController(text: d['entryStandard'] ?? '');
    _classCtrl     = TextEditingController(text: d['class'] ?? '');
    _divisionCtrl  = TextEditingController(text: d['division'] ?? '');
    _medium        = _pick(d['medium'], ['Marathi', 'English', 'Semi-English', 'Urdu']);
    _prevPercentCtrl = TextEditingController(text: d['prevYearPercentage'] ?? '');

    // Section 5
    _bankHolderCtrl = TextEditingController(text: d['bankAccountHolder'] ?? '');
    _bankNameCtrl   = TextEditingController(text: d['bankName'] ?? '');
    _accountCtrl    = TextEditingController(text: d['bankAccountNumber'] ?? '');
    _ifscCtrl       = TextEditingController(text: d['ifscCode'] ?? '');

    // Section 6
    _cwsnStatus      = _pick(d['cwsnStatus'], ['No', 'Yes']);
    _disabilityType  = _pick(d['disabilityType'], [
      'None', 'Blindness', 'Low Vision', 'Hearing Impairment', 'Locomotor Disability',
      'Intellectual Disability', 'Autism Spectrum Disorder', 'Mental Illness',
      'Cerebral Palsy', 'Speech & Language Disability', 'Multiple Disabilities', 'Other',
    ]);
    _disabilityPctCtrl = TextEditingController(text: d['disabilityPercentage'] ?? '');
    _heightCtrl        = TextEditingController(text: d['height'] ?? '');
    _weightCtrl        = TextEditingController(text: d['weight'] ?? '');
  }

  /// Returns value if it exists in the list, else first item.
  String _pick(dynamic val, List<String> list) =>
      list.contains(val?.toString()) ? val.toString() : list.first;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _aadhaarCtrl, _dobCtrl, _religionCtrl, _casteCtrl,
      _fatherNameCtrl, _motherNameCtrl, _guardianCtrl, _occupationCtrl, _incomeCtrl, _bplCardCtrl,
      _houseNoCtrl, _villageCtrl, _talukaCtrl, _districtCtrl, _pincodeCtrl, _mobileCtrl, _mobile2Ctrl,
      _saralIdCtrl, _penCtrl, _admDateCtrl, _prevSchoolCtrl, _entryStdCtrl, _classCtrl, _divisionCtrl, _prevPercentCtrl,
      _bankHolderCtrl, _bankNameCtrl, _accountCtrl, _ifscCtrl,
      _disabilityPctCtrl, _heightCtrl, _weightCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final d = await showDatePicker(
      context: context, initialDate: DateTime.now(),
      firstDate: DateTime(1990), lastDate: DateTime.now(),
    );
    if (d != null) ctrl.text = DateFormat('dd/MM/yyyy').format(d);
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

  Future<void> _updateStudent() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('students').doc(widget.studentId).update({
        'name': _nameCtrl.text.trim(), 'aadhaarNumber': _aadhaarCtrl.text.trim(),
        'dob': _dobCtrl.text.trim(), 'gender': _gender, 'motherTongue': _motherTongue,
        'religion': _religionCtrl.text.trim(), 'caste': _casteCtrl.text.trim(),
        'category': _category, 'bloodGroup': _bloodGroup,
        'fatherName': _fatherNameCtrl.text.trim(), 'motherName': _motherNameCtrl.text.trim(),
        'guardianName': _guardianCtrl.text.trim(), 'parentOccupation': _occupationCtrl.text.trim(),
        'annualIncome': _incomeCtrl.text.trim(), 'bplStatus': _bplStatus,
        'bplCardNumber': _bplCardCtrl.text.trim(), 'minorityStatus': _minorityStatus,
        'houseNo': _houseNoCtrl.text.trim(), 'village': _villageCtrl.text.trim(),
        'taluka': _talukaCtrl.text.trim(), 'district': _districtCtrl.text.trim(),
        'pincode': _pincodeCtrl.text.trim(), 'phone': _mobileCtrl.text.trim(),
        'phone2': _mobile2Ctrl.text.trim(),
        'saralId': _saralIdCtrl.text.trim(), 'penNumber': _penCtrl.text.trim(),
        'admissionDate': _admDateCtrl.text.trim(), 'studentType': _studentType,
        'previousSchool': _prevSchoolCtrl.text.trim(), 'entryStandard': _entryStdCtrl.text.trim(),
        'class': _classCtrl.text.trim(), 'division': _divisionCtrl.text.trim(),
        'medium': _medium, 'prevYearPercentage': _prevPercentCtrl.text.trim(),
        'bankAccountHolder': _bankHolderCtrl.text.trim(), 'bankName': _bankNameCtrl.text.trim(),
        'bankAccountNumber': _accountCtrl.text.trim(), 'ifscCode': _ifscCtrl.text.trim(),
        'cwsnStatus': _cwsnStatus, 'disabilityType': _disabilityType,
        'disabilityPercentage': _disabilityPctCtrl.text.trim(),
        'height': _heightCtrl.text.trim(), 'weight': _weightCtrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      await _logAction("Student Updated", "Students", "Updated student: ${_nameCtrl.text.trim()} (ID: ${widget.studentId})");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Student updated successfully!'),
          backgroundColor: Colors.green, behavior: SnackBarBehavior.floating,
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Student'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: const Color(0xFF1565C0)),
        ),
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < 5) setState(() => _currentStep++); else _updateStudent();
          },
          onStepCancel: () { if (_currentStep > 0) setState(() => _currentStep--); },
          onStepTapped: (s) => setState(() => _currentStep = s),
          controlsBuilder: (context, details) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(_currentStep < 5 ? 'Next' : (_isLoading ? 'Saving...' : 'Update Student')),
              ),
              const SizedBox(width: 12),
              if (_currentStep > 0)
                OutlinedButton(onPressed: details.onStepCancel, child: const Text('Back')),
            ]),
          ),
          steps: [
            _step(0, 'General Profile', Icons.person, _buildSection1()),
            _step(1, 'Family Details', Icons.family_restroom, _buildSection2()),
            _step(2, 'Contact & Address', Icons.location_on, _buildSection3()),
            _step(3, 'Academic (SARAL)', Icons.school, _buildSection4()),
            _step(4, 'Bank Details', Icons.account_balance, _buildSection5()),
            _step(5, 'Health & CWSN', Icons.health_and_safety, _buildSection6()),
          ],
        ),
      ),
    );
  }

  Step _step(int i, String title, IconData icon, Widget content) => Step(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    isActive: _currentStep >= i,
    state: _currentStep > i ? StepState.complete : StepState.indexed,
    content: content,
  );

  Widget _buildSection1() => Column(children: [
    _tf(_nameCtrl, 'Full Name (Aadhaar)', Icons.person),
    _tf(_aadhaarCtrl, 'Aadhaar Number', Icons.credit_card,
        inputType: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)]),
    _dateTF(_dobCtrl, 'Date of Birth'),
    _dd('Gender', _gender, ['Male', 'Female', 'Transgender'], (v) => setState(() => _gender = v!), Icons.wc),
    _dd('Mother Tongue', _motherTongue,
        ['Marathi', 'Hindi', 'Urdu', 'English', 'Kannada', 'Telugu', 'Tamil', 'Gujarati', 'Other'],
        (v) => setState(() => _motherTongue = v!), Icons.language),
    _tf(_religionCtrl, 'Religion', Icons.temple_hindu),
    _tf(_casteCtrl, 'Caste', Icons.group),
    _dd('Category', _category, ['Open', 'SC', 'ST', 'OBC', 'VJNT', 'SBC'],
        (v) => setState(() => _category = v!), Icons.category),
    _dd('Blood Group', _bloodGroup, ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
        (v) => setState(() => _bloodGroup = v!), Icons.bloodtype),
  ]);

  Widget _buildSection2() => Column(children: [
    _tf(_fatherNameCtrl, "Father's Name", Icons.man),
    _tf(_motherNameCtrl, "Mother's Name", Icons.woman),
    _tf(_guardianCtrl, "Guardian's Name", Icons.supervisor_account),
    _tf(_occupationCtrl, 'Occupation', Icons.work),
    _tf(_incomeCtrl, 'Annual Income (₹)', Icons.currency_rupee, inputType: TextInputType.number),
    _dd('BPL Status', _bplStatus, ['No', 'Yes'], (v) => setState(() => _bplStatus = v!), Icons.card_membership),
    if (_bplStatus == 'Yes') _tf(_bplCardCtrl, 'BPL Card Number', Icons.credit_card),
    _dd('Minority Status', _minorityStatus, ['None', 'Linguistic Minority', 'Religious Minority'],
        (v) => setState(() => _minorityStatus = v!), Icons.groups),
  ]);

  Widget _buildSection3() => Column(children: [
    _tf(_houseNoCtrl, 'House No. / Building', Icons.home),
    _tf(_villageCtrl, 'Village / Town', Icons.location_city),
    _tf(_talukaCtrl, 'Taluka', Icons.map),
    _tf(_districtCtrl, 'District', Icons.place),
    _tf(_pincodeCtrl, 'Pincode', Icons.pin,
        inputType: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)]),
    _tf(_mobileCtrl, 'Primary Mobile', Icons.phone, inputType: TextInputType.phone),
    _tf(_mobile2Ctrl, 'Secondary Mobile', Icons.phone_android, inputType: TextInputType.phone),
  ]);

  Widget _buildSection4() => Column(children: [
    _tf(_saralIdCtrl, 'SARAL ID (19-digit)', Icons.fingerprint,
        inputType: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(19)]),
    _tf(_penCtrl, 'PEN Number', Icons.numbers, inputType: TextInputType.number),
    _dateTF(_admDateCtrl, 'Admission Date'),
    _dd('Student Type', _studentType, ['Fresh', 'Transfer', 'Repeater'],
        (v) => setState(() => _studentType = v!), Icons.transfer_within_a_station),
    if (_studentType == 'Transfer') _tf(_prevSchoolCtrl, 'Previous School', Icons.school),
    _tf(_entryStdCtrl, 'Entry Standard', Icons.looks_one, inputType: TextInputType.number),
    _tf(_classCtrl, 'Current Class', Icons.class_, inputType: TextInputType.number),
    _tf(_divisionCtrl, 'Division', Icons.widgets),
    _dd('Medium', _medium, ['Marathi', 'English', 'Semi-English', 'Urdu'],
        (v) => setState(() => _medium = v!), Icons.menu_book),
    _tf(_prevPercentCtrl, 'Previous Year %', Icons.percent, inputType: TextInputType.number),
  ]);

  Widget _buildSection5() => Column(children: [
    _tf(_bankHolderCtrl, 'Account Holder Name', Icons.person),
    _tf(_bankNameCtrl, 'Bank Name', Icons.account_balance),
    _tf(_accountCtrl, 'Account Number', Icons.credit_card, inputType: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly]),
    _tf(_ifscCtrl, 'IFSC Code', Icons.qr_code),
  ]);

  Widget _buildSection6() => Column(children: [
    _dd('CWSN Status', _cwsnStatus, ['No', 'Yes'],
        (v) => setState(() => _cwsnStatus = v!), Icons.accessibility_new),
    if (_cwsnStatus == 'Yes') ...[
      _dd('Disability Type', _disabilityType, [
        'None', 'Blindness', 'Low Vision', 'Hearing Impairment', 'Locomotor Disability',
        'Intellectual Disability', 'Autism Spectrum Disorder', 'Mental Illness',
        'Cerebral Palsy', 'Speech & Language Disability', 'Multiple Disabilities', 'Other',
      ], (v) => setState(() => _disabilityType = v!), Icons.accessible),
      _tf(_disabilityPctCtrl, 'Disability %', Icons.percent, inputType: TextInputType.number),
    ],
    _tf(_heightCtrl, 'Height (cm)', Icons.height, inputType: TextInputType.number),
    _tf(_weightCtrl, 'Weight (kg)', Icons.monitor_weight, inputType: TextInputType.number),
  ]);

  // ── Reusable form widgets ─────────────────────────────────────────────────
  Widget _tf(TextEditingController c, String label, IconData icon,
      {TextInputType inputType = TextInputType.text, List<TextInputFormatter>? formatters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c, keyboardType: inputType, inputFormatters: formatters,
        decoration: InputDecoration(
          labelText: label, prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _dateTF(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c, readOnly: true, onTap: () => _pickDate(c),
      decoration: InputDecoration(
        labelText: label, prefixIcon: const Icon(Icons.calendar_today, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    ),
  );

  Widget _dd(String label, String val, List<String> items,
      void Function(String?) onChange, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: val, isExpanded: true,
        decoration: InputDecoration(
          labelText: label, prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChange,
      ),
    );
  }
}
