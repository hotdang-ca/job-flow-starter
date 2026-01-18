import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../data/providers.dart';
import '../../domain/models/job.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch all jobs and find the one we match (inefficient for large DB but fine for this demo)
    final jobsAsync = ref.watch(jobsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: jobsAsync.when(
        data: (jobs) {
          final job = jobs.firstWhere(
            (j) => j.id == jobId,
            orElse: () => throw Exception('Job not found'),
          );
          return _buildContent(context, ref, job);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Job job) {
    int currentStep = 0;
    switch (job.status) {
      case 'lead':
        currentStep = 0;
        break;
      case 'quoted':
        currentStep = 1;
        break;
      case 'scheduled':
        currentStep = 2;
        break;
      case 'complete':
        currentStep = 3;
        break;
      case 'paid':
        currentStep = 4;
        break;
    }

    return ListView(
      children: [
        _buildStatusStepper(currentStep),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(job),
              const Divider(),
              _buildActionButtons(context, ref, job),
              const Divider(),
              _buildDetails(job),
              const SizedBox(height: 16),
              const Text(
                'Notes & Photos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              _buildNotesSection(context, ref, job),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusStepper(int currentStep) {
    // Custom horizontal stepper or just use Stepper widget?
    // Stepper widget is vertical by default or horizontal but takes a lot of space.
    // Let's use a simple Row of icons/text.
    final steps = ['Lead', 'Quoted', 'Scheduled', 'Done', 'Paid'];
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: steps.asMap().entries.map((entry) {
          final index = entry.key;
          final title = entry.value;
          final isActive = index <= currentStep;
          return Column(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: isActive ? Colors.blue : Colors.grey[300],
                child: isActive
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? Colors.black : Colors.grey,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeader(Job job) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          job.customer.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          job.customer.address,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Chip(label: Text('Urgency: ${job.customer.urgency.toUpperCase()}')),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, Job job) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: [
        if (job.status == 'lead')
          ElevatedButton.icon(
            icon: const Icon(Icons.calculate),
            label: const Text('Build Quote'),
            onPressed: () => context.push('/quote/${job.id}'),
          ),
        if (job.status == 'quoted')
          ElevatedButton.icon(
            icon: const Icon(Icons.check_circle),
            label: const Text('Approve & Schedule'),
            onPressed: () => _showScheduleDialog(context, ref, job),
          ),
        if (job.status == 'quoted')
          OutlinedButton(
            child: const Text('Edit Quote'),
            onPressed: () => context.push('/quote/${job.id}'),
          ),
        if (job.status == 'scheduled')
          ElevatedButton.icon(
            icon: const Icon(Icons.calendar_today),
            label: const Text('View Schedule'),
            onPressed: () => context.push('/schedule'),
          ),
        if (job.status == 'scheduled')
          ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Mark Complete'),
            onPressed: () => _updateStatus(ref, job, 'complete'),
          ),
        if (job.status == 'complete')
          ElevatedButton.icon(
            icon: const Icon(Icons.receipt),
            label: const Text('View Invoice'),
            onPressed: () => context.push('/invoice/${job.id}'),
          ),
      ],
    );
  }

  Widget _buildDetails(Job job) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Description',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(job.description),
        if (job.quote != null && job.quote!.items.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Quote Summary',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('Total: \$${job.quote!.total.toStringAsFixed(2)}'),
        ],
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context, WidgetRef ref, Job job) {
    // Simple mock text field for adding mock notes or just listing existing
    return Column(
      children: [
        ...job.notes.map(
          (n) => ListTile(leading: const Icon(Icons.note), title: Text(n)),
        ),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Add a note...',
            suffixIcon: Icon(Icons.send),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              final updatedJob = job.copyWith(notes: [...job.notes, value]);
              ref.read(jobRepositoryProvider).saveJob(updatedJob);
            }
          },
        ),
      ],
    );
  }

  Future<void> _showScheduleDialog(
    BuildContext context,
    WidgetRef ref,
    Job job,
  ) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null) return;

    if (!context.mounted) return;
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (pickedTime == null) return;

    if (!context.mounted) return;
    final String? pickedTech = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Technician'),
        children: ['You', 'Crew 1', 'Crew 2']
            .map(
              (tech) => SimpleDialogOption(
                onPressed: () => context.pop(tech),
                child: Text(tech),
              ),
            )
            .toList(),
      ),
    );
    if (pickedTech == null) return;
    if (!context.mounted) return;

    final schedule = JobSchedule(
      date: pickedDate,
      time: pickedTime.format(context),
      tech: pickedTech,
    );

    final updatedJob = job.copyWith(status: 'scheduled', schedule: schedule);

    ref.read(jobRepositoryProvider).saveJob(updatedJob);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Job Scheduled for ${DateFormat.yMMMd().format(pickedDate)} at ${pickedTime.format(context)}',
          ),
        ),
      );
      context
          .pop(); // Go back to dashboard or stay? Usually stay or go to schedule.
      // User flow: Approve -> Schedule -> Dialog Done.
      // Let's stay on the page so they see it updated (Riverpod streams updates).
    }
  }

  void _updateStatus(WidgetRef ref, Job job, String status) {
    final updatedJob = job.copyWith(status: status);
    ref.read(jobRepositoryProvider).saveJob(updatedJob);
  }
}
