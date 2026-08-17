import 'package:emp_database/models/employee.dart';
import 'package:flutter/material.dart';
import 'services/database_helper.dart';

class AddEditEmployeePage extends StatefulWidget {
  late final Employee? employee;

  // default constructor
  AddEditEmployeePage.empty({super.key}) {
    employee = null;
  }
  
  // parameterised constructor
  AddEditEmployeePage({super.key, required this.employee});

  @override
  State<AddEditEmployeePage> createState() => _AddEditEmployeePageState();
}

class _AddEditEmployeePageState extends State<AddEditEmployeePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  TextEditingController _nameController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  

  @override
  void initState() {
    super.initState();
    if(widget.employee != null && widget.employee?.id != "-1") {
      _nameController = TextEditingController(text: widget.employee!.name);
      _emailController = TextEditingController(text: widget.employee!.email);
      _phoneController = TextEditingController(text: widget.employee!.phone);
    }
  }

  @override
  void dispose() {
    // Dispose the controller when the widget is unmounted
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
/*
  void _updateText() {
    setState(() {
      _myController.text = 'Updated data at ${DateTime.now()}';
    });
  }
*/
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // All validations passed
      print('Name: ${_nameController.text}');
      print('Email: ${_emailController.text}');
      print('Phone: ${_phoneController.text}');

      // prepare Map with data
      final Map<String, dynamic> employee = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      };

      if(widget.employee?.id != null && widget.employee?.id != "-1") {
        // Call updateEmp to update employee data
        updateEmp(Employee(id: widget.employee!.id, name: _nameController.text.trim(), email: _emailController.text.trim(), phone: _phoneController.text.trim()));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Employee Updated')),
        );
        widget.employee?.id = "-1";
      }else{
        // Call addEmp to add new employee
        addEmp(employee);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('New employee Added')),
        );
      }

      // Optionally clear the form
       _nameController.clear();
       _emailController.clear();
       _phoneController.clear();
    }
  }

  void addEmp(Map<String, dynamic> emp) async {
      // Use the async factory method to get the initialized instance.
      final dbHelper = await DatabaseHelper.create();
      // Now you can safely use the database.
      await dbHelper.insertEmp(emp);
  }

  void updateEmp(Employee emp) async {
    // Use the async factory method to get the initialized instance.
      final dbHelper = await DatabaseHelper.create();
      // Now you can safely use the database.
      await dbHelper.updateEmp(emp);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text('Add Employee'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ), 
      body: Container( 
        color: Theme.of(context).colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            //child: SingleChildScrollView(
              child: Column(
                children: [
                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 16),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      if (!emailRegex.hasMatch(value.trim())) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 16),

                  // Phone Field
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(labelText: 'Phone Number'),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Phone number is required';
                      }
                      if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                        return 'Enter a 10-digit phone number';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: _submitForm,
                    child: Text('Submit'),
                  )
                ],
              ),
            //),
          ),
        ),
      ),
    );
  }
}