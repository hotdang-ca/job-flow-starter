import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers.dart';
import '../../domain/models/job.dart';
import '../../domain/models/quote.dart';

class QuoteBuilderScreen extends ConsumerStatefulWidget {
  final String jobId;
  const QuoteBuilderScreen({super.key, required this.jobId});

  @override
  ConsumerState<QuoteBuilderScreen> createState() => _QuoteBuilderScreenState();
}

class _QuoteBuilderScreenState extends ConsumerState<QuoteBuilderScreen> {
  late Job _job;
  late List<QuoteItem> _items;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    final job = await ref.read(jobRepositoryProvider).getJob(widget.jobId);
    if (job != null) {
      if (mounted) {
        setState(() {
          _job = job;
          // If quote is null, start with empty list. If items exist, use them.
          _items = job.quote?.items.toList() ?? [];
          _isLoading = false;
        });
      }
    }
  }

  void _addItem() {
    setState(() {
      _items.add(QuoteItem(name: 'New Item', qty: 1, rate: 0, total: 0));
    });
  }

  void _updateItem(int index, String? name, int? qty, double? rate) {
    setState(() {
      final old = _items[index];
      final newQty = qty ?? old.qty;
      final newRate = rate ?? old.rate;
      _items[index] = QuoteItem(
        name: name ?? old.name,
        qty: newQty,
        rate: newRate,
        total: newQty * newRate,
      );
    });
  }

  void _deleteItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _tax => _subtotal * 0.12; // Mock 12% tax
  double get _total => _subtotal + _tax;

  Future<void> _saveQuote() async {
    setState(() => _isSaving = true);
    final newQuote = Quote(
      items: _items,
      subtotal: _subtotal,
      tax: _tax,
      total: _total,
      aiSuggestion: _job.quote?.aiSuggestion ?? '',
    );

    // Update job status to 'quoted' if it was 'lead'
    final newStatus = _job.status == 'lead' ? 'quoted' : _job.status;

    final updatedJob = _job.copyWith(quote: newQuote, status: newStatus);
    await ref.read(jobRepositoryProvider).saveJob(updatedJob);

    if (mounted) {
      context.pop();
    }
  }

  Future<void> _aiSuggestItems() async {
    setState(() => _isGenerating = true);
    await Future.delayed(const Duration(seconds: 1)); // Mock API
    setState(() {
      _isGenerating = false;
      // Append suggested items
      _items.addAll([
        QuoteItem(name: 'Recommended: Primer', qty: 1, rate: 45.0, total: 45.0),
        QuoteItem(
          name: 'Recommended: Caulking',
          qty: 2,
          rate: 12.0,
          total: 24.0,
        ),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_isSaving)
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Saving...'),
        ),
      );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote Builder'),
        actions: [
          IconButton(onPressed: _saveQuote, icon: const Icon(Icons.save)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Item')),
                    DataColumn(label: Text('Qty')),
                    DataColumn(label: Text('Rate')),
                    DataColumn(label: Text('Total')),
                    DataColumn(label: Text('')),
                  ],
                  rows: _items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: 250,
                            child: TextFormField(
                              initialValue: item.name,
                              onChanged: (v) =>
                                  _updateItem(index, v, null, null),
                              decoration: const InputDecoration(isDense: true),
                            ),
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 60,
                            child: TextFormField(
                              initialValue: item.qty.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _updateItem(
                                index,
                                null,
                                int.tryParse(v) ?? 1,
                                null,
                              ),
                              decoration: const InputDecoration(isDense: true),
                            ),
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 80,
                            child: TextFormField(
                              initialValue: item.rate.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _updateItem(
                                index,
                                null,
                                null,
                                double.tryParse(v) ?? 0,
                              ),
                              decoration: const InputDecoration(isDense: true),
                            ),
                          ),
                        ),
                        DataCell(Text('\$${item.total.toStringAsFixed(2)}')),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteItem(index),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Item'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _aiSuggestItems,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: const Text('AI Suggestions'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[100],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text('\$${_subtotal.toStringAsFixed(2)}'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tax (12%)'),
                    Text('\$${_tax.toStringAsFixed(2)}'),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '\$${_total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveQuote,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('SAVE QUOTE'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
