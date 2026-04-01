import 'package:sqflite/sqflite.dart';

Future<Database> initDB() async {

  return openDatabase(
    'TimeTrack.db',
    version: 1,
    onCreate: (db, version) async {
      
      var batch = db.batch();
      
      
      batch.execute('''
        CREATE TABLE projects (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          color INTEGER
        )
      ''');

      
      batch.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          project_id INTEGER,
          title TEXT,
          startTime TEXT,
          endTime TEXT,
          FOREIGN KEY (project_id) REFERENCES projects (id) ON DELETE CASCADE
        )
      ''');

      
      await batch.commit();
    },
  );

}

 

Future<void> addProject(Database db, String name, int colorValue) async {

  await db.insert('projects', {'name': name, 'color': colorValue});

}

Future<void> delProject(Database db, int id) async {

  await db.delete('projects', where: "id = ?", whereArgs: [id]);

}

Future<void> addTask(Database db, int project_id, String title,) async {

  await db.insert('tasks', {'project_id': project_id, 'title': title, 'startTime': null, 'endTime': null});

}

Future<void> updateStartTimeTask(Database db, String startTime, int id) async {

  await db.update('tasks', {'startTime': startTime}, where: "id = ?", whereArgs: [id]);

}

Future<void> updateEndTimeTask(Database db, String endTime, int id) async {

  await db.update('tasks', {'endTime': endTime}, where: "id = ?", whereArgs: [id]);

}

Future<void> delTask(Database db, int id) async {

  await db.delete('tasks', where: "id = ?", whereArgs: [id]);

}

Future<List<Map<String, dynamic>>> getTasksByProject(Database db, int projectId) async {
  return await db.query('tasks', where: "project_id = ?", whereArgs: [projectId]);
}

Future<List<Map<String, dynamic>>> getAllProjects(Database db) async {
  return await db.query('projects');
}