import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';

/// Bagian 1 Form Order: input nama, nomor WhatsApp, dan chip pelanggan lama.
class CustomerFormSection extends StatelessWidget {
  const CustomerFormSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.suggestions,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final List<CustomerSuggestion> suggestions;

  @override
  Widget build(BuildContext context) {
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
                        nameController.text = item.name;
                        phoneController.text = item.phone;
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
              controller: nameController,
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
              controller: phoneController,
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
}

/// Bagian 2 Form Order: grid pemilihan layanan beserta tarif terkini.
class ServicePickerSection extends StatelessWidget {
  const ServicePickerSection({
    super.key,
    required this.services,
    required this.selected,
    required this.onSelected,
  });

  final List<LaundryService> services;
  final LaundryService? selected;
  final ValueChanged<LaundryService> onSelected;

  @override
  Widget build(BuildContext context) {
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
                      onTap: () => onSelected(service),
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
}

/// Bagian 3 Form Order: stepper berat/jumlah, metode bayar, hitung kembalian & estimasi selesai.
class WeightPaymentSection extends StatelessWidget {
  const WeightPaymentSection({
    super.key,
    required this.unit,
    required this.weight,
    required this.payNow,
    required this.paidMethod,
    required this.estimatedTotal,
    required this.estimatedDone,
    required this.cashPaidController,
    required this.onStepWeight,
    required this.onTogglePayNow,
    required this.onMethodChanged,
    required this.onCashChanged,
  });

  final String unit;
  final double weight;
  final bool payNow;
  final PaymentMethod paidMethod;
  final int estimatedTotal;
  final DateTime estimatedDone;
  final TextEditingController cashPaidController;
  final ValueChanged<double> onStepWeight;
  final ValueChanged<bool> onTogglePayNow;
  final ValueChanged<PaymentMethod> onMethodChanged;
  final VoidCallback onCashChanged;

  @override
  Widget build(BuildContext context) {
    final rawCash = int.tryParse(
      cashPaidController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final change = (rawCash != null && rawCash >= estimatedTotal)
        ? rawCash - estimatedTotal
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
                  onTap: () => onStepWeight(unit == 'pcs' ? -1 : -0.5),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    formatWeight(weight, unit),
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
                  onTap: () => onStepWeight(unit == 'pcs' ? 1 : 0.5),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ChoiceButton(
                    label: 'Bayar Nanti',
                    selected: !payNow,
                    onTap: () => onTogglePayNow(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceButton(
                    label: 'Lunas Sekarang',
                    selected: payNow,
                    onTap: () => onTogglePayNow(true),
                  ),
                ),
              ],
            ),
            if (payNow) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tunai'),
                    selected: paidMethod == PaymentMethod.cash,
                    onSelected: (_) => onMethodChanged(PaymentMethod.cash),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('QRIS'),
                    selected: paidMethod == PaymentMethod.qris,
                    onSelected: (_) => onMethodChanged(PaymentMethod.qris),
                  ),
                ],
              ),
              if (paidMethod == PaymentMethod.cash) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: cashPaidController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => onCashChanged(),
                  decoration: InputDecoration(
                    labelText: 'Uang Tunai Diterima (opsional)',
                    hintText: '$estimatedTotal',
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
                    formatShortDateTime(estimatedDone),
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
