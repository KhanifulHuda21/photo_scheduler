import 'package:flutter/material.dart';
import '../../services/booking_service.dart';
import 'booking_form.dart';
import 'booking_status_page.dart';
import '../photos/photo_upload_page.dart';

class BookingListPage extends StatefulWidget {
  const BookingListPage({super.key});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  final BookingService service = BookingService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking & Jadwal')),

      /// =====================
      /// TAMBAH BOOKING
      /// =====================
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookingFormPage()),
          );
          setState(() {}); // refresh list
        },
      ),

      /// =====================
      /// LIST BOOKING
      /// =====================
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: service.getBookings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada booking'));
          }

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final b = list[i];
              final client = b['clients'] as Map<String, dynamic>?;

              final namaClient = client?['nama'] ?? '-';
              final tanggal = b['tanggal'] != null
                  ? b['tanggal'].toString().substring(0, 10)
                  : '-';
              final lokasi = b['lokasi'] ?? '-';
              final status = b['status'] ?? '-';
              final fotoLink = b['foto_link'];

              final bool fotoTerkirim =
                  status == 'Foto Terkirim' ||
                  (fotoLink != null && fotoLink.toString().isNotEmpty);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  /// =====================
                  /// TITLE + BADGE
                  /// =====================
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          namaClient,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (fotoTerkirim)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Foto Terkirim',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),

                  /// =====================
                  /// SUBTITLE
                  /// =====================
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Tanggal : $tanggal\n'
                      'Lokasi  : $lokasi\n'
                      'Status  : $status',
                    ),
                  ),

                  /// =====================
                  /// STATUS PAGE
                  /// =====================
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingStatusPage(
                          bookingId: b['id'],
                          currentStatus: status,
                        ),
                      ),
                    );
                    setState(() {}); // refresh setelah update status
                  },

                  /// =====================
                  /// ACTION BUTTONS
                  /// =====================
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// UPLOAD FOTO (AUTO REFRESH)
                      IconButton(
                        icon: Icon(
                          Icons.image,
                          color:
                              fotoTerkirim ? Colors.grey : Colors.green,
                        ),
                        tooltip: 'Kirim Foto',
                        onPressed: fotoTerkirim
                            ? null
                            : () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PhotoUploadPage(
                                      bookingId: b['id'],
                                      clientName: namaClient,
                                    ),
                                  ),
                                );

                                // 🔥 INI KUNCI UTAMA
                                setState(() {});
                              },
                      ),

                      /// DELETE
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Konfirmasi'),
                              content: const Text(
                                  'Yakin ingin menghapus booking ini?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Batal'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Hapus'),
                                ),
                              ],
                            ),
                          );

                          if (ok == true) {
                            await service.deleteBooking(b['id']);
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
