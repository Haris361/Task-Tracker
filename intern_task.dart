import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InternAssignedTasksPage extends StatelessWidget {
  const InternAssignedTasksPage({super.key});

  Future<void> markTaskAsCompleted(DocumentSnapshot taskDoc) async {
    final taskData = taskDoc.data() as Map<String, dynamic>;

    // Add task to completed_tasks collection
    await FirebaseFirestore.instance.collection('completed_tasks').add({
      'title': taskData['title'],
      'description': taskData['description'],
      'deadline': taskData['deadline'],
      'completedDate': DateTime.now().toString().split(' ')[0], // yyyy-MM-dd
    });

    // Remove from assigned_tasks
    await FirebaseFirestore.instance
        .collection('assigned_tasks')
        .doc(taskDoc.id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    final CollectionReference tasksCollection =
    FirebaseFirestore.instance.collection('assigned_tasks');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Assigned Tasks',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.grey[800],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: tasksCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No tasks assigned yet.'));
          }

          final tasks = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final taskDoc = tasks[index];
              final task = taskDoc.data() as Map<String, dynamic>;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.task_alt,
                            color: Colors.green, size: 32),
                        title: Text(
                          task['title'] ?? 'No Title',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(task['description'] ?? 'No Description'),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.calendar_today,
                                size: 18, color: Colors.grey),
                            Text(task['deadline'] ?? '',
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            await markTaskAsCompleted(taskDoc);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Task marked as completed!')),
                            );
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Mark as Completed'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
