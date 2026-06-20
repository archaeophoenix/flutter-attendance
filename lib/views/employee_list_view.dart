import 'package:flutter/material.dart';
import '../view_models/employee_view_model.dart';
import 'employee_form_view.dart';

class EmployeeListView extends StatefulWidget {
  const EmployeeListView({super.key});

  @override
  State<EmployeeListView> createState() => _EmployeeListViewState();
}

class _EmployeeListViewState extends State<EmployeeListView> {
  final EmployeeViewModel _viewModel = EmployeeViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.loadEmployees();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Karyawan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _viewModel.loadEmployees(),
          )
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading && _viewModel.employees.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.errorMessage.isNotEmpty && _viewModel.employees.isEmpty) {
            return Center(child: Text(_viewModel.errorMessage));
          }

          if (_viewModel.employees.isEmpty) {
            return const Center(child: Text('Tidak ada data karyawan.'));
          }

          return ListView.builder(
            itemCount: _viewModel.employees.length,
            itemBuilder: (context, index) {
              final employee = _viewModel.employees[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),

                  title: Text(employee.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Kode: ${employee.code}\nPosisi: ${employee.position}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Edit
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.amber),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EmployeeFormView(employee: employee, viewModel: _viewModel),
                            ),
                          );
                        },
                      ),
                      // Tombol Hapus
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          if (employee.id != null) {
                            bool del = await _viewModel.removeEmployee(employee.id!);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(del ? 'Berhasil menghapus' : 'Gagal menghapus')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Floating Action Button untuk Tambah Data Baru
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EmployeeFormView(viewModel: _viewModel),
            ),
          );
        },
      ),
    );
  }
}