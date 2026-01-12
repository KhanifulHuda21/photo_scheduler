import 'package:flutter/material.dart';
import '../../services/finance_service.dart';
import '../../services/whatsapp_service.dart';

class FinanceListPage extends StatefulWidget {
  const FinanceListPage({super.key});

  @override
  State<FinanceListPage> createState() => _FinanceListPageState();
}

class _FinanceListPageState extends State<FinanceListPage> {
  final FinanceService service = FinanceService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keuangan')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: service.getFinances(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada data keuangan'));
          }

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final f = list[i];
              final booking = f['bookings'];
              final client = booking['clients'];

              final sisa = f['harga'] - f['dp'];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(client['nama']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Paket: ${client['paket_foto']}'),
                      Text('Harga: Rp ${f['harga']}'),
                      Text('DP: Rp ${f['dp']}'),
                      Text(
                        'Sisa: Rp $sisa',
                        style: TextStyle(
                          color: sisa <= 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Status: ${booking['status']}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// 📤 INVOICE WA
                      IconButton(
                        icon: const Icon(Icons.receipt_long),
                        onPressed: () {
                          WhatsAppService.sendInvoice(
                            phone: client['no_hp'],
                            nama: client['nama'],
                            paket: client['paket_foto'],
                            tanggal: booking['tanggal'],
                            harga: f['harga'],
                            dp: f['dp'],
                            sisa: sisa,
                          );
                        },
                      ),

                      /// 💰 PELUNASAN
                      IconButton(
                        icon: const Icon(Icons.attach_money),
                        onPressed: sisa <= 0
                            ? null
                            : () async {
                                final bayarCtrl =
                                    TextEditingController();

                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title:
                                        const Text('Pelunasan'),
                                    content: TextField(
                                      controller: bayarCtrl,
                                      keyboardType:
                                          TextInputType.number,
                                      decoration:
                                          const InputDecoration(
                                        labelText:
                                            'Jumlah Bayar',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(
                                                context, false),
                                        child:
                                            const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(
                                                context, true),
                                        child:
                                            const Text('Simpan'),
                                      ),
                                    ],
                                  ),
                                );

                                if (ok == true) {
                                  final bayar =
                                      int.parse(bayarCtrl.text);

                                  await service.addPayment(
                                    financeId: f['id'],
                                    bookingId: booking['id'],
                                    harga: f['harga'],
                                    dpLama: f['dp'],
                                    bayar: bayar,
                                  );

                                  setState(() {});
                                }
                              },
                      ),

                      /// 🗑 DELETE
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.red),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title:
                                  const Text('Hapus Data'),
                              content: const Text(
                                  'Yakin ingin menghapus data keuangan ini?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(
                                          context, false),
                                  child:
                                      const Text('Batal'),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(
                                          context, true),
                                  child:
                                      const Text('Hapus'),
                                ),
                              ],
                            ),
                          );

                          if (ok == true) {
                            await service
                                .deleteFinance(f['id']);
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
