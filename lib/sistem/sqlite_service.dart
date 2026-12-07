import 'package:flutter/services.dart';
import 'package:laundryflow_mobile/sistem/seed_memori.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';

export 'seed_memori.dart';

/// Kontrak layanan akses basis data SQLite lokal.
abstract interface class LaundryDatabaseService {
  Future<Map<Object?, Object?>?> authenticate(String username, String password);

  Future<List<Map<Object?, Object?>>> getServices();

  Future<List<Map<Object?, Object?>>> updateServicePrice(int id, int price);

  Future<List<Map<Object?, Object?>>> getOrders();

  Future<Map<Object?, Object?>> createOrder(Map<String, Object?> payload);

  Future<Map<Object?, Object?>> updateOrderStatus(int id, String status);

  Future<Map<Object?, Object?>> markOrderPaid(
    int id, {
    required String method,
    required int paidAmount,
    required int changeAmount,
  });
}

/// Bridge SQLite Android (`syaqil_laundry.db`) via MethodChannel dengan fallback memori untuk unit test.
class SqliteDatabaseService implements LaundryDatabaseService {
  SqliteDatabaseService({LaundryDatabaseService? fallback})
    : _fallback = fallback ?? InMemoryLaundryDatabaseService();

  static const MethodChannel _channel = MethodChannel(
    'com.syaqil.laundryflow/sqlite',
  );

  final LaundryDatabaseService _fallback;
  bool _useFallback = false;

  Future<T> _runWithFallback<T>(
    Future<T> Function() channelCall,
    Future<T> Function() fallbackCall,
  ) async {
    if (_useFallback) return fallbackCall();
    try {
      return await channelCall();
    } on MissingPluginException {
      _useFallback = true;
      return fallbackCall();
    }
  }

  @override
  Future<Map<Object?, Object?>?> authenticate(
    String username,
    String password,
  ) {
    return _runWithFallback(
      () => _channel.invokeMapMethod<Object?, Object?>('authenticate', {
        'username': username,
        'password': password,
      }),
      () => _fallback.authenticate(username, password),
    );
  }

  @override
  Future<List<Map<Object?, Object?>>> getServices() {
    return _runWithFallback(() async {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'getServices',
      );
      return raw ?? const [];
    }, () => _fallback.getServices());
  }

  @override
  Future<List<Map<Object?, Object?>>> updateServicePrice(int id, int price) {
    return _runWithFallback(() async {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'updateServicePrice',
        {'id': id, 'price': price},
      );
      return raw ?? const [];
    }, () => _fallback.updateServicePrice(id, price));
  }

  @override
  Future<List<Map<Object?, Object?>>> getOrders() {
    return _runWithFallback(() async {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'getOrders',
      );
      return raw ?? const [];
    }, () => _fallback.getOrders());
  }

  @override
  Future<Map<Object?, Object?>> createOrder(Map<String, Object?> payload) {
    return _runWithFallback(() async {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'createOrder',
        payload,
      );
      if (raw == null) {
        throw StateError('Gagal menyimpan order baru.');
      }
      return raw;
    }, () => _fallback.createOrder(payload));
  }

  @override
  Future<Map<Object?, Object?>> updateOrderStatus(int id, String status) {
    return _runWithFallback(() async {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'updateOrderStatus',
        {'id': id, 'status': status},
      );
      if (raw == null) {
        throw StateError('Order #$id tidak ditemukan.');
      }
      return raw;
    }, () => _fallback.updateOrderStatus(id, status));
  }

  @override
  Future<Map<Object?, Object?>> markOrderPaid(
    int id, {
    required String method,
    required int paidAmount,
    required int changeAmount,
  }) {
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeMapMethod<Object?, Object?>(
          'markOrderPaid',
          {
            'id': id,
            'payment_method': method,
            'paid_amount': paidAmount,
            'change_amount': changeAmount,
          },
        );
        if (raw == null) {
          throw StateError('Order #$id tidak ditemukan.');
        }
        return raw;
      },
      () => _fallback.markOrderPaid(
        id,
        method: method,
        paidAmount: paidAmount,
        changeAmount: changeAmount,
      ),
    );
  }
}

/// Repository sumber kebenaran tunggal untuk pengguna, tarif layanan, dan order laundry.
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
