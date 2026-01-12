import 'package:supabase_flutter/supabase_flutter.dart';

class ClientService {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getClients() async {
    final userId = supabase.auth.currentUser!.id;
    final res = await supabase
        .from('clients')
        .select()
        .eq('user_id', userId)
        .order('tanggal_acara');
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> addClient(Map<String, dynamic> data) async {
    final userId = supabase.auth.currentUser!.id;

    await supabase.from('clients').insert({
      ...data,
      'user_id': userId, // 🔴 INI WAJIB
    });
  }

  Future<void> updateClient(String id, Map<String, dynamic> data) async {
    await supabase.from('clients').update(data).eq('id', id);
  }

  Future<void> deleteClient(String id) async {
    await supabase.from('clients').delete().eq('id', id);
  }
}
