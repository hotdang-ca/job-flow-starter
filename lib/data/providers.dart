import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'repositories/job_repository.dart';
import 'repositories/mock_job_repository.dart';
import '../domain/models/job.dart';

// Ensure this provider is overridden in main if needed, or defaults to Mock for now.
final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return MockJobRepository();
});

final jobsStreamProvider = StreamProvider.autoDispose<List<Job>>((ref) {
  final repository = ref.watch(jobRepositoryProvider);
  return repository.watchJobs();
});
