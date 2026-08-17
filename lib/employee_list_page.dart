import 'package:flutter/material.dart';
import 'package:emp_database/add_edit_employee_page.dart';
import 'models/employee.dart';
import 'services/database_helper.dart';

class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}


class _EmployeeListPageState extends State<EmployeeListPage> with WidgetsBindingObserver {
  Future<List<Employee>>? _employees;

  Future<void> _fetchData() async {
    // Use the async factory method to get the initialized instance.
      final dbHelper = await DatabaseHelper.create();
      // Now you can safely use the database.
      List<Employee>? emps = [];
      emps = await dbHelper.getAllEmp();
    if(emps.isNotEmpty) { 
      setState(() {
        _employees = Future.value(emps);
      });
    }else{
      setState(() {
        _employees = Future.value([Employee(id: "-1", name: "Empty Database", email: "", phone: ""),]);
      });
        // print("Database Empty");
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // Add observer
    _fetchData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove observer
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App has resumed, fetch new data
      _fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Employee List'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ), 
      body: Container(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: FutureBuilder<List<Employee>>(
          future: _employees,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final employees = snapshot.data!;
              return ListView.builder(
                itemCount: employees.length,
                itemBuilder: (context, index) {
                  final emp = employees[index];
                  // wrap inside Dismissible widget to enable swipe to delete feature
                  return Dismissible(
                  // Each Dismissible must contain a Key. Keys allow Flutter to
                  // uniquely identify widgets.
                    key: Key(emp.name),
                    // Provide a function that tells the app
                    // what to do after an item has been swiped away.
                    onDismissed: (direction) {
                      // Remove the item from the data source.
                      setState(() {
                        employees.removeAt(index);
                      });

                      // call deleteEmpFromDatabase
                      deleteEmpFromDatabase(emp.id);

                      // Then show a snackbar.
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('${emp.name} deleted')));

                      // Then fetch data from database again
                      _fetchData();
                    },
                    // Show a red background as the item is swiped away.
                    background: Container(color: const Color.fromARGB(83, 255, 0, 191)),
                    child: Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(emp.name[0])),
                        title: Text(emp.name),
                        subtitle: emp.email.isNotEmpty && emp.phone.isNotEmpty
                        ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (emp.email.isNotEmpty) Text('Email: ${emp.email}'),
                            if (emp.phone.isNotEmpty) Text('Phone: ${emp.phone}'),
                          ],
                        )
                        : null,
                        
                        onTap: () {
                            setState(() {
                              final snackBar = SnackBar(
                                content: Text('Hello ${emp.name} (${emp.id})'),
                                duration: Duration(seconds: 3), // Optional: how long it stays visible
                                backgroundColor: const Color.fromARGB(59, 255, 0, 212),
                              );
                              // Find the ScaffoldMessenger in the widget tree
                              // and use it to show a SnackBar.
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            },
                          );

                          if(emp.id != "-1") {
                            Navigator.push(
                              context,
                              MaterialPageRoute<AddEditEmployeePage>(
                                builder: (context) => AddEditEmployeePage(employee: emp,),
                              ),
                            ).then((_) {
                              // This callback is executed when returning from AddEditEmployeePage
                              _fetchData(); // Re-fetch data when returning to EmployeeListPage
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              );
            } else if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Handle FAB press
            print('Floating Action Button pressed!');
            _navigateToAddEditEmployeePage();
          },
          child: const Icon(Icons.add),
        ),
        // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat, // Positions at bottom right
    );
  }

  void _navigateToAddEditEmployeePage() {
    Navigator.push(
      context,
      MaterialPageRoute<AddEditEmployeePage>(
        builder: (context) => AddEditEmployeePage.empty(),
      ),
    ).then((_) {
      // This callback is executed when returning from AddEditEmployeePage
      _fetchData(); // Re-fetch data when returning to EmployeeListPage
    });
  }
  
  void deleteEmpFromDatabase(String id) async{
    if(int.parse(id) != -1) {
    // Use the async factory method to get the initialized instance.
      final dbHelper = await DatabaseHelper.create();
      // Now you can safely use the database.
      await dbHelper.deleteEmp(int.parse(id));
    }
  }
}

