import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee_model.dart';
import '../view_models/attendance_view_model.dart';
import '../view_models/employee_view_model.dart';
import 'attendance_form_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  Employee? _chosenEmployee;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeViewModel>(context, listen: false).loadEmployees().then((_) {

        final employeeVM = Provider.of<EmployeeViewModel>(context, listen: false);
        if (employeeVM.employees.isNotEmpty) {
          setState(() {
            _chosenEmployee = employeeVM.employees.first;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceVM = Provider.of<AttendanceViewModel>(context);
    final employeeVM = Provider.of<EmployeeViewModel>(context);

    return Scaffold(
      body: employeeVM.isLoading || attendanceVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Pilih Karyawan (<select>)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<Employee>(
                    value: _chosenEmployee,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    isExpanded: true,
                    hint: const Text("Pilih Karyawan"),

                    items: employeeVM.employees.map((Employee employee) {
                      return DropdownMenuItem<Employee>(
                        value: employee,
                        child: Text("${employee.name} (${employee.position})"),
                      );
                    }).toList(),
                    onChanged: (Employee? newValue) {
                      setState(() {
                        _chosenEmployee = newValue;
                      });
                    },
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: _chosenEmployee?.id == null ? null : () async {
                      bool success = await attendanceVM.doCheckIn(_chosenEmployee!.id!);
                      _showSnackBar(context, attendanceVM.message, success);
                    },
                    child: const Text('Check-In (Absen Masuk)', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 12),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: _chosenEmployee?.id == null ? null : () async {
                      bool success = await attendanceVM.doCheckOut(_chosenEmployee!.id!);
                      _showSnackBar(context, attendanceVM.message, success);
                    },
                    child: const Text('Check-Out (Absen Pulang)', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 30),

                  OutlinedButton(
                    onPressed: _chosenEmployee == null ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AttendanceFormView(selectedEmployee: _chosenEmployee!),
                        ),
                      );
                    },
                    child: const Text('Form Pengajuan Izin / Sakit / Cuti'),
                  ),
                ],
              ),
            ),
    );
  }

  void _showSnackBar(BuildContext context, String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }
}