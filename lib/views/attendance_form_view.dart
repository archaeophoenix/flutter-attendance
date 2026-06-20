import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee_model.dart';
import '../view_models/attendance_view_model.dart';

class AttendanceFormView extends StatefulWidget {
  final Employee selectedEmployee;

  const AttendanceFormView({Key? key, required this.selectedEmployee}) : super(key: key);

  @override
  State<AttendanceFormView> createState() => _AttendanceFormViewState();
}

class _AttendanceFormViewState extends State<AttendanceFormView> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: "2026-08-04");
  final _noteController = TextEditingController();
  String _selectedStatus = 'Sick';

  final List<String> _statusOptions = ['Sick', 'Leave', 'Permit'];

  @override
  Widget build(BuildContext context) {
    final attendanceVM = Provider.of<AttendanceViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Form Ketidakhadiran')),
      body: attendanceVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          "Pengajuan untuk: ${widget.selectedEmployee.name} (${widget.selectedEmployee.position})",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      decoration: const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'Tanggal wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: _statusOptions.map((String val) {
                        return DropdownMenuItem<String>(value: val, child: Text(val));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(labelText: 'Keterangan / Catatan', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'Catatan wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: widget.selectedEmployee.id == null ? null : () async {
                        if (_formKey.currentState!.validate()) {
                          bool success = await attendanceVM.doSubmitAbsence(
                            widget.selectedEmployee.id!,
                            _dateController.text,
                            _selectedStatus,
                            _noteController.text,
                          );
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(attendanceVM.message),
                              backgroundColor: success ? Colors.green : Colors.red,
                            ),
                          );

                          if (success) Navigator.pop(context);
                        }
                      },
                      child: const Text('Kirim Pengajuan'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}