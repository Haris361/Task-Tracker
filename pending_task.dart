import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PendingTasksPage extends StatelessWidget {
  const PendingTasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference tasksCollection =
    FirebaseFirestore.instance.collection('assigned_tasks');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pending Tasks',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[800],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: tasksCollection
            .where('status', isEqualTo: 'pending') // Only pending tasks
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No pending tasks found.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final tasks = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index].data() as Map<String, dynamic>;
              return Card(
                color: Colors.yellow[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  title: Text(
                    task['title'] ?? 'No Title',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(task['description'] ?? 'No Description'),
                      const SizedBox(height: 4),
                      Text(
                        'Deadline: ${task['deadline'] ?? 'N/A'}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.pending_actions,
                      color: Colors.orange),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
