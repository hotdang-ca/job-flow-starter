import 'package:hive/hive.dart';

part 'quote.g.dart';

@HiveType(typeId: 1)
class QuoteItem {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int qty;

  @HiveField(2)
  final double rate;

  @HiveField(3)
  final double total;

  QuoteItem({
    required this.name,
    required this.qty,
    required this.rate,
    required this.total,
  });
}

@HiveType(typeId: 2)
class Quote {
  @HiveField(0)
  final List<QuoteItem> items;

  @HiveField(1)
  final double subtotal;

  @HiveField(2)
  final double tax;

  @HiveField(3)
  final double total;

  @HiveField(4)
  final String aiSuggestion;

  Quote({
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.aiSuggestion = '',
  });

  factory Quote.empty() {
    return Quote(items: [], subtotal: 0.0, tax: 0.0, total: 0.0);
  }
}
