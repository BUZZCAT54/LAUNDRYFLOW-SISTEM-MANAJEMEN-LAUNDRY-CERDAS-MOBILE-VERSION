import 'package:flutter/foundation.dart';
import 'package:laundryflow_mobile/sistem/sqlite_service.dart';
import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// 1. LOGIKA LOGIN & HAK AKSES (RBAC)
// ============================================================================

/// Mengelola autentikasi, pemilihan peran (Owner/Kasir), dan opsi "Ingat saya".
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._repository, this._enablePrefs = true});

  static const _prefUsernameKey = 'remembered_username';
  static const _prefRoleKey = 'remembered_role';

  final LaundryRepository _repository;
  final bool _enablePrefs;

  UserRole _selectedRole = UserRole.owner;
  UserRole get selectedRole => _selectedRole;

  bool _rememberMe = true;
  bool get rememberMe => _rememberMe;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  String _initialUsername = 'owner.desi';
  String get initialUsername => _initialUsername;

  Future<void> loadSavedPreferences() async {
    if (!_enablePrefs) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUsername = prefs.getString(_prefUsernameKey);
      final savedRole = prefs.getString(_prefRoleKey);
      if (savedRole != null) {
        _selectedRole = UserRole.fromWire(savedRole);
      }
      if (savedUsername != null && savedUsername.isNotEmpty) {
        _initialUsername = savedUsername;
      }
      notifyListeners();
    } catch (_) {
      // Abaikan jika SharedPreferences belum tersedia di lingkungan uji.
    }
  }

  void selectRole(UserRole role) {
    if (_selectedRole == role) return;
    _selectedRole = role;
    _errorMessage = null;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  String defaultDemoUsernameFor(UserRole role) {
    return role == UserRole.owner ? 'owner.desi' : 'kasir.outlet1';
  }

  // Aturan validasi login sebelum cek ke SQLite (ubah di sini untuk LC-01)
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      _errorMessage = 'Username dan password wajib diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _repository.login(
        username: trimmed,
        password: password,
      );
      if (user == null) {
        _errorMessage = 'Username atau password salah.';
        return false;
      }

      _currentUser = user;
      _selectedRole = user.role;
      await _persistRememberedUser(user);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistRememberedUser(AppUser user) async {
    if (!_enablePrefs) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString(_prefUsernameKey, user.username);
        await prefs.setString(_prefRoleKey, user.role.wireValue);
        _initialUsername = user.username;
      } else {
        await prefs.remove(_prefUsernameKey);
        await prefs.remove(_prefRoleKey);
      }
    } catch (_) {}
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}

// ============================================================================
// 2. LOGIKA ANTREAN, SEARCH, FILTER, COUNTER, RIWAYAT & LAPORAN
// ============================================================================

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

/// Mengelola seluruh state order, filter/search, counter, riwayat, dan tarif layanan.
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

  // --- Counter & Summary Antrean (ubah di sini untuk LC-08) ---
  List<LaundryOrder> get activeOrders =>
      _orders.where((o) => o.status.isActive).toList();

  int get activeCount => activeOrders.length;

  int get processCount =>
      activeOrders.where((o) => o.status.isInProcess).length;

  int get readyCount =>
      activeOrders.where((o) => o.status == OrderStatus.siapAmbil).length;

  int get unpaidActiveCount => activeOrders.where((o) => !o.isPaid).length;

  // --- Pencarian, Filter & Urutan Antrean (ubah di sini untuk LC-02 / LC-03) ---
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

  // --- Filter Periode Riwayat ---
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

  // --- Ringkasan Omzet & Piutang Owner ---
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
