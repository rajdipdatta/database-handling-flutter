import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/employee.dart';

class DatabaseHelper {
  // Declare the database object, database name and version
  static Database? _database;
  final String _databaseName = 'emp_database.db';
  final int _databaseVersion = 1;

  // 1. Private constructor to prevent direct instantiation.
  DatabaseHelper._internal();

  // 2. Static async factory method to initialize and return the instance.
  static Future<DatabaseHelper> create() async {
    final helper = DatabaseHelper._internal();
    await helper._initDatabase();
    return helper;
  }

  // A getter to provide access to the initialized database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    throw StateError('Database has not been initialized.');
  }

  // 3. Method to handle the asynchronous openDatabase() call.
  Future<void> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE emp(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, email TEXT, phone TEXT)');
      },
    );
  }

  // Define a function that inserts emps into the database
  Future<void> insertEmp(Map<String, dynamic> emp) async {
    // Get a reference to the database.
    final db = await database;

    // Insert the emp into the correct table. You might also specify the
    // `conflictAlgorithm` to use in case the same emp is inserted twice.
    //
    // In this case, replace any previous data.
    await db.insert(
      'emp', emp,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // A method that retrieves all the emps from the emp table.
  Future<List<Employee>> getAllEmp() async {
    // Get a reference to the database.
    final db = await database;

    // Query the emp table for all the emps.
    final List<Map<String, Object?>> empMaps = await db.query('emp');

    // Convert the list of each emp's fields into a list of `Employee` objects.
    return [
      for (final {'id': id as int, 'name': name as String, 'email': email as String, 'phone': phone as String}
          in empMaps)
        Employee(id: id.toString(), name: name, email: email, phone: phone),
    ];
  }

  Future<void> updateEmp(Employee emp) async {
    // Get a reference to the database.
    final db = await database;

    // Update the given Emp.
    await db.update(
      'emp',
      emp.toMap(),
      // Ensure that the emp has a matching id.
      where: 'id = ?',
      // Pass the emp's id as a whereArg to prevent SQL injection.
      whereArgs: [emp.id],
    );
  }

  Future<void> deleteEmp(int id) async {
    // Get a reference to the database.
    final db = await database;

    // Remove the emp from the database.
    await db.delete(
      'emp',
      // Use a `where` clause to delete a specific emp.
      where: 'id = ?',
      // Pass the emp's id as a whereArg to prevent SQL injection.
      whereArgs: [id],
    );
  }

}