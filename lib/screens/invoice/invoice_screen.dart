import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? selected;

  Future<List<Map<String, dynamic>>> _loadInvoiceData() async {
    final userId = supabase.auth.currentUser!.id;

    final res = await supabase
        .from('keuangan')
        .select('''
          id,
          harga,
          dp,
          sisa,
          bookings (
            tanggal,
            clients ( nama, no_hp )
          )
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _loadInvoiceData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final list = snapshot.data ?? [];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // =============================
                // DROPDOWN INVOICE
                // =============================
                DropdownButtonFormField<Map<String, dynamic>>(
                  decoration: const InputDecoration(
                    labelText: 'Pilih Invoice',
                    border: OutlineInputBorder(),
                  ),
                  items: list.map((item) {
                    final booking = item['bookings'];
                    final client = booking['clients'];

                    return DropdownMenuItem(
                      value: item,
                      child: Text(
                        '${client['nama']} - ${booking['tanggal']}',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selected = value;
                    });
                  },
                ),

                const SizedBox(height: 24),

                // =============================
                // INFO INVOICE
                // =============================
                if (selected != null) _InvoiceCard(selected!),

                const Spacer(),

                // =============================
                // BUTTON
                // =============================
                ElevatedButton.icon(
                  onPressed: selected == null
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Invoice siap digenerate (PDF/WA tahap berikutnya)',
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Generate Invoice'),
                ),

                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Text(
                      'Belum ada data invoice.\nSilakan input keuangan terlebih dahulu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// =============================
// CARD DETAIL INVOICE
// =============================
class _InvoiceCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _InvoiceCard(this.data);

  @override
  Widget build(BuildContext context) {
    final booking = data['bookings'];
    final client = booking['clients'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              client['nama'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Tanggal : ${booking['tanggal']}'),
            Text('Harga   : Rp ${data['harga']}'),
            Text('DP      : Rp ${data['dp']}'),
            Text('Sisa    : Rp ${data['sisa']}'),
          ],
        ),
      ),
    );
  }
}
