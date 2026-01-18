import 'package:flutter/material.dart';
import '../../domain/models/job.dart';
import 'package:intl/intl.dart';

class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;

  const JobCard({super.key, required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.simpleCurrency();
    final dateFormat = DateFormat.yMMMd();

    Color statusColor;
    switch (job.status) {
      case 'lead':
        statusColor = Colors.grey;
        break;
      case 'quoted':
        statusColor = Colors.orange;
        break;
      case 'scheduled':
        statusColor = Colors.blue;
        break;
      case 'complete':
        statusColor = Colors.green;
        break;
      case 'paid':
        statusColor = Colors.purple;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.2),
          child: Icon(Icons.work, color: statusColor),
        ),
        title: Text('${job.customer.name} - ${job.description}'),
        subtitle: Text(
          '${job.status.toUpperCase()} • ${dateFormat.format(job.createdAt)}',
          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              job.quote != null
                  ? currencyFormat.format(job.quote!.total)
                  : 'Pending',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
