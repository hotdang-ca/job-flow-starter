import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../data/providers.dart';
import '../../domain/models/job.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.week;

  @override
  Widget build(BuildContext context) {
    final jobsAsync = ref.watch(jobsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: jobsAsync.when(
        data: (jobs) {
          final jobsByDate = _groupJobsByDate(jobs);
          final selectedJobs = _selectedDay == null
              ? []
              : (jobsByDate[DateTime(
                      _selectedDay!.year,
                      _selectedDay!.month,
                      _selectedDay!.day,
                    )] ??
                    []);

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                eventLoader: (day) {
                  return jobsByDate[DateTime(day.year, day.month, day.day)] ??
                      [];
                },
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: selectedJobs.length,
                  itemBuilder: (context, index) {
                    final job = selectedJobs[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.build_circle,
                        color: Colors.blue,
                      ),
                      title: Text(job.customer.name),
                      subtitle: Text(
                        '${job.schedule?.time} - ${job.schedule?.tech}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () => context.push('/job/${job.id}'),
                      ),
                      onTap: () => context.push('/job/${job.id}'),
                    );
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

  Map<DateTime, List<Job>> _groupJobsByDate(List<Job> jobs) {
    final Map<DateTime, List<Job>> data = {};
    for (var job in jobs) {
      if (job.schedule != null) {
        final date = DateTime(
          job.schedule!.date.year,
          job.schedule!.date.month,
          job.schedule!.date.day,
        );
        if (data[date] == null) data[date] = [];
        data[date]!.add(job);
      }
    }
    return data;
  }
}
