import 'package:supabase_flutter/supabase_flutter.dart';

class BookingService {
  final SupabaseClient supabase = Supabase.instance.client;

  /// =========================
  /// GET BOOKING LIST
  /// =========================
  Future<List<Map<String, dynamic>>> getBookings() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final res = await supabase
        .from('bookings')
        .select('''
          id,
          tanggal,
          lokasi,
          status,
          foto_link,
          clients ( nama )
        ''')
        .eq('user_id', user.id)
        .order('tanggal');

    return List<Map<String, dynamic>>.from(res);
  }

  /// =========================
  /// ADD BOOKING
  /// =========================
  Future<Map<String, dynamic>> addBooking({
    required String clientId,
    required String tanggal,
    required String lokasi,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User belum login');

    final res = await supabase
        .from('bookings')
        .insert({
          'user_id': user.id,
          'client_id': clientId,
          'tanggal': tanggal,
          'lokasi': lokasi,
          'status': 'Booked',
        })
        .select()
        .single();

    return Map<String, dynamic>.from(res);
  }

  /// =========================
  /// UPDATE STATUS MANUAL (UNTUK STATUS PAGE)
  /// =========================
  Future<void> updateStatus({
    required String bookingId,
    required String status,
  }) async {
    await supabase
        .from('bookings')
        .update({'status': status})
        .eq('id', bookingId);
  }

  /// =========================
  /// UPDATE FOTO LINK (ONLY LUNAS)
  /// =========================
  Future<void> updateFotoLink({
    required String bookingId,
    required String fotoLink,
  }) async {
    final data = await supabase
        .from('bookings')
        .select('status')
        .eq('id', bookingId)
        .single();

    if (data['status'] != 'Lunas') {
      throw Exception('Foto hanya bisa dikirim jika booking sudah LUNAS');
    }

    await supabase
        .from('bookings')
        .update({
          'foto_link': fotoLink,
          'status': 'Foto Terkirim',
        })
        .eq('id', bookingId);
  }

  /// =========================
  /// DELETE BOOKING
  /// =========================
  Future<void> deleteBooking(String bookingId) async {
    await supabase.from('keuangan').delete().eq('booking_id', bookingId);
    await supabase.from('bookings').delete().eq('id', bookingId);
  }
}
