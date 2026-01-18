import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../data/providers.dart';
import '../../domain/models/customer.dart';
import '../../domain/models/job.dart';
import '../../domain/models/quote.dart';

class NewLeadScreen extends ConsumerStatefulWidget {
  const NewLeadScreen({super.key});

  @override
  ConsumerState<NewLeadScreen> createState() => _NewLeadScreenState();
}

class _NewLeadScreenState extends ConsumerState<NewLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _urgency = 'week';
  bool _isGenerating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _generateQuoteDescription() async {
    if (_descriptionController.text.isEmpty) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Hey, wait!'),
              content: Text(
                'You need to supply some description content first, before the AI can attempt to complete the assessment.',
              ),
              actions: [
                TextButton(
                  onPressed: () => context.pop(),
                  child: Text('Alright'),
                ),
              ],
            );
          },
        );
        return;
      }
    }

    setState(() => _isGenerating = true);

    // Simulate OpenAI delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock response
    setState(() {
      _isGenerating = false;
      _descriptionController.text =
          "${_descriptionController.text}\n\n[AI Suggestion]: Based on 'painting', standard prep includes wall cleaning, sanding, and 2 coats of premium latex paint.";
    });
  }

  void _saveLead() {
    if (_formKey.currentState!.validate()) {
      final newJob = Job(
        id: const Uuid().v4(),
        customer: Customer(
          name: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          urgency: _urgency,
        ),
        status: 'lead',
        description: _descriptionController.text,
        photos: [], // Mock photo
        notes: [],
        materialsUsed: [],
        invoiceSent: false,
        paid: false,
        createdAt: DateTime.now(),
        quote: Quote.empty(), // Initialize empty quote
      );

      ref.read(jobRepositoryProvider).saveJob(newJob);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Lead')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.map), // Mock map
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _urgency,
              decoration: const InputDecoration(
                labelText: 'Urgency',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'today', child: Text('Today')),
                DropdownMenuItem(value: 'tomorrow', child: Text('Tomorrow')),
                DropdownMenuItem(value: 'week', child: Text('This Week')),
              ],
              onChanged: (v) => setState(() => _urgency = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Job Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateQuoteDescription,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: const Text('AI Generate Details'),
            ),
            const SizedBox(height: 16),
            // Mock Image Picker
            InkWell(
              onTap: () {}, // Mock
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt, color: Colors.grey),
                    Text('Add Photos (Mock)'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveLead,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save Lead'),
            ),
          ],
        ),
      ),
    );
  }
}
