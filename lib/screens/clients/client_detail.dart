import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// ===============================
/// DAFTAR STATUS BOOKING (TIMELINE)
/// ===============================
const List<String> bookingSteps = [
  'Booked',
  'DP Masuk',
  'Pemotretan',
  'Editing',
  'Lunas',
  'Foto Terkirim',
];

class ClientDetailPage extends StatefulWidget {
  final Map<String, dynamic> client;

  const ClientDetailPage({
    super.key,
    required this.client,
  });

  @override
  State<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends State<ClientDetailPage> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? booking;
  Map<String, dynamic>? finance;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  /// ===============================
  /// LOAD BOOKING + FINANCE
  /// ===============================
  Future<void> _loadAllData() async {
    try {
      // BOOKING
      final bookingRes = await supabase
          .from('bookings')
          .select('*')
          .eq('client_id', widget.client['id'])
          .maybeSingle();

      if (bookingRes != null) {
        booking = bookingRes;

        // FINANCE
        final financeRes = await supabase
            .from('keuangan')
            .select('*')
            .eq('booking_id', booking!['id'])
            .maybeSingle();

        finance = financeRes;
      }
    } catch (e) {
      debugPrint('ERROR LOAD CLIENT DETAIL: $e');
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.client;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Klien')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                /// ===============================
                /// DATA CLIENT
                /// ===============================
                _sectionTitle('Data Klien'),
                _infoCard('Nama', c['nama']),
                _infoCard('No HP', c['no_hp']),
                _infoCard(
                  'Tanggal Acara',
                  c['tanggal_acara']?.toString().substring(0, 10) ?? '-',
                ),
                _infoCard('Alamat', c['alamat']),
                _infoCard('Paket Foto', c['paket_foto']),
                _infoCard('Vendor MUA', c['vendor_makeup'] ?? '-'),
                _infoCard('Vendor Dekor', c['vendor_dekorasi'] ?? '-'),

                const SizedBox(height: 20),

                /// ===============================
                /// STATUS BOOKING + TIMELINE
                /// ===============================
                _sectionTitle('Status Booking'),
                if (booking == null)
                  const Text('Belum ada booking')
                else ...[
                  _infoCard('Status', booking!['status']),
                  _infoCard('Lokasi', booking!['lokasi'] ?? '-'),
                  const SizedBox(height: 12),
                  _bookingTimeline(booking!['status']),
                ],

                const SizedBox(height: 20),

                /// ===============================
                /// KEUANGAN
                /// ===============================
                _sectionTitle('Keuangan'),
                if (finance == null)
                  const Text('Belum ada data keuangan')
                else ...[
                  _infoCard('Harga', 'Rp ${finance!['harga']}'),
                  _infoCard('DP', 'Rp ${finance!['dp']}'),
                  _infoCard('Sisa', 'Rp ${finance!['sisa']}'),
                ],

                const SizedBox(height: 20),

                /// ===============================
                /// FOTO LINK
                /// ===============================
                _sectionTitle('Hasil Foto'),
                if (booking != null &&
                    booking!['foto_link'] != null &&
                    booking!['foto_link'].toString().isNotEmpty)
                  ListTile(
                    title: const Text('Buka Link Google Drive'),
                    subtitle: Text(
                      booking!['foto_link'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () async {
                      final uri = Uri.parse(booking!['foto_link']);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  )
                else
                  const Text('Foto belum dikirim'),
              ],
            ),
    );
  }

  /// ===============================
  /// TIMELINE PROGRES BOOKING
  /// ===============================
  Widget _bookingTimeline(String? currentStatus) {
    final currentIndex =
        bookingSteps.indexOf(currentStatus ?? 'Booked');

    return Stepper(
      physics: const NeverScrollableScrollPhysics(),
      currentStep: currentIndex < 0 ? 0 : currentIndex,
      controlsBuilder: (_, __) => const SizedBox.shrink(),
      steps: bookingSteps.map((status) {
        final index = bookingSteps.indexOf(status);
        final isCompleted = index < currentIndex;
        final isActive = index == currentIndex;

        return Step(
          title: Text(status),
          content: const SizedBox.shrink(),
          isActive: isActive,
          state: isCompleted
              ? StepState.complete
              : isActive
                  ? StepState.editing
                  : StepState.indexed,
        );
      }).toList(),
    );
  }

  /// ===============================
  /// UI COMPONENTS
  /// ===============================
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoCard(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
