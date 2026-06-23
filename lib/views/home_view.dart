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
  // Simpan ID-nya saja untuk kontrol Dropdown agar terhindar dari error "Instance of Employee"
  int? _chosenEmployeeId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Menjalankan load data karyawan saat aplikasi pertama dibuka
      Provider.of<EmployeeViewModel>(context, listen: false).loadEmployees().then((_) {
        final employeeVM = Provider.of<EmployeeViewModel>(context, listen: false);
        if (employeeVM.employees.isNotEmpty) {
          setState(() {
            // Set default ke ID dari karyawan pertama
            _chosenEmployeeId = employeeVM.employees.first.id;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceVM = Provider.of<AttendanceViewModel>(context);
    final employeeVM = Provider.of<EmployeeViewModel>(context);

    // Cari objek Employee utuh berdasarkan ID yang sedang dipilih untuk dikirim ke Form Izin
    Employee? selectedEmployee;
    try {
      selectedEmployee = employeeVM.employees.firstWhere(
        (emp) => emp.id == _chosenEmployeeId,
      );
    } catch (_) {
      selectedEmployee = null;
    }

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
                    "Pilih Karyawan untuk Absensi",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // DropdownButton menggunakan tipe data primitif int? sebagai pembanding nilai (value)
                  DropdownButtonFormField<int?>(
                    value: _chosenEmployeeId,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    isExpanded: true,
                    hint: const Text("Pilih Karyawan"),
                    
                    // Membuat list item dengan menyaring ID duplikat dari response API
                    items: () {
                      List<DropdownMenuItem<int?>> dropdownItems = [];
                      final trackedIds = <int>{};

                      for (var employee in employeeVM.employees) {
                        if (employee.id != null && !trackedIds.contains(employee.id)) {
                          trackedIds.add(employee.id!);
                          dropdownItems.add(
                            DropdownMenuItem<int?>(
                              value: employee.id, // Menyimpan ID saja
                              child: Text("${employee.name} (${employee.position})"),
                            ),
                          );
                        }
                      }
                      return dropdownItems;
                    }(),
                    onChanged: (int? newValue) {
                      setState(() {
                        _chosenEmployeeId = newValue;
                      });
                    },
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: _chosenEmployeeId == null ? null : () async {
                      bool success = await attendanceVM.doCheckIn(_chosenEmployeeId!);
                      _showSnackBar(context, attendanceVM.message, success);
                    },
                    child: const Text('Check-In (Absen Masuk)', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 12),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: _chosenEmployeeId == null ? null : () async {
                      bool success = await attendanceVM.doCheckOut(_chosenEmployeeId!);
                      _showSnackBar(context, attendanceVM.message, success);
                    },
                    child: const Text('Check-Out (Absen Pulang)', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 30),

                  OutlinedButton(
                    onPressed: _chosenEmployeeId == null || selectedEmployee == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AttendanceFormView(
                                  selectedEmployee: selectedEmployee!, // Mengirim objek Employee yang valid
                                ),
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