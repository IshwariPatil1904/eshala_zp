import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:zp_school/students/student_dashboard.dart';
import 'package:zp_school/teachers/teacher_list_page.dart';
import 'package:zp_school/funds/funds_page.dart';
import 'package:zp_school/scholarship/scholarship_page.dart';
import 'package:zp_school/certificates/certificate_generator.dart';
import 'package:zp_school/reports/reports_page.dart';
import 'package:zp_school/students/promotion_page.dart';
import 'package:zp_school/pages/settings_page.dart';
import 'edit_profile_page.dart';

class PrincipalDashboard extends StatefulWidget {
  final String name;

  const PrincipalDashboard({super.key, required this.name});

  @override
  State<PrincipalDashboard> createState() => _PrincipalDashboardState();
}

class _PrincipalDashboardState extends State<PrincipalDashboard> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildHomeContent(),
      const StudentDashboard(isEmbedded: true),
      const TeacherListPage(),
      const FundsPage(),
      const ScholarshipPage(),
      const CertificatePage(),
      const ReportsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('settings').doc('school_config').snapshots(),
          builder: (context, snapshot) {
            String title = "Principal Dashboard";
            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>;
              if (data['schoolName'] != null && data['schoolName'].toString().isNotEmpty) {
                title = data['schoolName'];
              }
            }
            return Text(title, style: const TextStyle(fontSize: 18, overflow: TextOverflow.ellipsis));
          },
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async => await FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Welcome", style: TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 10),
                  Text(widget.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            _buildDrawerItem(Icons.home, "Home", 0),
            _buildDrawerItem(Icons.person, "My Profile", -1), 
            _buildDrawerItem(Icons.school, "Students", 1),
            _buildDrawerItem(Icons.group, "Teachers", 2),
            _buildDrawerItem(Icons.account_balance_wallet, "Funds", 3),
            _buildDrawerItem(Icons.card_giftcard, "Scholarship", 4),
            _buildDrawerItem(Icons.workspace_premium, "Certificates", 5),
            _buildDrawerItem(Icons.bar_chart, "Reports", 6),
            _buildDrawerItem(Icons.settings, "Settings", 8),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () async => await FirebaseAuth.instance.signOut(),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: pages[currentIndex >= pages.length ? 0 : currentIndex],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _getBottomNavIndex(),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            if (index == 0) currentIndex = 0;
            else if (index == 1) currentIndex = 1;
            else if (index == 2) currentIndex = 2;
            else if (index == 3) currentIndex = 3;
            else if (index == 4) currentIndex = 6;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: "Students"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Teachers"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Funds"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Reports"),
        ],
      ),
    );
  }

  int _getBottomNavIndex() {
    if (currentIndex == 0) return 0;
    if (currentIndex == 1) return 1;
    if (currentIndex == 2) return 2;
    if (currentIndex == 3) return 3;
    if (currentIndex == 6) return 4;
    return 0;
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildStatsSection(),
          const SizedBox(height: 20),
          _buildHomeGrid(),
          const SizedBox(height: 20),
          _buildChartsSection(),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCardStream('Total Students', 'students', Icons.school, Colors.blue),
            const SizedBox(width: 10),
            _buildStatCardStream('Total Teachers', 'teacher_details', Icons.group, Colors.green),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildStatCardSummary('Funds Available', Icons.account_balance_wallet, Colors.orange),
            const SizedBox(width: 10),
            _buildStatCardStream('Certificates', 'certificate_requests', Icons.workspace_premium, Colors.purple),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCardStream(String title, String collection, IconData icon, Color color) {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection(collection).snapshots(),
        builder: (context, snapshot) {
          String val = snapshot.hasData ? snapshot.data!.docs.length.toString() : "...";
          return _statCard(title, val, icon, color);
        },
      ),
    );
  }

  Widget _buildStatCardSummary(String title, IconData icon, Color color) {
    return Expanded(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('funds_summary').doc('total').snapshots(),
        builder: (context, snapshot) {
          String val = "₹0";
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            final double received = (data['total_received'] ?? 0).toDouble();
            final double spent = (data['total_spent'] ?? 0).toDouble();
            val = "₹${(received - spent).toInt()}";
          }
          return _statCard(title, val, icon, color);
        },
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildChartsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('students').snapshots(),
      builder: (context, studentSnap) {
        if (!studentSnap.hasData) return const SizedBox.shrink();
        
        Map<String, int> genderData = {};
        Map<String, int> categoryData = {};
        for (var doc in studentSnap.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final g = (data['gender'] ?? 'Other').toString();
          final c = (data['category'] ?? 'Other').toString();
          genderData[g] = (genderData[g] ?? 0) + 1;
          categoryData[c] = (categoryData[c] ?? 0) + 1;
        }

        return Column(
          children: [
            _chartCard("Gender Distribution", _buildPieChart(genderData)),
            const SizedBox(height: 16),
            _chartCard("Category Distribution", _buildBarChart(categoryData)),
          ],
        );
      },
    );
  }

  Widget _chartCard(String title, Widget chart) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  Widget _buildPieChart(Map<String, int> data) {
    final colors = [Colors.blue, Colors.pink, Colors.orange, Colors.green];
    return PieChart(
      PieChartData(
        sections: data.entries.map((e) {
          int index = data.keys.toList().indexOf(e.key);
          return PieChartSectionData(
            value: e.value.toDouble(),
            title: "${e.key}\n${e.value}",
            color: colors[index % colors.length],
            radius: 50,
            titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBarChart(Map<String, int> data) {
    return BarChart(
      BarChartData(
        barGroups: data.entries.map((e) {
          int index = data.keys.toList().indexOf(e.key);
          return BarChartGroupData(x: index, barRods: [BarChartRodData(toY: e.value.toDouble(), color: Colors.blue, width: 20)]);
        }).toList(),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, _) {
            if (val.toInt() < data.length) return Text(data.keys.elementAt(val.toInt()), style: const TextStyle(fontSize: 10));
            return const Text("");
          })),
        ),
      ),
    );
  }

  Widget _buildHomeGrid() {
    final List<Map<String, dynamic>> gridItems = [
      {"title": "Students", "icon": Icons.school, "index": 1},
      {"title": "Teachers", "icon": Icons.group, "index": 2},
      {"title": "Funds", "icon": Icons.account_balance_wallet, "index": 3},
      {"title": "Scholarship", "icon": Icons.card_giftcard, "index": 4},
      {"title": "Certificates", "icon": Icons.workspace_premium, "index": 5},
      {"title": "Reports", "icon": Icons.bar_chart, "index": 6},
      {"title": "Promote Students", "icon": Icons.upgrade, "index": 7},
      {"title": "My Profile", "icon": Icons.person, "index": -1},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gridItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        var item = gridItems[index];
        return GestureDetector(
          onTap: () {
            if (item["index"] == -1) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilePage(role: 'principal')));
            } else if (item["index"] == 7) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PromotionPage()));
            } else {
              setState(() => currentIndex = item["index"]);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue.shade100),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item["icon"], size: 35, color: item["index"] == 7 ? Colors.orange : Colors.blue),
                const SizedBox(height: 8),
                Text(item["title"], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      selected: index == -1 ? false : currentIndex == index,
      onTap: () {
        Navigator.pop(context);
        if (index == -1) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilePage(role: 'principal')));
        } else if (index == 8) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
        } else {
          setState(() => currentIndex = index);
        }
      },
    );
  }
}
