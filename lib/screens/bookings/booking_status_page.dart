import 'package:flutter/material.dart';
import '../../services/booking_service.dart';

class BookingStatusPage extends StatefulWidget {
  final String bookingId;
  final String currentStatus;

  const BookingStatusPage({
    super.key,
    required this.bookingId,
    required this.currentStatus,
  });

  @override
  State<BookingStatusPage> createState() => _BookingStatusPageState();
}

class _BookingStatusPageState extends State<BookingStatusPage> {
  final service = BookingService();

  late String selectedStatus;

  final List<String> statuses = [
    'Booked',
    'DP Masuk',
    'Pemotretan',
    'Editing',
    'Selesai',
    'Foto Terkirim',
  ];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ...statuses.map(
              (status) => RadioListTile<String>(
                title: Text(status),
                value: status,
                groupValue: selectedStatus,
                onChanged: (v) {
                  if (v != null) {
                    setState(() => selectedStatus = v);
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Simpan Status'),
                onPressed: () async {
                  await service.updateStatus(
                    bookingId: widget.bookingId,
                    status: selectedStatus,
                  );

                  if (!mounted) return;
                  Navigator.pop(context, true);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
