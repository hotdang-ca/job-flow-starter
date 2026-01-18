import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/lead/new_lead_screen.dart';
import 'presentation/quote/quote_builder_screen.dart';
import 'presentation/calendar/calendar_screen.dart';
import 'presentation/job_detail/job_detail_screen.dart';
import 'presentation/invoice/invoice_preview_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(
      path: '/new-lead',
      builder: (context, state) => const NewLeadScreen(),
    ),
    GoRoute(
      path: '/quote/:id',
      builder: (context, state) =>
          QuoteBuilderScreen(jobId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/schedule',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(
      path: '/job/:id',
      builder: (context, state) =>
          JobDetailScreen(jobId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/invoice/:id',
      builder: (context, state) =>
          InvoicePreviewScreen(jobId: state.pathParameters['id']!),
    ),
  ],
);
