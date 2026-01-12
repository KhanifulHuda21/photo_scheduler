import 'package:flutter/material.dart';
import '../../services/booking_service.dart';

class PhotoLinkPage extends StatefulWidget {
  final String bookingId;
  const PhotoLinkPage({super.key, required this.bookingId});

  @override
  State<PhotoLinkPage> createState() => _PhotoLinkPageState();
}

class _PhotoLinkPageState extends State<PhotoLinkPage> {
  final BookingService service = BookingService();
  final TextEditingController linkCtrl = TextEditingController();
  bool loading = false;

  Future<void> simpan() async {
    if (linkCtrl.text.isEmpty) return;

    setState(() => loading = true);
    try {
      await service.updateFotoLink(
        bookingId: widget.bookingId,
        fotoLink: linkCtrl.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link foto berhasil dikirim')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirim Link Foto')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: linkCtrl,
              decoration: const InputDecoration(
                labelText: 'Link Google Drive',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : simpan,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }
}
