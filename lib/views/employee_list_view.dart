import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/employee_view_model.dart';
import 'employee_form_view.dart';

class EmployeeListView extends StatefulWidget {
  const EmployeeListView({super.key});

  @override
  State<EmployeeListView> createState() => _EmployeeListViewState();
}

class _EmployeeListViewState extends State<EmployeeListView> {
  @override
  void initState() {
    super.initState();
    Provider.of<EmployeeViewModel>(context, listen: false).loadEmployees();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Karyawan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<EmployeeViewModel>(context, listen: false).loadEmployees(),
          )
        ],
      ),
      body: Consumer<EmployeeViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading && viewModel.employees.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage.isNotEmpty && viewModel.employees.isEmpty) {
            return Center(child: Text(viewModel.errorMessage));
          }

          if (viewModel.employees.isEmpty) {
            return const Center(child: Text('Tidak ada data karyawan.'));
          }

          return ListView.builder(
            itemCount: viewModel.employees.length,
            itemBuilder: (context, index) {
              final employee = viewModel.employees[index];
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
                              builder: (_) => EmployeeFormView(employee: employee, viewModel: viewModel),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          if (employee.id != null) {
                            bool del = await viewModel.removeEmployee(employee.id!);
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

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EmployeeFormView(viewModel: Provider.of<EmployeeViewModel>(context, listen: false)),
            ),
          );
        },
      ),
    );
  }
}