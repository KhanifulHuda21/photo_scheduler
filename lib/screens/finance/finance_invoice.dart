import 'package:flutter/material.dart';
import '../../services/finance_service.dart';

class FinanceInvoicePage extends StatefulWidget {
  final Map<String, dynamic> finance;

  const FinanceInvoicePage({
    super.key,
    required this.finance,
  });

  @override
  State<FinanceInvoicePage> createState() => _FinanceInvoicePageState();
}

class _FinanceInvoicePageState extends State<FinanceInvoicePage> {
  final FinanceService service = FinanceService();
  final bayarCtrl = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.finance;
    final booking = f['bookings'];
    final client = booking['clients'];

    return Scaffold(
      appBar: AppBar(title: const Text('Pelunasan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama   : ${client['nama']}'),
            Text('Paket  : ${client['paket_foto']}'),
            const SizedBox(height: 8),
            Text('Harga  : Rp ${f['harga']}'),
            Text('DP     : Rp ${f['dp']}'),
            Text('Sisa   : Rp ${f['sisa']}'),

            const SizedBox(height: 20),

            TextField(
              controller: bayarCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Bayar Lagi',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : () async {
                  final bayar = int.tryParse(bayarCtrl.text) ?? 0;

                  if (bayar <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Jumlah bayar tidak valid'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  setState(() => loading = true);

                  await service.addPayment(
                    financeId: f['id'],
                    bookingId: booking['id'],
                    harga: f['harga'],
                    dpLama: f['dp'],
                    bayar: bayar,
                  );

                  if (!mounted) return;
                  Navigator.pop(context, true);
                },
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Pelunasan'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
