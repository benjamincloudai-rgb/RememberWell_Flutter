import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MyToDoListPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyToDoListPage extends StatefulWidget {
  const MyToDoListPage({super.key});

  @override
  _MyToDoListPageState createState() => _MyToDoListPageState();
}

enum Recurrence { none, daily, weekly, once }

class _MyToDoListPageState extends State<MyToDoListPage> {
  List<Task> tasks = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 138, 182, 142),

      appBar: AppBar(
        title: const Text('To-Do List',
          style: TextStyle(
            color: Colors.white, // Change the color here
          ),
        ),
        backgroundColor: Color.fromARGB(255, 13, 61, 23),

      ),
      body: ListView.builder(
      
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Checkbox(
              value: tasks[index].isCompleted,
              onChanged: (value) {
                setState(() {
                  tasks[index].isCompleted = value!;
                });
              },
            ),
            title: Text(
              tasks[index].taskName,
              style: TextStyle(
                decoration: tasks[index].isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            subtitle: Text(_getRecurrenceString(tasks[index].recurrence)),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editTask(context, index),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                // Handle menu button tap
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(context),
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  void _addTask(BuildContext context) {
    TextEditingController taskController = TextEditingController();
    Recurrence selectedRecurrence = Recurrence.none;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Task'),
        content: Column(
          children: [
            TextField(
              controller: taskController,
              decoration: const InputDecoration(labelText: 'Task'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField(
              value: selectedRecurrence,
              onChanged: (value) {
                setState(() {
                  selectedRecurrence = value as Recurrence;
                });
              },
              items: Recurrence.values.map((recurrence) {
                return DropdownMenuItem(
                  value: recurrence,
                  child: Text(_getRecurrenceString(recurrence)),
                );
              }).toList(),
              decoration: const InputDecoration(labelText: 'Recurrence'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                tasks.add(Task(
                  taskName: taskController.text,
                  recurrence: selectedRecurrence,
                ));
              });
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editTask(BuildContext context, int index) {
    TextEditingController taskController =
        TextEditingController(text: tasks[index].taskName);
    Recurrence selectedRecurrence = tasks[index].recurrence;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: Column(
          children: [
            TextField(
              controller: taskController,
              decoration: const InputDecoration(labelText: 'Task'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField(
              value: selectedRecurrence,
              onChanged: (value) {
                setState(() {
                  selectedRecurrence = value as Recurrence;
                });
              },
              items: Recurrence.values.map((recurrence) {
                return DropdownMenuItem(
                  value: recurrence,
                  child: Text(_getRecurrenceString(recurrence)),
                );
              }).toList(),
              decoration: const InputDecoration(labelText: 'Recurrence'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                tasks[index].taskName = taskController.text;
                tasks[index].recurrence = selectedRecurrence;
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _getRecurrenceString(Recurrence recurrence) {
    switch (recurrence) {
      case Recurrence.none:
        return 'None';
      case Recurrence.daily:
        return 'Daily';
      case Recurrence.weekly:
        return 'Weekly';
      case Recurrence.once:
        return 'Once';
    }
  }
}


class Task {
  String taskName;
  bool isCompleted;
  Recurrence recurrence;

  Task({
    required this.taskName,
    this.isCompleted = false,
    this.recurrence = Recurrence.none,
  });
}