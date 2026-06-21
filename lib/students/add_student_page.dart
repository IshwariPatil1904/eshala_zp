import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SARAL-Compliant Add Student Page (6-section stepper)
// ─────────────────────────────────────────────────────────────────────────────
class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});
  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  bool _isLoading = false;

  // ── SECTION 1: General Profile ────────────────────────────────────────────
  final _nameCtrl        = TextEditingController();
  final _aadhaarCtrl     = TextEditingController();
  final _dobCtrl         = TextEditingController();
  String _gender         = 'Male';
  String _motherTongue   = 'Marathi';
  final _religionCtrl    = TextEditingController();
  final _casteCtrl       = TextEditingController();
  String _category       = 'Open';
  String _bloodGroup     = 'O+';

  // ── SECTION 2: Family & Socio-Economic ───────────────────────────────────
  final _fatherNameCtrl  = TextEditingController();
  final _motherNameCtrl  = TextEditingController();
  final _guardianCtrl    = TextEditingController();
  final _occupationCtrl  = TextEditingController();
  final _incomeCtrl      = TextEditingController();
  String _bplStatus      = 'No';
  final _bplCardCtrl     = TextEditingController();
  String _minorityStatus = 'None';

  // ── SECTION 3: Contact & Address ─────────────────────────────────────────
  final _houseNoCtrl     = TextEditingController();
  final _villageCtrl     = TextEditingController();
  final _talukaCtrl      = TextEditingController();
  final _districtCtrl    = TextEditingController();
  final _pincodeCtrl     = TextEditingController();
  final _mobileCtrl      = TextEditingController();
  final _mobile2Ctrl     = TextEditingController();

  // ── SECTION 4: Academic (SARAL) ──────────────────────────────────────────
  final _saralIdCtrl     = TextEditingController();
  final _penCtrl         = TextEditingController();
  final _admDateCtrl     = TextEditingController();
  String _studentType    = 'Fresh';
  final _prevSchoolCtrl  = TextEditingController();
  final _entryStdCtrl    = TextEditingController();
  String _medium         = 'Marathi';
  final _classCtrl       = TextEditingController();
  final _divisionCtrl    = TextEditingController();
  final _prevPercentCtrl = TextEditingController();

  // ── SECTION 5: Bank Details ───────────────────────────────────────────────
  final _bankHolderCtrl  = TextEditingController();
  final _bankNameCtrl    = TextEditingController();
  final _accountCtrl     = TextEditingController();
  final _ifscCtrl        = TextEditingController();

  // ── SECTION 6: Health & CWSN ─────────────────────────────────────────────
  String _cwsnStatus     = 'No';
  String _disabilityType = 'None';
  final _disabilityPctCtrl = TextEditingController();
  final _heightCtrl      = TextEditingController();
  final _weightCtrl      = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _aadhaarCtrl, _dobCtrl, _religionCtrl, _casteCtrl,
      _fatherNameCtrl, _motherNameCtrl, _guardianCtrl, _occupationCtrl,
      _incomeCtrl, _bplCardCtrl, _houseNoCtrl, _villageCtrl, _talukaCtrl,
      _districtCtrl, _pincodeCtrl, _mobileCtrl, _mobile2Ctrl,
      _saralIdCtrl, _penCtrl, _admDateCtrl, _prevSchoolCtrl, _entryStdCtrl,
      _classCtrl, _divisionCtrl, _prevPercentCtrl,
      _bankHolderCtrl, _bankNameCtrl, _accountCtrl, _ifscCtrl,
      _disabilityPctCtrl, _heightCtrl, _weightCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2010),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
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

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Please fix validation errors in the form'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    try {
      final studentData = {
        // Extended Fields
        'fullName': _nameCtrl.text.trim(),
        'saralId': _saralIdCtrl.text.trim(),
        'pen': _penCtrl.text.trim(),
        'aadhaar': _aadhaarCtrl.text.trim(),
        'gender': _gender,
        'caste': _casteCtrl.text.trim(),
        'category': _category,
        'religion': _religionCtrl.text.trim(),
        'dob': _dobCtrl.text.trim(),
        'class': _classCtrl.text.trim(),
        'division': _divisionCtrl.text.trim(),
        'medium': _medium,
        'admissionDate': _admDateCtrl.text.trim(),
        'previousMarks': _prevPercentCtrl.text.trim(),
        'status': 'active',
        'createdBy': user?.uid ?? 'unknown',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),

        // Nested Maps (Sectional)
        'general': {
          'name': _nameCtrl.text.trim(),
          'aadhaarNumber': _aadhaarCtrl.text.trim(),
          'dob': _dobCtrl.text.trim(),
          'gender': _gender,
          'motherTongue': _motherTongue,
          'religion': _religionCtrl.text.trim(),
          'caste': _casteCtrl.text.trim(),
          'category': _category,
          'bloodGroup': _bloodGroup,
        },
        'family': {
          'fatherName': _fatherNameCtrl.text.trim(),
          'motherName': _motherNameCtrl.text.trim(),
          'guardianName': _guardianCtrl.text.trim(),
          'parentOccupation': _occupationCtrl.text.trim(),
          'annualIncome': _incomeCtrl.text.trim(),
          'bplStatus': _bplStatus,
          'bplCardNumber': _bplCardCtrl.text.trim(),
          'minorityStatus': _minorityStatus,
        },
        'contact': {
          'houseNo': _houseNoCtrl.text.trim(),
          'village': _villageCtrl.text.trim(),
          'taluka': _talukaCtrl.text.trim(),
          'district': _districtCtrl.text.trim(),
          'pincode': _pincodeCtrl.text.trim(),
          'phone': _mobileCtrl.text.trim(),
          'phone2': _mobile2Ctrl.text.trim(),
        },
        'academic': {
          'saralId': _saralIdCtrl.text.trim(),
          'penNumber': _penCtrl.text.trim(),
          'admissionDate': _admDateCtrl.text.trim(),
          'studentType': _studentType,
          'previousSchool': _prevSchoolCtrl.text.trim(),
          'entryStandard': _entryStdCtrl.text.trim(),
          'medium': _medium,
          'class': _classCtrl.text.trim(),
          'division': _divisionCtrl.text.trim(),
          'prevYearPercentage': _prevPercentCtrl.text.trim(),
        },
        'bank': {
          'bankAccountHolder': _bankHolderCtrl.text.trim(),
          'bankName': _bankNameCtrl.text.trim(),
          'bankAccountNumber': _accountCtrl.text.trim(),
          'ifscCode': _ifscCtrl.text.trim().toUpperCase(),
        },
        'health': {
          'cwsnStatus': _cwsnStatus,
          'disabilityType': _disabilityType,
          'disabilityPercentage': _disabilityPctCtrl.text.trim(),
          'height': _heightCtrl.text.trim(),
          'weight': _weightCtrl.text.trim(),
        },

        // Legacy top-level fields
        'name': _nameCtrl.text.trim(),
        'phone': _mobileCtrl.text.trim(),
      };

      await FirebaseFirestore.instance.collection('students').add(studentData);
      await _logAction("Student Added", "Students", "Added student: ${_nameCtrl.text.trim()} (SARAL: ${_saralIdCtrl.text.trim()})");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Student registered successfully!'),
            backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register New Student'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(primary: const Color(0xFF1565C0)),
          ),
          child: Stepper(
            currentStep: _currentStep,
            onStepContinue: () {
              if (_currentStep < 5) setState(() => _currentStep++);
              else _saveStudent();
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
                  child: Text(_currentStep < 5 ? 'Next' : (_isLoading ? 'Saving...' : 'Save Student')),
                ),
                const SizedBox(width: 12),
                if (_currentStep > 0)
                  OutlinedButton(onPressed: details.onStepCancel, child: const Text('Back')),
              ]),
            ),
            steps: [
              _step(0, 'General Profile', 'Name, Aadhaar, DOB, Category', Icons.person, _buildSection1()),
              _step(1, 'Family Details', 'Father, Mother, Income, BPL', Icons.family_restroom, _buildSection2()),
              _step(2, 'Contact & Address', 'Village, Taluka, District, Mobile', Icons.location_on, _buildSection3()),
              _step(3, 'Academic (SARAL)', 'SARAL ID, PEN, Class, Medium', Icons.school, _buildSection4()),
              _step(4, 'Bank Details (DBT)', 'Account, IFSC for scholarships', Icons.account_balance, _buildSection5()),
              _step(5, 'Health & CWSN', 'Disability status, Height, Weight', Icons.health_and_safety, _buildSection6()),
            ],
          ),
        ),
      ),
    );
  }

  Step _step(int index, String title, String subtitle, IconData icon, Widget content) => Step(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(subtitle),
    isActive: _currentStep >= index,
    state: _currentStep > index ? StepState.complete : StepState.indexed,
    content: content,
  );

  // ── Section 1: General Profile ────────────────────────────────────────────
  Widget _buildSection1() => Column(children: [
    _tf(_nameCtrl, 'Full Name (as per Aadhaar)', Icons.person, required: true),
    _tf(_aadhaarCtrl, 'Aadhaar Number (12-digit)', Icons.credit_card,
        inputType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
        validator: (v) => (v != null && v.isNotEmpty && v.length != 12) ? 'Aadhaar must be 12 digits' : null),
    _dateTF(_dobCtrl, 'Date of Birth (as per Birth Certificate)'),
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

  // ── Section 2: Family & Socio-Economic ───────────────────────────────────
  Widget _buildSection2() => Column(children: [
    _tf(_fatherNameCtrl, "Father's Full Name", Icons.man, required: true),
    _tf(_motherNameCtrl, "Mother's Full Name", Icons.woman, required: true),
    _tf(_guardianCtrl, "Guardian's Name (if different)", Icons.supervisor_account),
    _tf(_occupationCtrl, "Parent's Occupation", Icons.work),
    _tf(_incomeCtrl, 'Annual Family Income (₹)', Icons.currency_rupee,
        inputType: TextInputType.number),
    _dd('BPL Status', _bplStatus, ['No', 'Yes'],
        (v) => setState(() => _bplStatus = v!), Icons.card_membership),
    if (_bplStatus == 'Yes')
      _tf(_bplCardCtrl, 'BPL Card Number', Icons.credit_card),
    _dd('Minority Status', _minorityStatus, ['None', 'Linguistic Minority', 'Religious Minority'],
        (v) => setState(() => _minorityStatus = v!), Icons.groups),
  ]);

  // ── Section 3: Contact & Address ─────────────────────────────────────────
  Widget _buildSection3() => Column(children: [
    _tf(_houseNoCtrl, 'House No. / Building', Icons.home),
    _tf(_villageCtrl, 'Village / Town', Icons.location_city),
    _tf(_talukaCtrl, 'Taluka', Icons.map),
    _tf(_districtCtrl, 'District', Icons.place),
    _tf(_pincodeCtrl, 'Pincode', Icons.pin,
        inputType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
        validator: (v) => (v != null && v.isNotEmpty && v.length != 6) ? 'Pincode must be 6 digits' : null),
    _tf(_mobileCtrl, 'Primary Mobile Number', Icons.phone,
        inputType: TextInputType.phone, required: true,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
        validator: (v) => (v != null && v.isNotEmpty && v.length != 10) ? 'Mobile must be 10 digits' : null),
    _tf(_mobile2Ctrl, 'Secondary Mobile Number', Icons.phone_android,
        inputType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
        validator: (v) => (v != null && v.isNotEmpty && v.length != 10) ? 'Mobile must be 10 digits' : null),
  ]);

  // ── Section 4: Academic (SARAL) ──────────────────────────────────────────
  Widget _buildSection4() => Column(children: [
    _tf(_saralIdCtrl, 'SARAL ID (19-digit)', Icons.fingerprint,
        inputType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(19)],
        validator: (v) => (v != null && v.isNotEmpty && v.length != 19) ? 'SARAL ID must be 19 digits' : null),
    _tf(_penCtrl, 'PEN (Permanent Education Number)', Icons.numbers,
        inputType: TextInputType.number),
    _dateTF(_admDateCtrl, 'Admission Date'),
    _dd('Student Type', _studentType, ['Fresh', 'Transfer', 'Repeater'],
        (v) => setState(() => _studentType = v!), Icons.transfer_within_a_station),
    if (_studentType == 'Transfer')
      _tf(_prevSchoolCtrl, 'Previous School Name', Icons.school),
    _tf(_entryStdCtrl, 'Entry Standard (Class at first admission)', Icons.looks_one,
        inputType: TextInputType.number),
    _tf(_classCtrl, 'Current Class (e.g. 5)', Icons.class_,
        inputType: TextInputType.number, required: true),
    _tf(_divisionCtrl, 'Division (e.g. A)', Icons.widgets),
    _dd('Medium of Instruction', _medium, ['Marathi', 'English', 'Semi-English', 'Urdu'],
        (v) => setState(() => _medium = v!), Icons.menu_book),
    _tf(_prevPercentCtrl, 'Previous Year Marks (%)', Icons.percent,
        inputType: TextInputType.number),
  ]);

  // ── Section 5: Bank Details ───────────────────────────────────────────────
  Widget _buildSection5() => Column(children: [
    Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: const Row(children: [
        Icon(Icons.info_outline, color: Colors.blue, size: 18),
        SizedBox(width: 8),
        Expanded(child: Text('Required for DBT (Direct Benefit Transfer) of scholarships, uniform & textbook funds.',
            style: TextStyle(fontSize: 13))),
      ]),
    ),
    _tf(_bankHolderCtrl, 'Account Holder Name (Student / Joint)', Icons.person),
    _tf(_bankNameCtrl, 'Bank Name', Icons.account_balance),
    _tf(_accountCtrl, 'Account Number', Icons.credit_card,
        inputType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly]),
    _tf(_ifscCtrl, 'IFSC Code', Icons.qr_code, 
        inputType: TextInputType.text,
        validator: (v) {
          if (v == null || v.isEmpty) return null;
          return RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(v.toUpperCase()) 
            ? null : 'Invalid IFSC format (e.g. SBIN0123456)';
        }),
  ]);

  // ── Section 6: Health & CWSN ─────────────────────────────────────────────
  Widget _buildSection6() => Column(children: [
    _dd('CWSN Status', _cwsnStatus, ['No', 'Yes'],
        (v) => setState(() => _cwsnStatus = v!), Icons.accessibility_new),
    if (_cwsnStatus == 'Yes') ...[
      _dd('Disability Type', _disabilityType, [
        'None', 'Blindness', 'Low Vision', 'Hearing Impairment', 'Locomotor Disability',
        'Intellectual Disability', 'Autism Spectrum Disorder', 'Mental Illness',
        'Cerebral Palsy', 'Speech & Language Disability', 'Multiple Disabilities', 'Other',
      ], (v) => setState(() => _disabilityType = v!), Icons.accessible),
      _tf(_disabilityPctCtrl, 'Disability Percentage (%)', Icons.percent,
          inputType: TextInputType.number),
    ],
    _tf(_heightCtrl, 'Height (cm)', Icons.height, inputType: TextInputType.number),
    _tf(_weightCtrl, 'Weight (kg)', Icons.monitor_weight, inputType: TextInputType.number),
  ]);

  // ─────────────────────────────────────────────────────────────────────────
  // Reusable Widgets
  // ─────────────────────────────────────────────────────────────────────────
  Widget _tf(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType inputType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool required = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: inputType,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        validator: (v) {
          if (required && (v == null || v.isEmpty)) return 'Required';
          if (validator != null) return validator(v);
          return null;
        },
      ),
    );
  }

  Widget _dateTF(TextEditingController ctrl, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl, readOnly: true,
      onTap: () => _pickDate(ctrl),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today, size: 20),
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
        initialValue: val,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChange,
      ),
    );
  }
}
