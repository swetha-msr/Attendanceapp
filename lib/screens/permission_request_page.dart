import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PermissionRequestPage extends StatefulWidget {
  final String employeeId;
  final String name;

  PermissionRequestPage({required this.employeeId, required this.name});

  @override
  _PermissionRequestPageState createState() => _PermissionRequestPageState();
}

class _PermissionRequestPageState extends State<PermissionRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final hoursController = TextEditingController();
  final reasonController = TextEditingController();

  bool isSubmitting = false;

  Future<void> submitPermission() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isSubmitting = true);
      try {
        await FirebaseFirestore.instance.collection('permission_requests').add({
          'employeeId': widget.employeeId,
          'name': widget.name,
          'hours': hoursController.text.trim(),
          'reason': reasonController.text.trim(),
          'status': 'Pending',
          'timestamp': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permission Request Submitted')),
        );

        // Clear the form
        hoursController.clear();
        reasonController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e')),
        );
      } finally {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    hoursController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Permission Hours")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: hoursController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "How many hours?",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter number of hours";
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: reasonController,
                decoration: InputDecoration(
                  labelText: "Reason",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter a reason";
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: isSubmitting ? null : submitPermission,
                child: isSubmitting
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Submit Permission"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
