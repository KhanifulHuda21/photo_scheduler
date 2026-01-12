import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// AUTH
import '../auth/login.dart';

// FEATURES
import '../clients/client_list.dart';
import '../bookings/booking_list.dart';
import '../finance/finance_list.dart';

// SERVICES
import '../../services/notification_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool notifEnabled = true;
  bool loadingNotif = true;

  @override
  void initState() {
    super.initState();
    _loadNotifSetting();
  }

  Future<void> _loadNotifSetting() async {
    final enabled = await NotificationService.isEnabled();
    setState(() {
      notifEnabled = enabled;
      loadingNotif = false;
    });
  }

  /// ===============================
  /// LOAD SUMMARY (LOGIKA TETAP)
  /// ===============================
  Future<Map<String, dynamic>> loadSummary() async {
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser!.id;

    final bookings = await supabase
        .from('bookings')
        .select('id')
        .eq('user_id', userId);

    final lunas = await supabase
        .from('bookings')
        .select('id')
        .eq('user_id', userId)
        .inFilter('status', ['Lunas', 'Foto Terkirim']);

    final keuangan = await supabase
        .from('keuangan')
        .select('harga, sisa')
        .eq('user_id', userId);

    int totalIncome = 0;
    for (final k in keuangan) {
      if (k['sisa'] == 0) {
        totalIncome += (k['harga'] as int);
      }
    }

    return {
      'totalBooking': bookings.length,
      'totalLunas': lunas.length,
      'totalIncome': totalIncome,
    };
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),

      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          /// ===============================
          /// HEADER USER
          /// ===============================
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFEAF7F7),
                  child: Icon(Icons.camera_alt, color: Color(0xFF2FA4A9)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat Datang',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        user?.email ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          /// ===============================
          /// KOTAK NOTIFIKASI
          /// ===============================
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: loadingNotif
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : SwitchListTile(
                    title: const Text('Notifikasi'),
                    subtitle: Text(
                      notifEnabled ? 'Aktif' : 'Nonaktif',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    value: notifEnabled,
                    activeColor: const Color(0xFF2FA4A9),
                    onChanged: (value) async {
                      await NotificationService.setEnabled(value);
                      setState(() => notifEnabled = value);
                    },
                  ),
          ),

          const SizedBox(height: 24),

          /// ===============================
          /// RINGKASAN (KOTAK)
          /// ===============================
          const Text(
            'Ringkasan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          FutureBuilder<Map<String, dynamic>>(
            future: loadSummary(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final data = snapshot.data!;
              return Row(
                children: [
                  _InfoBox(
                    title: 'Booking',
                    value: data['totalBooking'].toString(),
                    icon: Icons.event,
                  ),
                  _InfoBox(
                    title: 'Lunas',
                    value: data['totalLunas'].toString(),
                    icon: Icons.check_circle,
                  ),
                  _InfoBox(
                    title: 'Income',
                    value: 'Rp ${data['totalIncome']}',
                    icon: Icons.payments,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 32),

          /// ===============================
          /// MENU UTAMA
          /// ===============================
          const Text(
            'Menu Utama',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _MenuBox(
                icon: Icons.people,
                label: 'Klien',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ClientListPage()),
                ),
              ),
              _MenuBox(
                icon: Icons.calendar_month,
                label: 'Booking',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BookingListPage()),
                ),
              ),
              _MenuBox(
                icon: Icons.payments,
                label: 'Keuangan',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FinanceListPage()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ===============================
/// INFO BOX
/// ===============================
class _InfoBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoBox({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2FA4A9)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===============================
/// MENU BOX
/// ===============================
class _MenuBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuBox({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: const Color(0xFF2FA4A9)),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
