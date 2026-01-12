import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/finance_service.dart';

class FinanceFormPage extends StatefulWidget {
  const FinanceFormPage({super.key});

  @override
  State<FinanceFormPage> createState() => _FinanceFormPageState();
}

class _FinanceFormPageState extends State<FinanceFormPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final FinanceService service = FinanceService();

  /// DATA
  List<Map<String, dynamic>> bookings = [];
  String? bookingId;

  /// CONTROLLER
  final hargaCtrl = TextEditingController();
  final dpCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  /// ===============================
  /// LOAD BOOKING + CLIENT
  /// ===============================
  Future<void> _loadBookings() async {
    final res = await supabase.from('bookings').select('''
      id,
      clients (
        nama,
        paket_foto
      )
    ''');

    setState(() {
      bookings = List<Map<String, dynamic>>.from(res);
    });
  }

  /// ===============================
  /// SIMPAN KEUANGAN (FINAL)
  /// ===============================
  Future<void> _simpan() async {
    if (bookingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih booking terlebih dahulu')),
      );
      return;
    }

    final harga = int.tryParse(hargaCtrl.text) ?? 0;
    final dp = int.tryParse(dpCtrl.text) ?? 0;

    if (harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga tidak valid')),
      );
      return;
    }

    if (dp > harga) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('DP tidak boleh lebih dari harga')),
      );
      return;
    }

    await service.addFinance(
      bookingId: bookingId!,
      harga: harga,
      dp: dp,
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Keuangan')),
      body: bookings.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  /// ===============================
                  /// PILIH BOOKING
                  /// ===============================
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Pilih Booking',
                      border: OutlineInputBorder(),
                    ),
                    value: bookingId,
                    items: bookings.map((b) {
                      return DropdownMenuItem<String>(
                        value: b['id'].toString(),
                        child: Text(
                          '${b['clients']['nama']} - ${b['clients']['paket_foto']}',
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => bookingId = v),
                  ),

                  const SizedBox(height: 16),

                  /// ===============================
                  /// HARGA
                  /// ===============================
                  TextField(
                    controller: hargaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Paket',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// ===============================
                  /// DP
                  /// ===============================
                  TextField(
                    controller: dpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'DP / Pembayaran',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// ===============================
                  /// SIMPAN
                  /// ===============================
                  ElevatedButton(
                    onPressed: _simpan,
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ),
    );
  }
}
