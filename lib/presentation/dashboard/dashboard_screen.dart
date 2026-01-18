import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers.dart';
import '../widgets/job_card.dart';
import '../../domain/models/job.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Flow – St. James Trades Inc.')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/new-lead'),
        label: const Text('New Job'),
        icon: const Icon(Icons.add),
      ),
      body: jobsAsync.when(
        data: (jobs) {
          final quotedCount = jobs.where((j) => j.status == 'quoted').length;
          final scheduledCount = jobs
              .where((j) => j.status == 'scheduled')
              .length;
          final unpaidCount = jobs
              .where((j) => j.status == 'complete' && !j.paid)
              .length; // Assuming 'complete' but !paid is unpaid

          return ListView(
            padding: const EdgeInsets.only(bottom: 80),
            children: [
              _buildPipeline(quotedCount, scheduledCount, unpaidCount),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Recent Jobs',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ...jobs.map(
                (job) => JobCard(
                  job: job,
                  onTap: () {
                    if (job.status == 'lead') {
                      // Maybe go to quote builder if lead? Or job detail. User requirement: "Job Detail (/job/:id) – Mobile-first"
                      // New Lead form saves and likely goes to dashboard or Quote Builder.
                      // Let's route to Job Detail by default and allow actions from there.
                      // Dashboard -> JobDetail logic.
                      context.push('/job/${job.id}');
                    } else {
                      context.push('/job/${job.id}');
                    }
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildPipeline(int quoted, int scheduled, int unpaid) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16),
      child: Row(
        children: [
          _buildPipelineCard('Quoted', quoted, Colors.orange),
          _buildPipelineCard('Scheduled', scheduled, Colors.blue),
          _buildPipelineCard('Unpaid', unpaid, Colors.red),
        ],
      ),
    );
  }

  Widget _buildPipelineCard(String title, int count, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        elevation: 0,
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
