import 'package:flutter/material.dart';

class CertificateGeneratePage extends StatefulWidget {
  const CertificateGeneratePage({super.key});

  @override
  State<CertificateGeneratePage> createState() =>
      _CertificateGeneratePageState();
}

class _CertificateGeneratePageState extends State<CertificateGeneratePage> {

  List<String> students = [
    "Rahul Patil",
    "Sneha Shinde",
    "Amit Pawar",
    "Priya Jadhav"
  ];

  List<String> certificateTypes = [
    "Bonafide Certificate",
    "Leaving Certificate",
    "Income Certificate"
  ];

  String? selectedStudent;
  String? selectedCertificate;

  List<Map<String, String>> certificates = [];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Generate Certificate"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(
              "Select Student",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedStudent,
              hint: const Text("Choose Student"),
              items: students.map((student) {
                return DropdownMenuItem(
                  value: student,
                  child: Text(student),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedStudent = value;
                });
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Select Certificate Type",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedCertificate,
              hint: const Text("Choose Certificate"),
              items: certificateTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedCertificate = value;
                });
              },
            ),

            const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: () {

                  if (selectedStudent == null ||
                      selectedCertificate == null) {

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select student and certificate"),
                      ),
                    );

                    return;
                  }

                  _previewCertificate();
                },

                child: const Text("Preview Certificate"),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Generated Certificates",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: certificates.length,

                itemBuilder: (context, index) {

                  var cert = certificates[index];

                  return Card(
                    child: ListTile(
                      title: Text(cert["student"]!),
                      subtitle: Text(cert["type"]!),
                      trailing: Text(cert["status"]!),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Preview Dialog
  void _previewCertificate() {

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text("Certificate Preview"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text(
                "ZP Government School",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),

              const SizedBox(height: 10),

              Text(selectedCertificate!),

              const SizedBox(height: 10),

              Text(
                "This is to certify that $selectedStudent "
                    "is a bonafide student of this school.",
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              const Text("Principal Signature")

            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {

                setState(() {

                  certificates.add({
                    "student": selectedStudent!,
                    "type": selectedCertificate!,
                    "status": "Pending"
                  });

                });

                Navigator.pop(context);
              },

              child: const Text("Send for Approval"),
            )
          ],
        );
      },
    );
  }
}