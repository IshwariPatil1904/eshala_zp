import 'package:flutter/material.dart';

// ── Scholarship Model ─────────────────────────────────────────────────────────
class ScholarshipScheme {
  final String id;
  final String title;
  final String forLabel;
  final String criteria;
  final String benefits;
  final IconData icon;
  final Color color;

  // Eligibility fields
  final List<String>? categories; // ["SC", "ST", "OBC", "General", "VJNT", "SBC"]
  final double? incomeLimit;    // annual income ceiling
  final double? minMarks;       // minimum previous-year %
  final String? gender;         // "Male" | "Female"
  final int? minClass;          
  final int? maxClass;          
  final int? targetClass;       

  const ScholarshipScheme({
    required this.id,
    required this.title,
    required this.forLabel,
    required this.criteria,
    required this.benefits,
    required this.icon,
    required this.color,
    this.categories,
    this.incomeLimit,
    this.minMarks,
    this.gender,
    this.minClass,
    this.maxClass,
    this.targetClass,
  });
}

// ── Eligibility Engine ────────────────────────────────────────────────────────
bool isEligible(Map<String, dynamic> student, ScholarshipScheme scheme) {
  // Extract data from the new nested structure or fallback to top-level
  final general = student['general'] as Map<String, dynamic>? ?? {};
  final academic = student['academic'] as Map<String, dynamic>? ?? {};
  final family = student['family'] as Map<String, dynamic>? ?? {};

  final studentCategory = (general['category'] ?? student['category'] ?? '').toString().trim();
  final studentGender   = (general['gender'] ?? student['gender'] ?? '').toString().trim();
  final studentClass    = int.tryParse((academic['class'] ?? student['class'] ?? '0').toString()) ?? 0;
  final studentIncome   = double.tryParse((family['annualIncome'] ?? student['annualIncome'] ?? '0').toString()) ?? 0;
  final studentMarks    = double.tryParse((academic['prevYearPercentage'] ?? student['prevYearPercentage'] ?? '0').toString()) ?? 0;

  // 1. Category check
  if (scheme.categories != null && !scheme.categories!.contains(studentCategory)) return false;

  // 2. Income limit check
  if (scheme.incomeLimit != null && studentIncome > scheme.incomeLimit!) return false;

  // 3. Gender check
  if (scheme.gender != null && studentGender != scheme.gender) return false;

  // 4. Minimum marks check
  if (scheme.minMarks != null && studentMarks < scheme.minMarks!) return false;

  // 5. Class range check
  if (scheme.minClass != null && studentClass < scheme.minClass!) return false;
  if (scheme.maxClass != null && studentClass > scheme.maxClass!) return false;

  // 6. Exact class check
  if (scheme.targetClass != null && studentClass != scheme.targetClass!) return false;

  return true;
}

// ── All Schemes ───────────────────────────────────────────────────────────────
const List<ScholarshipScheme> allScholarshipSchemes = [
  ScholarshipScheme(
    id: 'pm_sc',
    title: 'Pre-Matric SC',
    forLabel: 'SC Students • Class 1–10',
    criteria: 'SC • Income ≤ ₹2.5L • Class 1–10',
    benefits: 'Educational allowance and textbook support.',
    icon: Icons.school,
    color: Color(0xFFE65100),
    categories: ['SC'],
    incomeLimit: 250000,
    minClass: 1,
    maxClass: 10,
  ),
  ScholarshipScheme(
    id: 'pm_st',
    title: 'Pre-Matric ST',
    forLabel: 'ST Students • Class 1–10',
    criteria: 'ST • Income ≤ ₹2.5L • Class 1–10',
    benefits: 'Monthly stipend and study allowance.',
    icon: Icons.terrain,
    color: Color(0xFF2E7D32),
    categories: ['ST'],
    incomeLimit: 250000,
    minClass: 1,
    maxClass: 10,
  ),
  ScholarshipScheme(
    id: 'post_obc',
    title: 'Post Matric OBC',
    forLabel: 'OBC Students • Class 11+',
    criteria: 'OBC • Income ≤ ₹1.5L',
    benefits: 'Tuition fee reimbursement and maintenance allowance.',
    icon: Icons.assignment_ind,
    color: Color(0xFF1565C0),
    categories: ['OBC'],
    incomeLimit: 150000,
    minClass: 11,
  ),
  ScholarshipScheme(
    id: 'sp',
    title: 'Savitribai Phule Scholarship',
    forLabel: 'Girls • SC/ST/VJNT/SBC • Class 5–10',
    criteria: 'Girls • Class 5–10 • SC/ST/VJNT/SBC',
    benefits: 'Monthly stipend to encourage girls\' education.',
    icon: Icons.face_retouching_natural,
    color: Color(0xFFC2185B),
    gender: 'Female',
    categories: ['SC', 'ST', 'VJNT', 'SBC'],
    minClass: 5,
    maxClass: 10,
  ),
  ScholarshipScheme(
    id: 'rsm',
    title: 'Rajarshi Shahu Maharaj',
    forLabel: 'SC/ST/OBC • Marks ≥ 75%',
    criteria: 'SC/ST/OBC • Income ≤ ₹8L • Marks ≥ 75%',
    benefits: 'Merit-based financial support for higher education.',
    icon: Icons.auto_awesome,
    color: Color(0xFF6A1B9A),
    categories: ['SC', 'ST', 'OBC'],
    incomeLimit: 800000,
    minMarks: 75,
  ),
  ScholarshipScheme(
    id: 'nmms',
    title: 'NMMS',
    forLabel: 'Class 8 Students • Merit Based',
    criteria: 'Class 8 • Income ≤ ₹3.5L • Marks ≥ 55%',
    benefits: '₹12,000 per year for selected students.',
    icon: Icons.military_tech,
    color: Color(0xFF283593),
    incomeLimit: 350000,
    minMarks: 55,
    targetClass: 8,
  ),
  ScholarshipScheme(
    id: 'dr_ambedkar',
    title: 'Dr Ambedkar Scholarship',
    forLabel: 'SC/OBC Students',
    criteria: 'SC/OBC • Income ≤ ₹2.5L • Merit based',
    benefits: 'Financial assistance for school and study materials.',
    icon: Icons.menu_book,
    color: Color(0xFF4E342E),
    categories: ['SC', 'OBC'],
    incomeLimit: 250000,
  ),
];
