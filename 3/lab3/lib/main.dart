import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'db.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Database db = await initDB();
  runApp(MaterialApp(home: ProjectsScreen(db: db)));
}

// ГОЛОВНА: СПИСОК ПРОЕКТІВ
class ProjectsScreen extends StatefulWidget {
  final Database db;
  const ProjectsScreen({super.key, required this.db});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Map<String, dynamic>> projects = [];

  void refreshProjects() async {
    final data = await getAllProjects(widget.db);
    setState(() { projects = data; });
  }

  @override
  void initState() {
    super.initState();
    refreshProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої Проєкти')),
      body: ListView.builder(
        itemCount: projects.length,
        itemBuilder: (context, index) => ListTile(
          leading: CircleAvatar(
            backgroundColor: Color(
              projects[index]['color'] is String 
                ? int.parse(projects[index]['color']) 
                : projects[index]['color']
            ),
            child: const Icon(Icons.folder, color: Colors.white),
          ),
          title: Text(projects[index]['name']),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TasksScreen(db: widget.db, project: projects[index])),
          ).then((_) => refreshProjects()),
          trailing: IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              await delProject(widget.db, projects[index]['id']);
              refreshProjects();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddProjectDialog(context),
      ),
    );
  }

  final List<Color> projectColors = [
  Colors.blue, Colors.red, Colors.green, 
  Colors.orange, Colors.purple, Colors.teal
  ];

  void _showAddProjectDialog(BuildContext context) {
    TextEditingController controller = TextEditingController();
    Color selectedColor = projectColors[0]; 

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( 
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Новий проєкт'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: controller, decoration: const InputDecoration(hintText: 'Назва')),
              const SizedBox(height: 20),
              const Text("Виберіть колір:"),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: projectColors.map((color) {
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = color),
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedColor == color ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Скасувати')),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.isNotEmpty) {
                  await addProject(widget.db, controller.text, selectedColor.value);
                  Navigator.pop(context);
                  refreshProjects();
                }
              },
              child: const Text('Додати'),
            ),
          ],
        ),
      ),
    );
  }
}


class TasksScreen extends StatefulWidget {
  final Database db;
  final Map<String, dynamic> project;
  const TasksScreen({super.key, required this.db, required this.project});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Map<String, dynamic>> tasks = [];

  void refreshTasks() async {
    final data = await getTasksByProject(widget.db, widget.project['id']);
    setState(() { tasks = data; });
  }

  @override
  void initState() {
    super.initState();
    refreshTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Таски: ${widget.project['name']}')),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return ListTile(
            title: Text(task['title']),
            subtitle: Text(task['startTime'] == null ? "Не розпочато" : "В процесі/Завершено"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TimerScreen(db: widget.db, task: task)),
            ).then((_) => refreshTasks()),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add_task),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Нове завдання'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Що треба зробити?')),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await addTask(widget.db, widget.project['id'], controller.text);
              Navigator.pop(context);
              refreshTasks();
            },
            child: const Text('Додати'),
          ),
        ],
      ),
    );
  }
}

class TimerScreen extends StatefulWidget {
  final Database db;
  final Map<String, dynamic> task;
  const TimerScreen({super.key, required this.db, required this.task});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  String? startTime;
  String? endTime;

  @override
  void initState() {
    super.initState();
    startTime = widget.task['startTime'];
    endTime = widget.task['endTime'];
  }

  @override
  Widget build(BuildContext context) {
    bool isStarted = startTime != null;
    bool isFinished = endTime != null;

    return Scaffold(
      appBar: AppBar(title: Text(widget.task['title'])),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.task['title'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            
            if (!isStarted)
              ElevatedButton(
                onPressed: () async {
                  String now = DateTime.now().toIso8601String();
                  await updateStartTimeTask(widget.db, now, widget.task['id']);
                  setState(() {
                    startTime = now; 
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, 
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)
                ),
                child: const Text('ПОЧАТИ ТРЕКІНГ', style: TextStyle(color: Colors.white)),
              )
            else if (isStarted && !isFinished)
              ElevatedButton(
                onPressed: () async {
                  String now = DateTime.now().toIso8601String();
                  await updateEndTimeTask(widget.db, now, widget.task['id']);
                  setState(() {
                    endTime = now; 
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, 
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)
                ),
                child: const Text('ЗАКІНЧИТИ ТРЕКІНГ', style: TextStyle(color: Colors.white)),
              )
            else
              const Column(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 60),
                  Text("Завдання виконано!", style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            
            const SizedBox(height: 40),
            Text("Початок: ${startTime != null ? startTime!.substring(11, 19) : '--:--:--'}"),
            Text("Кінець: ${endTime != null ? endTime!.substring(11, 19) : '--:--:--'}"),
          ],
        ),
      ),
    );
  }
}