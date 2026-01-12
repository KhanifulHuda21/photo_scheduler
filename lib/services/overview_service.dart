import 'package:supabase_flutter/supabase_flutter.dart';

class OverviewService {
  final _supabase = Supabase.instance.client;

  /// Ringkasan data keuangan
  Future<Map<String, int>> getSummary() async {
    final res = await _supabase
        .from('keuangan')
        .select('harga, dp, sisa');

    int totalMasuk = 0;
    int lunas = 0;
    int belumLunas = 0;

    for (final row in res) {
      final dp = (row['dp'] ?? 0) as int;
      final sisa = (row['sisa'] ?? 0) as int;

      totalMasuk += dp;

      if (sisa == 0) {
        lunas++;
      } else {
        belumLunas++;
      }
    }

    return {
      'totalMasuk': totalMasuk,
      'lunas': lunas,
      'belumLunas': belumLunas,
      'totalInvoice': res.length,
    };
  }
}
