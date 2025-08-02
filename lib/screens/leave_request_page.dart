import 'package:flutter/material.dart';
import '../../services/leave_service.dart'; // Make sure this has a Firestore submit function

class LeaveRequestPage extends StatefulWidget {
  @override
  _LeaveRequestPageState createState() => _LeaveRequestPageState();
}

class _LeaveRequestPageState extends State<LeaveRequestPage> {
  final TextEditingController reasonController = TextEditingController();
  String? selectedLeaveType;
  DateTime? fromDate;
  DateTime? toDate;

  final List<String> leaveTypes = ['Casual Leave', 'Sick Leave', 'Earned Leave'];

  void _submitLeaveRequest() async {
    if (selectedLeaveType == null || fromDate == null || toDate == null || reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all the fields')),
      );
      return;
    }

    await LeaveService().submitLeaveRequest(
      
      leaveType: selectedLeaveType!,
      reason: reasonController.text,
      fromDate: fromDate!,
      toDate: toDate!,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Leave Request Submitted')),
    );

    // Clear fields after submission
    setState(() {
      selectedLeaveType = null;
      fromDate = null;
      toDate = null;
      reasonController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Leave Request')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedLeaveType,
              hint: Text("Select Leave Type"),
              items: leaveTypes
                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (val) => setState(() => selectedLeaveType = val),
              decoration: InputDecoration(border: OutlineInputBorder()),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    child: Text(fromDate == null ? 'From Date' : fromDate.toString().split(' ')[0]),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => fromDate = picked);
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    child: Text(toDate == null ? 'To Date' : toDate.toString().split(' ')[0]),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => toDate = picked);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitLeaveRequest,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text("Submit Request"),
            ),
          ],
        ),
      ),
    );
  }
}
