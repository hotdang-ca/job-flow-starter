import '../../domain/models/job.dart';

abstract class JobRepository {
  Future<List<Job>> getJobs();
  Future<Job?> getJob(String id);
  Future<void> saveJob(Job job); // create or update
  Future<void> deleteJob(String id);
  Stream<List<Job>> watchJobs();
}
