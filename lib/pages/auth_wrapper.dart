import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';
import 'principal_dashboard.dart';
import 'teacher_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Check for connection loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. If NOT logged in, show Login Page
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginPage();
        }

        // 3. If logged in, fetch role and name from Cloud Firestore
        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // If user exists in Auth but record is missing in Database, return to Login
            if (!roleSnapshot.hasData || roleSnapshot.data == null || !roleSnapshot.data!.exists) {
              return const LoginPage();
            }

            final userData = roleSnapshot.data!.data();
            if (userData == null) {
              return const LoginPage();
            }

            String role = (userData['role'] ?? "").toString().toLowerCase();
            String name = userData['name'] ?? "User";

            // 4. Return correct dashboard based on role
            if (role == 'principal') {
              return PrincipalDashboard(name: name);
            } else if (role == 'teacher') {
              return TeacherDashboard(name: name);
            } else {
              return const LoginPage();
            }
          },
        );
      },
    );
  }
}
