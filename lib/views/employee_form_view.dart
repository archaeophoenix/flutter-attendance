import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../view_models/employee_view_model.dart';

class EmployeeFormView extends StatefulWidget {
  final Employee? employee; // Jika tidak null, berarti mode Edit
  final EmployeeViewModel viewModel;

  const EmployeeFormView({super.key, this.employee, required this.viewModel});

  @override
  State<EmployeeFormView> createState() => _EmployeeFormViewState();
}

class _EmployeeFormViewState extends State<EmployeeFormView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _positionController;
  late TextEditingController _statusController;
  late TextEditingController _joinDateController;

  bool get isEditMode => widget.employee != null;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.employee?.code ?? '');
    _nameController = TextEditingController(text: widget.employee?.name ?? '');
    _emailController = TextEditingController(text: widget.employee?.email ?? '');
    _phoneController = TextEditingController(text: widget.employee?.phone ?? '');
    _positionController = TextEditingController(text: widget.employee?.position ?? '');
    _statusController = TextEditingController(text: widget.employee?.status ?? '');
    _joinDateController = TextEditingController(
      text: widget.employee != null ? widget.employee!.joinDate.toIso8601String() : '',
    );

  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _statusController.dispose();
    _joinDateController.dispose();
    super.dispose();
  }

  void _onSubmit() async {
    if (_formKey.currentState!.validate()) {
      bool success;
      final DateTime joinDate = DateTime.tryParse(_joinDateController.text) ?? DateTime.now();

      if (isEditMode) {
        success = await widget.viewModel.editEmployee(
          widget.employee!.id!,
          _codeController.text,
          _nameController.text,
          _emailController.text,
          _phoneController.text,
          _positionController.text,
          _statusController.text,
          joinDate,
        );
      } else {
        success = await widget.viewModel.saveEmployee(
          _codeController.text,
          _nameController.text,
          _emailController.text,
          _phoneController.text,
          _positionController.text,
          _statusController.text,
          joinDate,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? 'Berhasil menyimpan data' : 'Gagal menyimpan data')),
        );
        if (success) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditMode ? 'Edit Karyawan' : 'Tambah Karyawan')),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(labelText: 'Kode Karyawan', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Kode wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nama Karyawan', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Email wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Telepon', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Telepon wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _positionController,
                    decoration: const InputDecoration(labelText: 'Jabatan', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Jabatan wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _statusController,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Status wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _joinDateController,
                    decoration: const InputDecoration(labelText: 'Tanggal Bergabung', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Tanggal bergabung wajib diisi' : null,
                  ),
                  const SizedBox(height: 20),
                  widget.viewModel.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: _onSubmit,
                          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                          child: const Text('Simpan'),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}