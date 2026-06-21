import 'package:flutter/material.dart';
import 'add_student_page.dart';
import 'student_list_page.dart';
import 'scholarship_page.dart';
import 'package:zp_school/certificates/certificate_generator.dart';

class StudentDashboard extends StatefulWidget {
  final bool isEmbedded;
  const StudentDashboard({super.key, this.isEmbedded = false});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Moved inside build and removed const to allow hot reload
    final List<Widget> sections = [
      const StudentListPage(),
      const AddStudentPage(),
      // const ScholarshipPage(),
      const CertificatePage(),
    ];

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: widget.isEmbedded 
            ? PreferredSize(
                preferredSize: const Size.fromHeight(50),
                child: Container(
                  color: Colors.white,
                  child: const TabBar(
                    labelColor: Colors.blue,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.blue,
                    labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    tabs: [
                      Tab(icon: Icon(Icons.list, size: 20), text: "List"),
                      Tab(icon: Icon(Icons.person_add, size: 20), text: "Add"),
                      // Tab(icon: Icon(Icons.card_giftcard, size: 20), text: "Scholarship"),
                      Tab(icon: Icon(Icons.description, size: 20), text: "Certificates"),
                    ],
                  ),
                ),
              )
            : AppBar(
                title: const Text("Student Management"),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                bottom: const TabBar(
                  indicatorColor: Colors.white,
                  tabs: [
                    Tab(icon: Icon(Icons.list), text: "List"),
                    Tab(icon: Icon(Icons.person_add), text: "Add"),
                    // Tab(icon: Icon(Icons.card_giftcard), text: "Scholarship"),
                    Tab(icon: Icon(Icons.description), text: "Certificates"),
                  ],
                ),
              ),
        body: TabBarView(children: sections),
      ),
    );
  }
}
