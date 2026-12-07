import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';
import 'package:url_launcher/url_launcher.dart';

/// Utilitas normalisasi nomor WhatsApp Indonesia (628...) dan peluncur tautan wa.me.
class WhatsAppService {
  const WhatsAppService();

  /// Mengubah nomor lokal seperti `0812-3456-7890` atau `+62812...` menjadi `6281234567890`.
  String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('62')) {
      return digits;
    }
    return '62$digits';
  }

  /// Menyusun isi pesan nota digital atau pemberitahuan cucian siap diambil.
  String buildMessage(LaundryOrder order) {
    final qty = formatWeight(order.weight, order.serviceUnit);
    final total = formatRupiah(order.totalAmount);
    final est = formatShortDateTime(order.estimatedDone);

    if (order.status == OrderStatus.siapAmbil) {
      return '*SYAQIL LAUNDRY EKSPRESS*\n'
          'Halo ${order.customerName},\n'
          'Cucian Anda dengan nota *#${order.code}* sudah *SIAP DIAMBIL*.\n\n'
          '• Layanan: ${order.serviceName} ($qty)\n'
          '• Total Tagihan: $total\n'
          '• Status Bayar: ${order.paymentStatus.label}\n\n'
          'Silakan datang ke Jl. Empat Lima, Balai Gadang, Padang.\n'
          'Terima kasih telah mencuci di Syaqil Laundry!';
    }

    return '*NOTA DIGITAL SYAQIL LAUNDRY*\n'
        'No. Nota: *#${order.code}*\n'
        'Pelanggan: ${order.customerName}\n'
        'Layanan: ${order.serviceName} ($qty x ${formatRupiah(order.unitPrice)})\n'
        'Status Cucian: *${order.status.label}*\n'
        'Estimasi Selesai: $est WIB\n'
        'Total Tagihan: *$total*\n'
        'Status Bayar: ${order.paymentStatus.label} (${order.paymentMethod.label})\n\n'
        'Simpan pesan ini sebagai bukti nota digital Anda.';
  }

  Uri buildWhatsAppUri(LaundryOrder order) {
    final phone = normalizePhone(order.customerPhone);
    final text = Uri.encodeComponent(buildMessage(order));
    return Uri.parse('https://wa.me/$phone?text=$text');
  }

  Future<bool> openWhatsApp(LaundryOrder order) async {
    final uri = buildWhatsAppUri(order);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
