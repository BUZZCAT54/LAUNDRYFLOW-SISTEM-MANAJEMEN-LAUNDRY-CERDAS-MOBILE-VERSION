import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/widgets/order_form_sections.dart';

/// Layar 3: Input Order Baru & Perhitungan Biaya Otomatis.
class CreateOrderView extends StatefulWidget {
  const CreateOrderView({super.key, required this.viewModel});

  final OrdersViewModel viewModel;

  @override
  State<CreateOrderView> createState() => _CreateOrderViewState();
}

class _CreateOrderViewState extends State<CreateOrderView> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cashPaidController = TextEditingController();

  LaundryService? _selectedService;
  double _weight = 4.0;
  bool _payNow = false;
  PaymentMethod _paidMethod = PaymentMethod.cash;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final services = widget.viewModel.services;
    if (services.isNotEmpty) {
      _selectedService = services.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cashPaidController.dispose();
    super.dispose();
  }

  // Kalkulasi total harga otomatis dari tarif layanan * berat/jumlah
  int get _estimatedTotal {
    final service = _selectedService;
    if (service == null) return 0;
    return (service.price * _weight).round();
  }

  DateTime get _estimatedDone {
    final hours = _selectedService?.durationHours ?? 24;
    return DateTime.now().add(Duration(hours: hours));
  }

  void _stepWeight(double delta) {
    final next = (_weight + delta).clamp(0.5, 99.0);
    setState(() => _weight = double.parse(next.toStringAsFixed(1)));
  }

  // Validasi input wajib dan simpan transaksi baru ke SQLite
  Future<void> _saveOrder() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final service = _selectedService;

    if (name.isEmpty || phone.isEmpty || service == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama pelanggan dan nomor WhatsApp wajib diisi.'),
        ),
      );
      return;
    }

    final paymentMethod = _payNow ? _paidMethod : PaymentMethod.later;
    final rawCash = int.tryParse(
      _cashPaidController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    if (paymentMethod == PaymentMethod.cash &&
        rawCash != null &&
        rawCash < _estimatedTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nominal tunai kurang dari total tagihan.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final created = await widget.viewModel.createOrder(
        customerName: name,
        customerPhone: phone,
        service: service,
        weight: _weight,
        paymentMethod: paymentMethod,
        paidAmount: rawCash ?? _estimatedTotal,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.viewModel.services;
    final suggestions = widget.viewModel.recentCustomers;
    final selected =
        _selectedService ?? (services.isNotEmpty ? services.first : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Order Baru')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomerFormSection(
                        nameController: _nameController,
                        phoneController: _phoneController,
                        suggestions: suggestions,
                      ),
                      const SizedBox(height: 14),
                      ServicePickerSection(
                        services: services,
                        selected: selected,
                        onSelected: (service) {
                          setState(() {
                            _selectedService = service;
                            if (service.unit == 'pcs' && _weight > 3) {
                              _weight = 1;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      WeightPaymentSection(
                        unit: selected?.unit ?? 'kg',
                        weight: _weight,
                        payNow: _payNow,
                        paidMethod: _paidMethod,
                        estimatedTotal: _estimatedTotal,
                        estimatedDone: _estimatedDone,
                        cashPaidController: _cashPaidController,
                        onStepWeight: _stepWeight,
                        onTogglePayNow: (value) =>
                            setState(() => _payNow = value),
                        onMethodChanged: (method) =>
                            setState(() => _paidMethod = method),
                        onCashChanged: () => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildCheckoutBar(),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar() {
    return Container(
      decoration: const BoxDecoration(
        color: SyaqilTokens.colorWhite,
        border: Border(top: BorderSide(color: SyaqilTokens.colorBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total Estimasi',
                          style: TextStyle(
                            color: SyaqilTokens.colorSlate,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          formatRupiah(_estimatedTotal),
                          key: const Key('order_estimated_total'),
                          style: const TextStyle(
                            color: SyaqilTokens.colorInk,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: FilledButton(
                      key: const Key('save_order_button'),
                      onPressed: _saving ? null : _saveOrder,
                      child: _saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: SyaqilTokens.colorWhite,
                              ),
                            )
                          : const Text('Simpan Order'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
