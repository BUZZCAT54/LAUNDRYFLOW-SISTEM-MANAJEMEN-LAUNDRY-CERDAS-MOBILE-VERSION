import 'package:flutter/services.dart';

import 'in_memory_database_service.dart';

export 'in_memory_database_service.dart';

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
