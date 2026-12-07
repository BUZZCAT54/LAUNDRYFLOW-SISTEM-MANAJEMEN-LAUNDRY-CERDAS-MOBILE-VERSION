/// Peran pengguna aplikasi sesuai hak akses pada proposal LaundryFlow.
enum UserRole {
  owner('owner', 'Owner'),
  cashier('cashier', 'Kasir');

  const UserRole(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static UserRole fromWire(String value) {
    return value == 'owner' ? UserRole.owner : UserRole.cashier;
  }
}

/// Akun pengguna terautentikasi (Pemilik/Admin atau Kasir).
class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String username;
  final String fullName;
  final UserRole role;

  bool get isOwner => role == UserRole.owner;

  factory AppUser.fromMap(Map<Object?, Object?> map) {
    return AppUser(
      id: (map['id'] as num).toInt(),
      username: (map['username'] ?? '').toString(),
      fullName: (map['full_name'] ?? '').toString(),
      role: UserRole.fromWire((map['role'] ?? 'cashier').toString()),
    );
  }
}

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

  LaundryService copyWith({int? price}) {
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

/// Tahapan progres pengerjaan cucian (4 tahap aktif + arsip selesai).
enum OrderStatus {
  antri('antri', 'Antri'),
  dicuci('dicuci', 'Dicuci'),
  disetrika('disetrika', 'Disetrika'),
  siapAmbil('siapAmbil', 'Siap Ambil'),
  selesai('selesai', 'Selesai');

  const OrderStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;

  bool get isActive => this != OrderStatus.selesai;

  bool get isInProcess =>
      this == OrderStatus.antri ||
      this == OrderStatus.dicuci ||
      this == OrderStatus.disetrika;

  int get stepIndex => switch (this) {
    OrderStatus.antri => 0,
    OrderStatus.dicuci => 1,
    OrderStatus.disetrika => 2,
    OrderStatus.siapAmbil => 3,
    OrderStatus.selesai => 4,
  };

  OrderStatus? get next => switch (this) {
    OrderStatus.antri => OrderStatus.dicuci,
    OrderStatus.dicuci => OrderStatus.disetrika,
    OrderStatus.disetrika => OrderStatus.siapAmbil,
    OrderStatus.siapAmbil => OrderStatus.selesai,
    OrderStatus.selesai => null,
  };

  String? get nextActionLabel => switch (this) {
    OrderStatus.antri => 'Naikkan Status ke Dicuci',
    OrderStatus.dicuci => 'Naikkan Status ke Disetrika',
    OrderStatus.disetrika => 'Naikkan Status ke Siap Ambil',
    OrderStatus.siapAmbil => 'Selesaikan & Pindah ke Riwayat',
    OrderStatus.selesai => null,
  };

  static OrderStatus fromWire(String value) {
    return OrderStatus.values.firstWhere(
      (s) => s.wireValue == value,
      orElse: () => OrderStatus.antri,
    );
  }
}

enum PaymentStatus {
  unpaid('unpaid', 'Belum Lunas'),
  paid('paid', 'Lunas');

  const PaymentStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static PaymentStatus fromWire(String value) {
    return value == 'paid' ? PaymentStatus.paid : PaymentStatus.unpaid;
  }
}

enum PaymentMethod {
  later('later', 'Bayar Nanti'),
  cash('cash', 'Tunai'),
  qris('qris', 'QRIS');

  const PaymentMethod(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static PaymentMethod fromWire(String value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.wireValue == value,
      orElse: () => PaymentMethod.later,
    );
  }
}

/// Model transaksi / nota digital laundry (tambah field baru di sini jika ada tugas LC-06).
class LaundryOrder {
  const LaundryOrder({
    required this.id,
    required this.code,
    required this.customerName,
    required this.customerPhone,
    required this.serviceId,
    required this.serviceName,
    required this.serviceUnit,
    required this.unitPrice,
    required this.weight,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.paidAmount,
    required this.changeAmount,
    required this.createdAt,
    required this.estimatedDone,
  });

  final int id;
  final String code;
  final String customerName;
  final String customerPhone;
  final int serviceId;
  final String serviceName;
  final String serviceUnit;
  final int unitPrice;
  final double weight;
  final int totalAmount;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final int paidAmount;
  final int changeAmount;
  final DateTime createdAt;
  final DateTime estimatedDone;

  bool get isPaid => paymentStatus == PaymentStatus.paid;

  factory LaundryOrder.fromMap(Map<Object?, Object?> map) {
    return LaundryOrder(
      id: (map['id'] as num).toInt(),
      code: (map['code'] ?? '').toString(),
      customerName: (map['customer_name'] ?? '').toString(),
      customerPhone: (map['customer_phone'] ?? '').toString(),
      serviceId: (map['service_id'] as num).toInt(),
      serviceName: (map['service_name'] ?? '').toString(),
      serviceUnit: (map['service_unit'] ?? 'kg').toString(),
      unitPrice: (map['unit_price'] as num).toInt(),
      weight: (map['weight'] as num).toDouble(),
      totalAmount: (map['total_amount'] as num).toInt(),
      status: OrderStatus.fromWire((map['status'] ?? 'antri').toString()),
      paymentStatus: PaymentStatus.fromWire(
        (map['payment_status'] ?? 'unpaid').toString(),
      ),
      paymentMethod: PaymentMethod.fromWire(
        (map['payment_method'] ?? 'later').toString(),
      ),
      paidAmount: (map['paid_amount'] as num?)?.toInt() ?? 0,
      changeAmount: (map['change_amount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at_ms'] as num).toInt(),
      ),
      estimatedDone: DateTime.fromMillisecondsSinceEpoch(
        (map['estimated_done_ms'] as num).toInt(),
      ),
    );
  }
}
