import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';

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
    final selected = _selectedService ??
        (services.isNotEmpty ? services.first : null);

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
                      _buildCustomerSection(suggestions),
                      const SizedBox(height: 14),
                      _buildServicesSection(services, selected),
                      const SizedBox(height: 14),
                      _buildWeightAndPaymentSection(selected),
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

  Widget _buildCustomerSection(List<CustomerSuggestion> suggestions) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Data Pelanggan',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final item = suggestions[index];
                    return ActionChip(
                      label: Text(item.name),
                      backgroundColor: SyaqilTokens.colorPrimarySoft,
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        color: SyaqilTokens.colorPrimaryDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      onPressed: () {
                        _nameController.text = item.name;
                        _phoneController.text = item.phone;
                      },
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Nama Pelanggan',
              style: TextStyle(fontSize: 12, color: SyaqilTokens.colorSlate),
            ),
            const SizedBox(height: 6),
            TextField(
              key: const Key('order_customer_name_field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Contoh: Ibu Rina'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Nomor WhatsApp (untuk kirim nota)',
              style: TextStyle(fontSize: 12, color: SyaqilTokens.colorSlate),
            ),
            const SizedBox(height: 6),
            TextField(
              key: const Key('order_customer_phone_field'),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Contoh: 0812-3456-7890',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(
    List<LaundryService> services,
    LaundryService? selected,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '2. Pilih Layanan',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 520 ? 3 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: 86,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: services.length,
                  itemBuilder: (_, index) {
                    final service = services[index];
                    final isSelected = selected?.id == service.id;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedService = service;
                          if (service.unit == 'pcs' && _weight > 3) {
                            _weight = 1;
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? SyaqilTokens.colorPrimarySoft
                              : SyaqilTokens.colorBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? SyaqilTokens.colorPrimary
                                : SyaqilTokens.colorBorder,
                            width: isSelected ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              service.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected
                                    ? SyaqilTokens.colorPrimaryDark
                                    : SyaqilTokens.colorInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatRupiah(service.price)} / ${service.unit}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: SyaqilTokens.colorSlate,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightAndPaymentSection(LaundryService? selected) {
    final unit = selected?.unit ?? 'kg';
    final rawCash = int.tryParse(
      _cashPaidController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final change = (rawCash != null && rawCash >= _estimatedTotal)
        ? rawCash - _estimatedTotal
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '3. Berat & Status Bayar',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    unit == 'pcs' ? 'Jumlah ($unit)' : 'Berat Cucian ($unit)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SyaqilTokens.colorInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StepperButton(
                  key: const Key('weight_minus_button'),
                  icon: Icons.remove,
                  onTap: () => _stepWeight(unit == 'pcs' ? -1 : -0.5),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    formatWeight(_weight, unit),
                    key: const Key('weight_value_text'),
                    style: const TextStyle(
                      color: SyaqilTokens.colorInk,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _StepperButton(
                  key: const Key('weight_plus_button'),
                  icon: Icons.add,
                  onTap: () => _stepWeight(unit == 'pcs' ? 1 : 0.5),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ChoiceButton(
                    label: 'Bayar Nanti',
                    selected: !_payNow,
                    onTap: () => setState(() => _payNow = false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceButton(
                    label: 'Lunas Sekarang',
                    selected: _payNow,
                    onTap: () => setState(() => _payNow = true),
                  ),
                ),
              ],
            ),
            if (_payNow) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tunai'),
                    selected: _paidMethod == PaymentMethod.cash,
                    onSelected: (_) =>
                        setState(() => _paidMethod = PaymentMethod.cash),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('QRIS'),
                    selected: _paidMethod == PaymentMethod.qris,
                    onSelected: (_) =>
                        setState(() => _paidMethod = PaymentMethod.qris),
                  ),
                ],
              ),
              if (_paidMethod == PaymentMethod.cash) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _cashPaidController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Uang Tunai Diterima (opsional)',
                    hintText: '$_estimatedTotal',
                    suffixText: change > 0
                        ? 'Kembali: ${formatRupiah(change)}'
                        : null,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: SyaqilTokens.colorBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 16,
                    color: SyaqilTokens.colorSlate,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Estimasi Selesai',
                      style: TextStyle(
                        color: SyaqilTokens.colorSlate,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatShortDateTime(_estimatedDone),
                    style: const TextStyle(
                      color: SyaqilTokens.colorInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: SyaqilTokens.colorPrimarySoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: SyaqilTokens.colorPrimaryDark),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? SyaqilTokens.colorPrimarySoft
              : SyaqilTokens.colorBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? SyaqilTokens.colorPrimary
                : SyaqilTokens.colorBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? SyaqilTokens.colorPrimaryDark
                : SyaqilTokens.colorSlate,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
