import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GenerateReportPage extends StatelessWidget {
  const GenerateReportPage({super.key});

  Future<void> _generatePDF(BuildContext context) async {
    final pdf = pw.Document();
    final tasksSnapshot =
    await FirebaseFirestore.instance.collection('assigned_tasks').get();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Assigned Tasks Report",
                style: pw.TextStyle(
                    fontSize: 22, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),
              ...tasksSnapshot.docs.map((doc) {
                final task = doc.data() as Map<String, dynamic>;
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    // border: pw.Border.all(color:  Color(0, 0, 0)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Title: ${task['title'] ?? 'N/A'}",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(
                          "Description: ${task['description'] ?? 'No description'}"),
                      pw.Text("Deadline: ${task['deadline'] ?? 'N/A'}"),
                    ],
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (format) async => pdf.save()); // Show print/download dialog
  }

  @override
  Widget build(BuildContext context) {
    final CollectionReference tasksCollection =
    FirebaseFirestore.instance.collection('assigned_tasks');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Generate Task Report',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[800],
        centerTitle: true,
        leading: const Icon(Icons.picture_as_pdf, color: Colors.white),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: tasksCollection.get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No tasks to include in the report.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final tasks = snapshot.data!.docs;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task =
                    tasks[index].data() as Map<String, dynamic>;
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      child: ListTile(
                        leading: const Icon(Icons.task, color: Colors.grey),
                        title: Text(task['title'] ?? 'No title'),
                        subtitle: Text(task['description'] ?? 'No description'),
                        trailing: Text(
                          task['deadline'] ?? '',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: () => _generatePDF(context),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Generate PDF Report"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
