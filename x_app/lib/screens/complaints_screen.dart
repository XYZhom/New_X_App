import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/complaint.dart';
import 'new_complaint_screen.dart';
import 'new_complaint_screen.dart';
import 'package:intl/intl.dart';

class ComplaintsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final complaints = data.complaints;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NewComplaintScreen()),
              );
            },
            icon: Icon(Icons.add),
            label: Text('Подать заявление / жалобу'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: complaints.length,
            itemBuilder: (ctx, i) {
              final complaint = complaints[i];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ExpansionTile(
                  title: Text(complaint.title),
                  subtitle: Text('${DateFormat.yMMMd('ru').format(complaint.date)} • ${_statusText(complaint.status)}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(complaint.description),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _statusText(String status) {
    switch (status) {
      case 'pending':
        return 'На рассмотрении';
      case 'in_progress':
        return 'В работе';
      case 'resolved':
        return 'Решено';
      default:
        return status;
    }
  }
}