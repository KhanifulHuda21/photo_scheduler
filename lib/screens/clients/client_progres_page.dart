import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClientProgressPage extends StatefulWidget {
  final String clientId;

  const ClientProgressPage({super.key, required this.clientId});

  @override
  State<ClientProgressPage> createState() => _ClientProgressPageState();
}

class _ClientProgressPageState extends State<ClientProgressPage> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final res = await supabase
        .from('clients')
        .select('''
          nama,
          tanggal_acara,
          alamat,
          paket_foto,
          bookings (
            id,
            tanggal,
            lokasi,
            status,
            foto_link,
            keuangan (
              harga,
              dp,
              sisa
            )
          )
        ''')
        .eq('id', widget.clientId)
        .single();

    setState(() {
      data = res;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final booking = data!['bookings'] != null &&
            (data!['bookings'] as List).isNotEmpty
        ? data!['bookings'][0]
        : null;

    final finance = booking?['keuangan'] != null &&
            (booking['keuangan'] as List).isNotEmpty
        ? booking['keuangan'][0]
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Klien')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _sectionTitle('DATA KLIEN'),
            _info('Nama', data!['nama']),
            _info('Tanggal', data!['tanggal_acara']),
            _info('Lokasi', data!['alamat']),
            _info('Paket', data!['paket_foto']),

            const SizedBox(height: 20),

            _sectionTitle('STATUS BOOKING'),
            booking == null
                ? const Text('Belum ada booking')
                : _statusBadge(booking['status']),

            const SizedBox(height: 20),

            _sectionTitle('KEUANGAN'),
            finance == null
                ? const Text('Belum ada data keuangan')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _info('Harga', 'Rp ${finance['harga']}'),
                      _info('DP', 'Rp ${finance['dp']}'),
                      _info('Sisa', 'Rp ${finance['sisa']}'),
                    ],
                  ),

            const SizedBox(height: 20),

            _sectionTitle('LINK FOTO'),
            booking?['foto_link'] == null
                ? const Text('Belum ada link foto')
                : SelectableText(
                    booking!['foto_link'],
                    style: const TextStyle(color: Colors.blue),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _info(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('$label : ${value ?? '-'}'),
    );
  }

  Widget _statusBadge(String status) {
    Color color = Colors.grey;
    if (status == 'DP Masuk') color = Colors.orange;
    if (status == 'Lunas') color = Colors.green;
    if (status == 'Foto Terkirim') color = Colors.blue;

    return Chip(
      label: Text(status),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color),
    );
  }
}
