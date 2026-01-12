class InvoiceService {
  static String buildInvoice(Map<String, dynamic> f) {
    return '''
*INVOICE PEMOTRETAN*

Nama Klien : ${f['nama'] ?? '-'}
Paket      : ${f['paket'] ?? '-'}
Tanggal    : ${f['tanggal'] ?? '-'}

Harga      : Rp ${f['harga'] ?? 0}
DP         : Rp ${f['dp'] ?? 0}
Sisa       : Rp ${f['sisa'] ?? 0}

Terima kasih 🙏
''';
  }
}
