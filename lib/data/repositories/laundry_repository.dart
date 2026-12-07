import '../../domain/models/app_user.dart';
import '../../domain/models/laundry_order.dart';
import '../../domain/models/laundry_service.dart';
import '../services/database_service.dart';

/// Sumber kebenaran tunggal untuk data pengguna, layanan tarif, dan transaksi laundry.
class LaundryRepository {
  LaundryRepository({required this._database});

  final LaundryDatabaseService _database;

  Future<AppUser?> login({
    required String username,
    required String password,
  }) async {
    final row = await _database.authenticate(username, password);
    if (row == null) return null;
    return AppUser.fromMap(row);
  }

  Future<List<LaundryService>> fetchServices() async {
    final rows = await _database.getServices();
    return rows.map(LaundryService.fromMap).toList();
  }

  Future<List<LaundryService>> updateServicePrice({
    required int serviceId,
    required int newPrice,
  }) async {
    final rows = await _database.updateServicePrice(serviceId, newPrice);
    return rows.map(LaundryService.fromMap).toList();
  }

  Future<List<LaundryOrder>> fetchOrders() async {
    final rows = await _database.getOrders();
    return rows.map(LaundryOrder.fromMap).toList();
  }

  Future<LaundryOrder> createOrder({
    required String customerName,
    required String customerPhone,
    required LaundryService service,
    required double weight,
    required PaymentMethod paymentMethod,
    int paidAmount = 0,
  }) async {
    final total = (service.price * weight).round();
    final isPaidNow = paymentMethod != PaymentMethod.later;
    final actualPaid = isPaidNow
        ? (paymentMethod == PaymentMethod.cash && paidAmount >= total
              ? paidAmount
              : total)
        : 0;
    final change = isPaidNow && paymentMethod == PaymentMethod.cash
        ? (actualPaid - total).clamp(0, actualPaid)
        : 0;

    final now = DateTime.now();
    final estimated = now.add(Duration(hours: service.durationHours));

    final created = await _database.createOrder({
      'customer_name': customerName.trim(),
      'customer_phone': customerPhone.trim(),
      'service_id': service.id,
      'service_name': service.name,
      'service_unit': service.unit,
      'unit_price': service.price,
      'weight': weight,
      'total_amount': total,
      'status': OrderStatus.antri.wireValue,
      'payment_status': isPaidNow
          ? PaymentStatus.paid.wireValue
          : PaymentStatus.unpaid.wireValue,
      'payment_method': paymentMethod.wireValue,
      'paid_amount': actualPaid,
      'change_amount': change,
      'created_at_ms': now.millisecondsSinceEpoch,
      'estimated_done_ms': estimated.millisecondsSinceEpoch,
    });

    return LaundryOrder.fromMap(created);
  }

  Future<LaundryOrder> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
  }) async {
    final updated = await _database.updateOrderStatus(
      orderId,
      status.wireValue,
    );
    return LaundryOrder.fromMap(updated);
  }

  Future<LaundryOrder> markOrderPaid({
    required LaundryOrder order,
    PaymentMethod method = PaymentMethod.cash,
    int? paidAmount,
  }) async {
    final effectivePaid = paidAmount != null && paidAmount >= order.totalAmount
        ? paidAmount
        : order.totalAmount;
    final change = method == PaymentMethod.cash
        ? effectivePaid - order.totalAmount
        : 0;

    final updated = await _database.markOrderPaid(
      order.id,
      method: method.wireValue,
      paidAmount: effectivePaid,
      changeAmount: change,
    );
    return LaundryOrder.fromMap(updated);
  }
}
