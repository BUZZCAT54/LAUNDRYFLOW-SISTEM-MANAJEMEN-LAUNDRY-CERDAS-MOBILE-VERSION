import 'package:flutter/foundation.dart';
import 'package:laundryflow_mobile/data/repositories/laundry_repository.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';

enum QueueFilter {
  semua('Semua'),
  proses('Proses'),
  siap('Siap'),
  belumLunas('Belum Lunas');

  const QueueFilter(this.label);
  final String label;
}

enum HistoryPeriod {
  hariIni('Hari Ini'),
  tujuhHari('7 Hari'),
  bulanIni('Bulan Ini');

  const HistoryPeriod(this.label);
  final String label;
}

class CustomerSuggestion {
  const CustomerSuggestion({required this.name, required this.phone});
  final String name;
  final String phone;
}

/// Mengelola state antrean order aktif, input order baru, detail nota, riwayat, dan tarif layanan.
class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel({required this._repository});

  final LaundryRepository _repository;

  List<LaundryOrder> _orders = const [];
  List<LaundryOrder> get orders => _orders;

  List<LaundryService> _services = const [];
  List<LaundryService> get services => _services;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  QueueFilter _queueFilter = QueueFilter.semua;
  QueueFilter get queueFilter => _queueFilter;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  HistoryPeriod _historyPeriod = HistoryPeriod.hariIni;
  HistoryPeriod get historyPeriod => _historyPeriod;

  HistoryPeriod _reportPeriod = HistoryPeriod.hariIni;
  HistoryPeriod get reportPeriod => _reportPeriod;

  List<LaundryOrder> get activeOrders =>
      _orders.where((o) => o.status.isActive).toList();

  int get activeCount => activeOrders.length;

  int get processCount =>
      activeOrders.where((o) => o.status.isInProcess).length;

  int get readyCount =>
      activeOrders.where((o) => o.status == OrderStatus.siapAmbil).length;

  int get unpaidActiveCount =>
      activeOrders.where((o) => !o.isPaid).length;

  List<LaundryOrder> get filteredActiveOrders {
    final query = _searchQuery.trim().toLowerCase();
    return activeOrders.where((o) {
      final matchesFilter = switch (_queueFilter) {
        QueueFilter.semua => true,
        QueueFilter.proses => o.status.isInProcess,
        QueueFilter.siap => o.status == OrderStatus.siapAmbil,
        QueueFilter.belumLunas => !o.isPaid,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return o.customerName.toLowerCase().contains(query) ||
          o.code.toLowerCase().contains(query);
    }).toList();
  }

  List<LaundryOrder> get completedOrders {
    final now = DateTime.now();
    return _orders.where((o) {
      if (o.status != OrderStatus.selesai) return false;
      return _matchesPeriod(o.createdAt, now, _historyPeriod);
    }).toList();
  }

  int countCompletedFor(HistoryPeriod period) {
    final now = DateTime.now();
    return _orders
        .where(
          (o) =>
              o.status == OrderStatus.selesai &&
              _matchesPeriod(o.createdAt, now, period),
        )
        .length;
  }

  List<LaundryOrder> get reportOrders {
    final now = DateTime.now();
    return _orders
        .where((o) => _matchesPeriod(o.createdAt, now, _reportPeriod))
        .toList();
  }

  List<LaundryOrder> get reportPaidOrders =>
      reportOrders.where((o) => o.isPaid).toList();

  int get reportPaidTotal =>
      reportPaidOrders.fold(0, (sum, o) => sum + o.totalAmount);

  List<LaundryOrder> get allUnpaidOrders =>
      _orders.where((o) => !o.isPaid).toList();

  int get totalReceivable =>
      allUnpaidOrders.fold(0, (sum, o) => sum + o.totalAmount);

  List<CustomerSuggestion> get recentCustomers {
    final seen = <String>{};
    final result = <CustomerSuggestion>[];
    for (final order in _orders) {
      final key = '${order.customerName.toLowerCase()}|${order.customerPhone}';
      if (seen.add(key)) {
        result.add(
          CustomerSuggestion(
            name: order.customerName,
            phone: order.customerPhone,
          ),
        );
      }
      if (result.length >= 6) break;
    }
    return result;
  }

  LaundryOrder? findOrderById(int id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final servicesFuture = _repository.fetchServices();
      final ordersFuture = _repository.fetchOrders();
      _services = await servicesFuture;
      _orders = await ordersFuture;
    } catch (e) {
      _errorMessage = 'Koneksi data lokal bermasalah: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setQueueFilter(QueueFilter filter) {
    _queueFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setHistoryPeriod(HistoryPeriod period) {
    _historyPeriod = period;
    notifyListeners();
  }

  void setReportPeriod(HistoryPeriod period) {
    _reportPeriod = period;
    notifyListeners();
  }

  Future<LaundryOrder> createOrder({
    required String customerName,
    required String customerPhone,
    required LaundryService service,
    required double weight,
    required PaymentMethod paymentMethod,
    int paidAmount = 0,
  }) async {
    final created = await _repository.createOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      service: service,
      weight: weight,
      paymentMethod: paymentMethod,
      paidAmount: paidAmount,
    );
    _orders = [created, ..._orders];
    notifyListeners();
    return created;
  }

  Future<LaundryOrder> advanceStatus(LaundryOrder order) async {
    final next = order.status.next;
    if (next == null) return order;
    final updated = await _repository.updateOrderStatus(
      orderId: order.id,
      status: next,
    );
    _replaceOrder(updated);
    return updated;
  }

  Future<LaundryOrder> markPaid(
    LaundryOrder order, {
    PaymentMethod method = PaymentMethod.cash,
    int? paidAmount,
  }) async {
    final updated = await _repository.markOrderPaid(
      order: order,
      method: method,
      paidAmount: paidAmount,
    );
    _replaceOrder(updated);
    return updated;
  }

  Future<void> updateServicePrice({
    required int serviceId,
    required int newPrice,
  }) async {
    _services = await _repository.updateServicePrice(
      serviceId: serviceId,
      newPrice: newPrice,
    );
    notifyListeners();
  }

  void _replaceOrder(LaundryOrder updated) {
    _orders = _orders.map((o) => o.id == updated.id ? updated : o).toList();
    notifyListeners();
  }

  bool _matchesPeriod(DateTime target, DateTime now, HistoryPeriod period) {
    return switch (period) {
      HistoryPeriod.hariIni => isSameCalendarDay(target, now),
      HistoryPeriod.tujuhHari => now.difference(target).inDays < 7,
      HistoryPeriod.bulanIni =>
        target.year == now.year && target.month == now.month,
    };
  }
}
