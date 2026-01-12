import 'package:supabase_flutter/supabase_flutter.dart';

class FinanceService {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getFinances() async {
    final userId = supabase.auth.currentUser!.id;

    final res = await supabase
        .from('keuangan')
        .select('''
          id,
          harga,
          dp,
          sisa,
          bookings (
            id,
            tanggal,
            status,
            clients (
              nama,
              paket_foto,
              no_hp
            )
          )
        ''')
        .eq('user_id', userId)
        .order('tanggal', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  /// ADD FINANCE (DP AWAL)
  Future<void> addFinance({
    required String bookingId,
    required int harga,
    required int dp,
  }) async {
    final userId = supabase.auth.currentUser!.id;
    final sisa = harga - dp;

    await supabase.from('keuangan').insert({
      'user_id': userId,
      'booking_id': bookingId,
      'harga': harga,
      'dp': dp,
      'sisa': sisa,
      'tanggal': DateTime.now().toIso8601String(),
    });

    await _updateBookingStatus(
      bookingId: bookingId,
      dp: dp,
      sisa: sisa,
    );
  }

  /// PELUNASAN
  Future<void> addPayment({
    required String financeId,
    required String bookingId,
    required int harga,
    required int dpLama,
    required int bayar,
  }) async {
    final dpBaru = dpLama + bayar;
    final sisaBaru = harga - dpBaru;

    await supabase.from('keuangan').update({
      'dp': dpBaru,
      'sisa': sisaBaru,
    }).eq('id', financeId);

    await _updateBookingStatus(
      bookingId: bookingId,
      dp: dpBaru,
      sisa: sisaBaru,
    );
  }

  /// UPDATE STATUS BOOKING
  Future<void> _updateBookingStatus({
    required String bookingId,
    required int dp,
    required int sisa,
  }) async {
    String status = 'Booked';

    if (dp > 0 && sisa > 0) {
      status = 'DP Masuk';
    } else if (sisa <= 0) {
      status = 'Lunas';
    }

    await supabase
        .from('bookings')
        .update({'status': status})
        .eq('id', bookingId);
  }

  Future<void> deleteFinance(String id) async {
    await supabase.from('keuangan').delete().eq('id', id);
  }
}
