import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ActivityLogsPage extends StatelessWidget {
  const ActivityLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("System Activity Logs"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('audit_logs')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No activity logs found."));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final log = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              final timestamp = log['timestamp'] as Timestamp?;
              final dateStr = timestamp != null 
                  ? DateFormat('dd/MM/yyyy HH:mm').format(timestamp.toDate()) 
                  : 'N/A';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getModuleColor(log['module']),
                    child: Icon(_getModuleIcon(log['module']), color: Colors.white, size: 20),
                  ),
                  title: Text(log['action'] ?? 'Unknown Action', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log['description'] ?? ''),
                      const SizedBox(height: 4),
                      Text("By: ${log['userId']} | $dateStr", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getModuleColor(String? module) {
    switch (module) {
      case 'Students': return Colors.blue;
      case 'Funds': return Colors.green;
      case 'Certificates': return Colors.purple;
      case 'Scholarship': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _getModuleIcon(String? module) {
    switch (module) {
      case 'Students': return Icons.school;
      case 'Funds': return Icons.account_balance_wallet;
      case 'Certificates': return Icons.workspace_premium;
      case 'Scholarship': return Icons.card_giftcard;
      default: return Icons.info;
    }
  }
}
