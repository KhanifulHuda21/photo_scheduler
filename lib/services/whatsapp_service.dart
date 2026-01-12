import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  static Future<void> sendInvoice({
    required String phone,
    required String nama,
    required String paket,
    required String tanggal,
    required int harga,
    required int dp,
    required int sisa,
  }) async {
    final message = '''
*INVOICE PEMOTRETAN*

Nama Klien : $nama
Paket      : $paket
Tanggal    : $tanggal

Harga      : Rp $harga
DP         : Rp $dp
Sisa       : Rp $sisa

Terima kasih 🙏
''';

    final encodedMessage = Uri.encodeComponent(message);

    final url = Uri.parse(
      'https://wa.me/$phone?text=$encodedMessage',
    );

    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Tidak bisa membuka WhatsApp';
    }
  }
}
