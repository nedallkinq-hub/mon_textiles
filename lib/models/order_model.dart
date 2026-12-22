class OrderItem {
  final String fabricName;
  final double meters;
  final String? notes;

  OrderItem({
    required this.fabricName,
    required this.meters,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'fabricName': fabricName,
        'meters': meters,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };

  factory OrderItem.fromMap(Map<dynamic, dynamic> map) => OrderItem(
        fabricName: (map['fabricName'] ?? '').toString(),
        meters: double.tryParse((map['meters'] ?? 0).toString()) ?? 0,
        notes: map['notes']?.toString(),
      );
}

class TextileOrder {
  static const String companyName = 'شركة شيخ الزور - MON TEXTILES';
  static const String approvedPhone = '0951967887';
  static const List<String> fabricTypes = [
    'لاميرا',
    'بيلا',
    'لوليا',
    '2303',
    'كاترس',
    'حبة رز',
    'تاليانا',
    'قماش آخر',
  ];

  final String? id;
  final String customerName;
  final String customerPhone;
  final String status;
  final int createdAt;
  final List<OrderItem> items;

  TextileOrder({
    this.id,
    required this.customerName,
    required this.customerPhone,
    this.status = 'new',
    required this.createdAt,
    required this.items,
  });

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'approvedPhone': approvedPhone,
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'status': status,
        'createdAt': createdAt,
        'items': items.map((e) => e.toMap()).toList(),
      };

  factory TextileOrder.fromMap(String id, Map<dynamic, dynamic> map) {
    final rawItems = map['items'];
    final parsedItems = <OrderItem>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map) {
          parsedItems.add(OrderItem.fromMap(entry));
        }
      }
    } else if (rawItems is Map) {
      for (final entry in rawItems.values) {
        if (entry is Map) {
          parsedItems.add(OrderItem.fromMap(entry));
        }
      }
    }

    return TextileOrder(
      id: id,
      customerName: (map['customerName'] ?? '').toString(),
      customerPhone: (map['customerPhone'] ?? '').toString(),
      status: (map['status'] ?? 'new').toString(),
      createdAt: int.tryParse((map['createdAt'] ?? 0).toString()) ?? 0,
      items: parsedItems,
    );
  }
}
