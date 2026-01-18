import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 0)
class Customer {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String phone;

  @HiveField(2)
  final String address;

  @HiveField(3)
  final String urgency; // 'today', 'tomorrow', 'week'

  Customer({
    required this.name,
    required this.phone,
    required this.address,
    required this.urgency,
  });
}
