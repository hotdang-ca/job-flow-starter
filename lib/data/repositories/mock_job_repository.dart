import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:rxdart/rxdart.dart';
import '../../domain/models/job.dart';
import '../../domain/models/customer.dart';
import '../../domain/models/quote.dart';
import 'job_repository.dart';

class MockJobRepository implements JobRepository {
  late Box<Job> _box;
  final _jobsSubject = BehaviorSubject<List<Job>>();

  MockJobRepository() {
    _init();
  }

  Future<void> _init() async {
    // Hive should be initialized in main already, but we need to open the box here or in main
    // Assuming Hive.initFlutter() and adapters are registered in main.
    _box = await Hive.openBox<Job>('jobs');

    if (_box.isEmpty) {
      await _seedData();
    }

    _updateStream();
  }

  Future<void> _seedData() async {
    final jobs = [
      // 1. Quoted - Jane Doe Kitchen Repaint
      Job(
        id: const Uuid().v4(),
        customer: Customer(
          name: 'Jane Doe',
          phone: '204-555-0101',
          address: '123 Portage Ave',
          urgency: 'week',
        ),
        status: 'quoted',
        description:
            'Kitchen repaint. Walls, trim, and ceiling. Color: Swiss Coffee.',
        photos: [],
        quote: Quote(
          items: [
            QuoteItem(name: 'Prep walls', qty: 1, rate: 150.0, total: 150.0),
            QuoteItem(
              name: 'Premium paint (Gal)',
              qty: 2,
              rate: 75.0,
              total: 150.0,
            ),
            QuoteItem(name: 'Labour', qty: 4, rate: 75.0, total: 300.0),
          ],
          subtotal: 600.0,
          tax: 72.0,
          total: 672.0,
          aiSuggestion: 'Consider adding trim repair.',
        ),
        schedule: null,
        notes: [],
        materialsUsed: [],
        invoiceSent: false,
        paid: false,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      // 2. Scheduled - John Smith Dryer Repair
      Job(
        id: const Uuid().v4(),
        customer: Customer(
          name: 'John Smith',
          phone: '204-555-0102',
          address: '456 Main St',
          urgency: 'today',
        ),
        status: 'scheduled',
        description: 'Dryer making loud banging noise.',
        photos: [],
        quote: Quote(
          items: [
            QuoteItem(name: 'Diagnostic Fee', qty: 1, rate: 80.0, total: 80.0),
          ],
          subtotal: 80.0,
          tax: 9.6,
          total: 89.6,
        ),
        schedule: JobSchedule(
          date: DateTime.now().add(const Duration(days: 1)),
          tech: 'You',
          time: '10:00 AM',
        ),
        notes: ['Gate code: 1234'],
        materialsUsed: [],
        invoiceSent: false,
        paid: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      // 3. Unpaid/Complete - Mary Window Blinds
      Job(
        id: const Uuid().v4(),
        customer: Customer(
          name: 'Mary Johnson',
          phone: '204-555-0103',
          address: '789 Broadway',
          urgency: 'week',
        ),
        status: 'complete',
        description: 'Install new hunter douglas blinds in living room.',
        photos: [],
        quote: Quote(
          items: [
            QuoteItem(
              name: 'Blinds Installation',
              qty: 3,
              rate: 50.0,
              total: 150.0,
            ),
          ],
          subtotal: 150.0,
          tax: 18.0,
          total: 168.0,
        ),
        schedule: JobSchedule(
          date: DateTime.now().subtract(const Duration(days: 1)),
          tech: 'Crew 1',
          time: '2:00 PM',
        ),
        notes: [],
        materialsUsed: ['Screws', 'Anchors'],
        invoiceSent: true,
        paid: false,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];

    for (var job in jobs) {
      await _box.put(job.id, job);
    }
  }

  void _updateStream() {
    _jobsSubject.add(_box.values.toList());
  }

  @override
  Future<List<Job>> getJobs() async {
    // wait for init if needed? Hive openBox is a future.
    // Ideally we ensure box is open before calling this.
    if (!_box.isOpen) await _init();
    return _box.values.toList();
  }

  @override
  Future<Job?> getJob(String id) async {
    if (!_box.isOpen) await _init();
    return _box.get(id);
  }

  @override
  Future<void> saveJob(Job job) async {
    if (!_box.isOpen) await _init();
    await _box.put(job.id, job);
    _updateStream();
  }

  @override
  Future<void> deleteJob(String id) async {
    if (!_box.isOpen) await _init();
    await _box.delete(id);
    _updateStream();
  }

  @override
  Stream<List<Job>> watchJobs() {
    return _jobsSubject.stream;
  }
}
