import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryflow_mobile/data/repositories/laundry_repository.dart';
import 'package:laundryflow_mobile/data/services/database_service.dart';
import 'package:laundryflow_mobile/main.dart';

void main() {
  LaundryRepository createTestRepo() {
    return LaundryRepository(
      database: InMemoryLaundryDatabaseService(
        now: DateTime(2026, 12, 7, 11, 0),
      ),
    );
  }

  testWidgets('Owner sees 3 tabs, creates order, and edits service tarif', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      LaundryFlowApp(repository: createTestRepo(), enablePrefs: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun'), findsOneWidget);
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('SYAQIL LAUNDRY'), findsOneWidget);
    expect(find.text('Order'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);

    // Create a new order
    await tester.tap(find.byKey(const Key('new_order_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('order_customer_name_field')),
      'Pak Adi',
    );
    await tester.enterText(
      find.byKey(const Key('order_customer_phone_field')),
      '081211223344',
    );
    await tester.ensureVisible(find.byKey(const Key('weight_plus_button')));
    await tester.tap(find.byKey(const Key('weight_plus_button')));
    await tester.pumpAndSettle();
    expect(find.text('4.5 kg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('save_order_button')));
    await tester.pumpAndSettle();

    expect(find.text('Nota #SQL-105'), findsOneWidget);
    expect(find.byKey(const Key('advance_status_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('advance_status_button')));
    await tester.pumpAndSettle();
    expect(find.text('Naikkan Status ke Disetrika'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('mark_paid_button')));
    await tester.tap(find.byKey(const Key('mark_paid_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Lunas'), findsOneWidget);

    // Return to Beranda, check Riwayat, then open Laporan & Tarif
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();

    expect(find.text('Khusus Owner'), findsOneWidget);
    expect(find.text('Kelola Tarif Layanan'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('edit_tarif_1')));
    await tester.tap(find.byKey(const Key('edit_tarif_1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit_tarif_price_field')),
      '7500',
    );
    await tester.tap(find.byKey(const Key('save_tarif_button')));
    await tester.pumpAndSettle();
    expect(find.text('Rp 7.500 / kg'), findsOneWidget);
  });

  testWidgets('Kasir RBAC hides Laporan tab and adapts to tablet layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      LaundryFlowApp(repository: createTestRepo(), enablePrefs: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('role_tab_cashier')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Order'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Laporan'), findsNothing);
  });
}
