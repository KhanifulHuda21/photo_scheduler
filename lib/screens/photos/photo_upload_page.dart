import 'package:flutter/material.dart';
import '../../services/booking_service.dart';

class PhotoUploadPage extends StatefulWidget {
  final String bookingId;
  final String clientName;

  const PhotoUploadPage({
    super.key,
    required this.bookingId,
    required this.clientName,
  });

  @override
  State<PhotoUploadPage> createState() => _PhotoUploadPageState();
}

class _PhotoUploadPageState extends State<PhotoUploadPage> {
  final service = BookingService();
  final linkCtrl = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirim Hasil Foto')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Client: ${widget.clientName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: linkCtrl,
              decoration: const InputDecoration(
                labelText: 'Link Google Drive',
                hintText: 'https://drive.google.com/...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text('Simpan & Tandai Terkirim'),
                    onPressed: () async {
                      if (linkCtrl.text.isEmpty) return;

                      setState(() => loading = true);

                      await service.updateFotoLink(
                        bookingId: widget.bookingId,
                        fotoLink: linkCtrl.text,
                      );

                      if (!mounted) return;
                      Navigator.pop(context);
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
