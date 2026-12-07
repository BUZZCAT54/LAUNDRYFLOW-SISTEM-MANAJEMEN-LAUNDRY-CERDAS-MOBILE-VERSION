import 'package:flutter/services.dart';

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

/// Implementasi SQLite melalui Android MethodChannel (`syaqil_laundry.db`).
/// Otomatis jatuh ke penyimpanan memori bila platform bukan Android (mis. Linux test).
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
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
          'getServices',
        );
        return raw ?? const [];
      },
      () => _fallback.getServices(),
    );
  }

  @override
  Future<List<Map<Object?, Object?>>> updateServicePrice(int id, int price) {
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
          'updateServicePrice',
          {'id': id, 'price': price},
        );
        return raw ?? const [];
      },
      () => _fallback.updateServicePrice(id, price),
    );
  }

  @override
  Future<List<Map<Object?, Object?>>> getOrders() {
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
          'getOrders',
        );
        return raw ?? const [];
      },
      () => _fallback.getOrders(),
    );
  }

  @override
  Future<Map<Object?, Object?>> createOrder(Map<String, Object?> payload) {
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeMapMethod<Object?, Object?>(
          'createOrder',
          payload,
        );
        if (raw == null) {
          throw StateError('Gagal menyimpan order baru.');
        }
        return raw;
      },
      () => _fallback.createOrder(payload),
    );
  }

  @override
  Future<Map<Object?, Object?>> updateOrderStatus(int id, String status) {
    return _runWithFallback(
      () async {
        final raw = await _channel.invokeMapMethod<Object?, Object?>(
          'updateOrderStatus',
          {'id': id, 'status': status},
        );
        if (raw == null) {
          throw StateError('Order #$id tidak ditemukan.');
        }
        return raw;
      },
      () => _fallback.updateOrderStatus(id, status),
    );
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

/// Penyimpanan memori dengan seed data Syaqil Laundry untuk pengujian unit/widget dan Linux fallback.
class InMemoryLaundryDatabaseService implements LaundryDatabaseService {
  InMemoryLaundryDatabaseService({DateTime? now}) {
    final clock = now ?? DateTime.now();
    _seed(clock);
  }

  final List<Map<String, Object?>> _users = [
    {
      'id': 1,
      'username': 'owner.desi',
      'password': '123456',
      'full_name': 'Desi Gusrianita',
      'role': 'owner',
    },
    {
      'id': 2,
      'username': 'kasir.outlet1',
      'password': '123456',
      'full_name': 'Karyawan',
      'role': 'cashier',
    },
  ];

  final List<Map<String, Object?>> _services = [
    {
      'id': 1,
      'name': 'Cuci Komplit',
      'price': 7000,
      'unit': 'kg',
      'duration_hours': 24,
    },
    {
      'id': 2,
      'name': 'Cuci Kering',
      'price': 5000,
      'unit': 'kg',
      'duration_hours': 24,
    },
    {
      'id': 3,
      'name': 'Setrika Saja',
      'price': 4000,
      'unit': 'kg',
      'duration_hours': 24,
    },
    {
      'id': 4,
      'name': 'Express 1 Hari',
      'price': 10000,
      'unit': 'kg',
      'duration_hours': 24,
    },
    {
      'id': 5,
      'name': 'Bedcover Besar',
      'price': 35000,
      'unit': 'pcs',
      'duration_hours': 48,
    },
  ];

  final List<Map<String, Object?>> _orders = [];
  int _nextId = 8;
  int _nextCodeNum = 105;

  void _seed(DateTime now) {
    final baseMs = now.millisecondsSinceEpoch;
    const hourMs = 3600000;
    const dayMs = 24 * hourMs;

    _orders.addAll([
      {
        'id': 7,
        'code': 'SQL-104',
        'customer_name': 'Ibu Rina',
        'customer_phone': '081234567890',
        'service_id': 1,
        'service_name': 'Cuci Komplit',
        'service_unit': 'kg',
        'unit_price': 7000,
        'weight': 4.0,
        'total_amount': 28000,
        'status': 'dicuci',
        'payment_status': 'unpaid',
        'payment_method': 'later',
        'paid_amount': 0,
        'change_amount': 0,
        'created_at_ms': baseMs - 30 * 60000,
        'estimated_done_ms': baseMs + 24 * hourMs,
      },
      {
        'id': 6,
        'code': 'SQL-103',
        'customer_name': 'Pak Hendra',
        'customer_phone': '081363451122',
        'service_id': 4,
        'service_name': 'Express 1 Hari',
        'service_unit': 'kg',
        'unit_price': 10000,
        'weight': 3.0,
        'total_amount': 30000,
        'status': 'siapAmbil',
        'payment_status': 'paid',
        'payment_method': 'qris',
        'paid_amount': 30000,
        'change_amount': 0,
        'created_at_ms': baseMs - hourMs,
        'estimated_done_ms': baseMs + 23 * hourMs,
      },
      {
        'id': 5,
        'code': 'SQL-102',
        'customer_name': 'Mbak Sari',
        'customer_phone': '085274889900',
        'service_id': 5,
        'service_name': 'Bedcover Besar',
        'service_unit': 'pcs',
        'unit_price': 35000,
        'weight': 1.0,
        'total_amount': 35000,
        'status': 'disetrika',
        'payment_status': 'paid',
        'payment_method': 'cash',
        'paid_amount': 35000,
        'change_amount': 0,
        'created_at_ms': baseMs - 2 * hourMs,
        'estimated_done_ms': baseMs + 46 * hourMs,
      },
      {
        'id': 4,
        'code': 'SQL-101',
        'customer_name': 'Mas Bima',
        'customer_phone': '082284110055',
        'service_id': 3,
        'service_name': 'Setrika Saja',
        'service_unit': 'kg',
        'unit_price': 4000,
        'weight': 5.0,
        'total_amount': 20000,
        'status': 'antri',
        'payment_status': 'unpaid',
        'payment_method': 'later',
        'paid_amount': 0,
        'change_amount': 0,
        'created_at_ms': baseMs - 2 * hourMs,
        'estimated_done_ms': baseMs + 22 * hourMs,
      },
      {
        'id': 3,
        'code': 'SQL-100',
        'customer_name': 'Ibu Dewi',
        'customer_phone': '081266778899',
        'service_id': 1,
        'service_name': 'Cuci Komplit',
        'service_unit': 'kg',
        'unit_price': 7000,
        'weight': 6.0,
        'total_amount': 42000,
        'status': 'selesai',
        'payment_status': 'paid',
        'payment_method': 'cash',
        'paid_amount': 50000,
        'change_amount': 8000,
        'created_at_ms': baseMs - 3 * hourMs,
        'estimated_done_ms': baseMs + 21 * hourMs,
      },
      {
        'id': 2,
        'code': 'SQL-099',
        'customer_name': 'Pak Agus',
        'customer_phone': '085355443322',
        'service_id': 2,
        'service_name': 'Cuci Kering',
        'service_unit': 'kg',
        'unit_price': 5000,
        'weight': 3.0,
        'total_amount': 15000,
        'status': 'selesai',
        'payment_status': 'paid',
        'payment_method': 'qris',
        'paid_amount': 15000,
        'change_amount': 0,
        'created_at_ms': baseMs - 4 * hourMs,
        'estimated_done_ms': baseMs + 20 * hourMs,
      },
      {
        'id': 1,
        'code': 'SQL-098',
        'customer_name': 'Kak Nadia',
        'customer_phone': '081270001122',
        'service_id': 1,
        'service_name': 'Cuci Komplit',
        'service_unit': 'kg',
        'unit_price': 7000,
        'weight': 5.0,
        'total_amount': 35000,
        'status': 'selesai',
        'payment_status': 'paid',
        'payment_method': 'cash',
        'paid_amount': 35000,
        'change_amount': 0,
        'created_at_ms': baseMs - 3 * dayMs,
        'estimated_done_ms': baseMs - 2 * dayMs,
      },
    ]);
  }

  @override
  Future<Map<Object?, Object?>?> authenticate(
    String username,
    String password,
  ) async {
    final normalized = username.trim().toLowerCase();
    for (final user in _users) {
      if ((user['username'] as String).toLowerCase() == normalized &&
          user['password'] == password) {
        return {
          'id': user['id'],
          'username': user['username'],
          'full_name': user['full_name'],
          'role': user['role'],
        };
      }
    }
    return null;
  }

  @override
  Future<List<Map<Object?, Object?>>> getServices() async {
    return _services.map((s) => Map<Object?, Object?>.from(s)).toList();
  }

  @override
  Future<List<Map<Object?, Object?>>> updateServicePrice(
    int id,
    int price,
  ) async {
    for (final service in _services) {
      if (service['id'] == id) {
        service['price'] = price;
      }
    }
    return getServices();
  }

  @override
  Future<List<Map<Object?, Object?>>> getOrders() async {
    return _orders.map((o) => Map<Object?, Object?>.from(o)).toList();
  }

  @override
  Future<Map<Object?, Object?>> createOrder(
    Map<String, Object?> payload,
  ) async {
    final row = Map<String, Object?>.from(payload);
    row['id'] = _nextId++;
    row['code'] = 'SQL-${_nextCodeNum++}';
    _orders.insert(0, row);
    return Map<Object?, Object?>.from(row);
  }

  @override
  Future<Map<Object?, Object?>> updateOrderStatus(int id, String status) async {
    for (final order in _orders) {
      if (order['id'] == id) {
        order['status'] = status;
        return Map<Object?, Object?>.from(order);
      }
    }
    throw StateError('Order #$id tidak ditemukan.');
  }

  @override
  Future<Map<Object?, Object?>> markOrderPaid(
    int id, {
    required String method,
    required int paidAmount,
    required int changeAmount,
  }) async {
    for (final order in _orders) {
      if (order['id'] == id) {
        order['payment_status'] = 'paid';
        order['payment_method'] = method;
        order['paid_amount'] = paidAmount;
        order['change_amount'] = changeAmount;
        return Map<Object?, Object?>.from(order);
      }
    }
    throw StateError('Order #$id tidak ditemukan.');
  }
}
