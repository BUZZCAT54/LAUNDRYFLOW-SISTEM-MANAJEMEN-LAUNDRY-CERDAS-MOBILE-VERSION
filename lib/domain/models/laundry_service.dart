/// Master layanan dan tarif laundry di Syaqil Laundry Ekspress.
class LaundryService {
  const LaundryService({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.durationHours,
  });

  final int id;
  final String name;
  final int price;
  final String unit;
  final int durationHours;

  LaundryService copyWith({
    int? price,
  }) {
    return LaundryService(
      id: id,
      name: name,
      price: price ?? this.price,
      unit: unit,
      durationHours: durationHours,
    );
  }

  factory LaundryService.fromMap(Map<Object?, Object?> map) {
    return LaundryService(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '').toString(),
      price: (map['price'] as num).toInt(),
      unit: (map['unit'] ?? 'kg').toString(),
      durationHours: (map['duration_hours'] as num?)?.toInt() ?? 24,
    );
  }
}
