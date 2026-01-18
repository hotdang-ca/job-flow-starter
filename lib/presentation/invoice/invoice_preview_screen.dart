import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/providers.dart';
import '../../domain/models/job.dart';

class InvoicePreviewScreen extends ConsumerWidget {
  final String jobId;
  const InvoicePreviewScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Preview')),
      body: FutureBuilder<Job?>(
        future: ref.read(jobRepositoryProvider).getJob(jobId),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final job = snapshot.data!;
          return PdfPreview(
            build: (format) => _generateInvoice(job, format),
            actions: [
              if (!job.paid)
                PdfPreviewAction(
                  icon: const Icon(Icons.payment),
                  onPressed: (context, build, pageFormat) async {
                    // Mock Payment
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Processing Payment...')),
                    );
                    await Future.delayed(const Duration(seconds: 2));
                    // Update job
                    if (context.mounted) {
                      final updatedJob = job.copyWith(
                        paid: true,
                        status: 'paid',
                      );
                      ref.read(jobRepositoryProvider).saveJob(updatedJob);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Payment Successful!')),
                      );
                    }
                    // Refresh not automatic here unless we watch, but PdfPreview is static.
                    // We might need to handle UI update.
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Future<Uint8List> _generateInvoice(Job job, PdfPageFormat format) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'INVOICE',
                      style: pw.TextStyle(
                        fontSize: 40,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'St. James Trades',
                      style: const pw.TextStyle(fontSize: 20),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bill To:'),
                      pw.Text(
                        job.customer.name,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(job.customer.address),
                      pw.Text(job.customer.phone),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Invoice Date: ${DateTime.now().toString().split(' ')[0]}',
                      ),
                      pw.Text('Job ID: ${job.id.substring(0, 8)}'),
                      pw.Text(
                        'Status: ${job.paid ? "PAID" : "DUE"}',
                        style: pw.TextStyle(
                          color: job.paid ? PdfColors.green : PdfColors.red,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 40),
              if (job.quote != null)
                pw.TableHelper.fromTextArray(
                  headers: ['Item', 'Qty', 'Rate', 'Total'],
                  data: job.quote!.items
                      .map(
                        (item) => [
                          item.name,
                          item.qty.toString(),
                          '\$${item.rate.toStringAsFixed(2)}',
                          '\$${item.total.toStringAsFixed(2)}',
                        ],
                      )
                      .toList(),
                  border: null,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.grey300,
                  ),
                  cellHeight: 30,
                  cellAlignments: {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.centerRight,
                    2: pw.Alignment.centerRight,
                    3: pw.Alignment.centerRight,
                  },
                ),
              pw.Divider(),
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Subtotal: \$${job.quote?.subtotal.toStringAsFixed(2) ?? "0.00"}',
                    ),
                    pw.Text(
                      'Tax: \$${job.quote?.tax.toStringAsFixed(2) ?? "0.00"}',
                    ),
                    pw.Text(
                      'TOTAL: \$${job.quote?.total.toStringAsFixed(2) ?? "0.00"}',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Thank you for your business!',
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
