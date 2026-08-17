// models/employee.dart
class Employee {
  String id;
  final String name;
  final String email;
  final String phone;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

   // Setter for 'id'
  set myValue(String value) {
    // Optional: Add validation or other logic here before assigning the value
    if (value.isNotEmpty) {
      id = value;
    }
  }

  // Convert an employee into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'email': email, 'phone': phone};
  }

  // Implement toString to make it easier to see information about
  // each employee when using the print statement.
  @override
  String toString() {
    return 'Employee{name: $name, email: $email, phone: $phone}';
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
    );
  }

}
