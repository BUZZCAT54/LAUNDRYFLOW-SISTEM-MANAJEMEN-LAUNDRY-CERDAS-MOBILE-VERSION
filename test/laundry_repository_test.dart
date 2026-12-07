import 'package:flutter_test/flutter_test.dart';
import 'package:laundryflow_mobile/data/repositories/laundry_repository.dart';
import 'package:laundryflow_mobile/data/services/database_service.dart';
import 'package:laundryflow_mobile/data/services/whatsapp_service.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';

void main() {
  group('LaundryRepository & WhatsAppService', () {
    late LaundryRepository repo;
    const wa = WhatsAppService();

    setUp(() {
      repo = LaundryRepository(
        database: InMemoryLaundryDatabaseService(
          now: DateTime(2026, 12, 7, 11, 0),
        ),
      );
    });

    test('authenticates Owner and Kasir, rejects wrong password', () async {
      final owner = await repo.login(
        username: 'owner.desi',
        password: '123456',
      );
      expect(owner, isNotNull);
      expect(owner!.role, UserRole.owner);

      final kasir = await repo.login(
        username: 'kasir.outlet1',
        password: '123456',
      );
      expect(kasir, isNotNull);
      expect(kasir!.role, UserRole.cashier);

      final invalid = await repo.login(
        username: 'owner.desi',
        password: 'wrong',
      );
      expect(invalid, isNull);
    });

    test('calculates total and change accurately on order creation', () async {
      final services = await repo.fetchServices();
      final cuciKomplit = services.firstWhere((s) => s.name == 'Cuci Komplit');

      final order = await repo.createOrder(
        customerName: 'Budi Santoso',
        customerPhone: '0812-9988-7766',
        service: cuciKomplit,
        weight: 4.0,
        paymentMethod: PaymentMethod.cash,
        paidAmount: 50000,
      );

      expect(order.code, 'SQL-105');
      expect(order.totalAmount, 28000);
      expect(order.paidAmount, 50000);
      expect(order.changeAmount, 22000);
      expect(order.paymentStatus, PaymentStatus.paid);
      expect(order.status, OrderStatus.antri);
    });

    test('advances 4-stage status sequentially and settles payment', () async {
      final orders = await repo.fetchOrders();
      final rinaOrder = orders.firstWhere((o) => o.code == 'SQL-104');
      expect(rinaOrder.status, OrderStatus.dicuci);
      expect(rinaOrder.isPaid, isFalse);

      final step1 = await repo.updateOrderStatus(
        orderId: rinaOrder.id,
        status: rinaOrder.status.next!,
      );
      expect(step1.status, OrderStatus.disetrika);

      final step2 = await repo.updateOrderStatus(
        orderId: step1.id,
        status: step1.status.next!,
      );
      expect(step2.status, OrderStatus.siapAmbil);

      final paid = await repo.markOrderPaid(
        order: step2,
        method: PaymentMethod.cash,
        paidAmount: 30000,
      );
      expect(paid.isPaid, isTrue);
      expect(paid.changeAmount, 2000);

      final message = wa.buildMessage(paid);
      expect(message, contains('SIAP DIAMBIL'));
      expect(wa.normalizePhone(paid.customerPhone), '6281234567890');
    });

    test(
      'updates service tarif and reflects immediately in fetchServices',
      () async {
        final services = await repo.fetchServices();
        final target = services.first;

        final updated = await repo.updateServicePrice(
          serviceId: target.id,
          newPrice: 8000,
        );
        expect(updated.firstWhere((s) => s.id == target.id).price, 8000);
      },
    );
  });
}
