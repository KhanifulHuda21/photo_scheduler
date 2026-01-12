import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  Future<Map<String, dynamic>> loadData() async {
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser!.id;

    // TOTAL BOOKING
    final bookings = await supabase
        .from('bookings')
        .select('id')
        .eq('user_id', userId);

    // BOOKING LUNAS
    final lunas = await supabase
        .from('bookings')
        .select('id')
        .eq('user_id', userId)
        .eq('status', 'Lunas');

    // TOTAL PEMASUKAN (LUNAS)
    final finance = await supabase
        .from('keuangan')
        .select('harga, sisa')
        .eq('user_id', userId);

    int totalIncome = 0;
    for (final f in finance) {
      if (f['sisa'] == 0) {
        totalIncome += f['harga'] as int;
      }
    }

    return {
      'totalBooking': bookings.length,
      'totalLunas': lunas.length,
      'totalIncome': totalIncome,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Overview')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: loadData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _CardInfo(
                  title: 'Total Booking',
                  value: data['totalBooking'].toString(),
                  icon: Icons.event,
                ),
                _CardInfo(
                  title: 'Booking Lunas',
                  value: data['totalLunas'].toString(),
                  icon: Icons.check_circle,
                ),
                _CardInfo(
                  title: 'Total Pemasukan',
                  value: 'Rp ${data['totalIncome']}',
                  icon: Icons.payments,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CardInfo extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _CardInfo({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
