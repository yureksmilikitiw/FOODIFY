import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

const String alamatApi = kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

void main() {
  runApp(const FoodifyApp());
}

class FoodifyApp extends StatelessWidget {
  const FoodifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FOODIFY',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF7043)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F3),
      ),
      home: const HalamanMasuk(),
    );
  }
}

class LayananApi {
  static String? token;

  static Map<String, String> get kepala {
    final hasil = {'Content-Type': 'application/json'};
    if (token != null) hasil['Authorization'] = 'Bearer $token';
    return hasil;
  }

  static Future<Map<String, dynamic>> kirim(String jalur, Map<String, dynamic> data) async {
    final jawaban = await http.post(
      Uri.parse('$alamatApi$jalur'),
      headers: kepala,
      body: jsonEncode(data),
    );
    return jsonDecode(jawaban.body);
  }

  static Future<List<dynamic>> ambilProduk() async {
    final jawaban = await http.get(Uri.parse('$alamatApi/api/produk'));
    final hasil = jsonDecode(jawaban.body);
    if (jawaban.statusCode != 200) throw Exception(hasil['pesan']);
    return hasil['data'];
  }

  static Future<Map<String, dynamic>> simpanProduk({int? id, required Map<String, String> data, XFile? gambar}) async {
    final uri = Uri.parse(id == null ? '$alamatApi/api/produk' : '$alamatApi/api/produk/$id');
    final request = http.MultipartRequest(id == null ? 'POST' : 'PUT', uri);
    request.headers.addAll(LayananApi.token == null ? {} : {'Authorization': 'Bearer ${LayananApi.token}'});
    request.fields.addAll(data);
    if (gambar != null) request.files.add(await http.MultipartFile.fromPath('gambar', gambar.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final hasil = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(hasil['pesan'] ?? 'Gagal menyimpan produk');
    return hasil;
  }

  static Future<void> hapusProduk(int id) async {
    final response = await http.delete(Uri.parse('$alamatApi/api/produk/$id'), headers: kepala);
    final hasil = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(hasil['pesan'] ?? 'Gagal menghapus produk');
  }

  static String alamatGambar(String? gambar) {
    if (gambar == null || gambar.isEmpty) return '';
    if (gambar.startsWith('http')) return gambar;
    return '$alamatApi$gambar';
  }
}

class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key});

  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  final email = TextEditingController();
  final kataSandi = TextEditingController();
  bool memuat = false;

  Future<void> masuk() async {
    if (email.text.trim().isEmpty || kataSandi.text.isEmpty) {
      pesan(context, 'Email dan kata sandi wajib diisi');
      return;
    }
    setState(() => memuat = true);
    try {
      final hasil = await LayananApi.kirim('/api/auth/masuk', {
        'email': email.text.trim(),
        'kata_sandi': kataSandi.text
      });
      if (hasil['berhasil'] == true) {
        LayananApi.token = hasil['token'];
        final simpan = await SharedPreferences.getInstance();
        await simpan.setString('token', hasil['token']);
        await simpan.setString('nama', hasil['pengguna']['nama']);
        await simpan.setString('peran', hasil['pengguna']['peran']);
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HalamanUtama()));
      } else {
        pesan(context, hasil['pesan'] ?? 'Login gagal');
      }
    } catch (e) {
      pesan(context, 'Tidak dapat terhubung ke server');
    } finally {
      if (mounted) setState(() => memuat = false);
    }
  }

  void bukaDaftar() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const HalamanDaftar()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(Icons.restaurant_menu, size: 85, color: Color(0xFFFF7043)),
              const SizedBox(height: 8),
              const Text('FOODIFY', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFE64A19))),
              const Text('Pesan makanan dan minuman favoritmu'),
              const SizedBox(height: 35),
              TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder())),
              const SizedBox(height: 15),
              TextField(controller: kataSandi, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder())),
              const SizedBox(height: 22),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: memuat ? null : masuk, child: Text(memuat ? 'Memproses...' : 'Masuk'))),
              TextButton(onPressed: bukaDaftar, child: const Text('Belum punya akun? Daftar')),
            ],
          ),
        ),
      ),
    );
  }
}

class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  final nama = TextEditingController();
  final email = TextEditingController();
  final sandi = TextEditingController();
  bool memuat = false;

  Future<void> daftar() async {
    if (nama.text.trim().isEmpty || email.text.trim().isEmpty || sandi.text.length < 6) {
      pesan(context, 'Lengkapi data. Kata sandi minimal 6 karakter.');
      return;
    }
    setState(() => memuat = true);
    try {
      final hasil = await LayananApi.kirim('/api/auth/daftar', {
        'nama': nama.text.trim(),
        'email': email.text.trim(),
        'kata_sandi': sandi.text
      });
      if (!mounted) return;
      pesan(context, hasil['pesan'] ?? 'Pendaftaran selesai');
      if (hasil['berhasil'] == true) Navigator.pop(context);
    } catch (e) {
      pesan(context, 'Tidak dapat terhubung ke server');
    } finally {
      if (mounted) setState(() => memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          TextField(controller: nama, decoration: const InputDecoration(labelText: 'Nama lengkap', border: OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: sandi, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi', border: OutlineInputBorder())),
          const SizedBox(height: 20),
          FilledButton(onPressed: memuat ? null : daftar, child: Text(memuat ? 'Memproses...' : 'Daftar')),
        ],
      ),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  late Future<List<dynamic>> produk;
  String nama = '';
  String peran = 'pelanggan';
  int halaman = 0;

  @override
  void initState() {
    super.initState();
    produk = LayananApi.ambilProduk();
    muatPengguna();
  }

  Future<void> muatPengguna() async {
    final simpan = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      nama = simpan.getString('nama') ?? 'Pengguna';
      peran = simpan.getString('peran') ?? 'pelanggan';
    });
  }

  Future<void> segarkan() async {
    setState(() => produk = LayananApi.ambilProduk());
  }

  Future<void> keluar() async {
    final simpan = await SharedPreferences.getInstance();
    await simpan.clear();
    LayananApi.token = null;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HalamanMasuk()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isi = halaman == 0
        ? halamanProduk()
        : halaman == 1
            ? const HalamanRiwayat()
            : halamanProfil();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FOODIFY', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE64A19))),
        actions: [
          if (peran == 'admin') IconButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const HalamanKelolaProduk())); segarkan(); }, icon: const Icon(Icons.inventory_2), tooltip: 'Kelola Produk'),
          IconButton(onPressed: keluar, icon: const Icon(Icons.logout), tooltip: 'Keluar')
        ],
      ),
      body: isi,
      bottomNavigationBar: NavigationBar(
        selectedIndex: halaman,
        onDestinationSelected: (nilai) => setState(() => halaman = nilai),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil')
        ],
      ),
    );
  }

  Widget halamanProduk() {
    return RefreshIndicator(
      onRefresh: segarkan,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFFFFE0B2), borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halo, $nama!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text('Mau makan atau minum apa hari ini?'),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Menu Makanan dan Minuman', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          FutureBuilder<List<dynamic>>(
            future: produk,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()));
              if (snapshot.hasError) return Center(child: Column(children: [const Text('Gagal memuat produk'), TextButton(onPressed: segarkan, child: const Text('Coba lagi'))]));
              final data = snapshot.data ?? [];
              if (data.isEmpty) return const Center(child: Text('Belum ada produk'));
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.83, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemBuilder: (context, index) {
                  final item = data[index];
                  return KartuProduk(item: item, peran: peran, setelahPesan: segarkan);
                },
              );
            },
          )
        ],
      ),
    );
  }

  Widget halamanProfil() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 45)),
        const SizedBox(height: 12),
        Text(nama, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        Text('Peran: $peran'),
        const SizedBox(height: 15),
        OutlinedButton.icon(onPressed: keluar, icon: const Icon(Icons.logout), label: const Text('Keluar'))
      ]),
    );
  }
}

class KartuProduk extends StatelessWidget {
  final dynamic item;
  final String peran;
  final VoidCallback setelahPesan;

  const KartuProduk({super.key, required this.item, required this.peran, required this.setelahPesan});

  Future<void> pesanProduk(BuildContext context) async {
    final jumlah = TextEditingController(text: '1');
    final alamat = TextEditingController();
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Pesan ${item['nama']}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: jumlah, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah')),
          TextField(controller: alamat, decoration: const InputDecoration(labelText: 'Alamat pengantaran'))
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Buat Pesanan'))
        ],
      ),
    );

    if (setuju != true) return;
    try {
      final hasil = await LayananApi.kirim('/api/pesanan', {
        'produk_id': item['id'],
        'jumlah': int.tryParse(jumlah.text) ?? 0,
        'alamat': alamat.text.trim()
      });
      if (!context.mounted) return;
      pesan(context, hasil['pesan'] ?? 'Pesanan diproses');
      if (hasil['berhasil'] == true) setelahPesan();
    } catch (e) {
      if (context.mounted) pesan(context, 'Gagal mengirim pesanan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final harga = item['harga'];
    final kategori = item['nama_kategori'] ?? 'Produk';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item['gambar'] != null && item['gambar'].toString().isNotEmpty
                  ? Image.network(LayananApi.alamatGambar(item['gambar']), width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: const Color(0xFFFFE0B2), child: Icon(kategori == 'Minuman' ? Icons.local_drink : Icons.fastfood, size: 58, color: const Color(0xFFE64A19))))
                  : Container(width: double.infinity, color: const Color(0xFFFFE0B2), child: Icon(kategori == 'Minuman' ? Icons.local_drink : Icons.fastfood, size: 58, color: const Color(0xFFE64A19))),
            ),
          ),
          const SizedBox(height: 8),
          Text(item['nama'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(kategori, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text('Rp ${harga.toString()}', style: const TextStyle(color: Color(0xFFE64A19), fontWeight: FontWeight.bold)),
          if (peran == 'pelanggan')
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: () => pesanProduk(context),
              child: const Text('Pesan'),
            ))
        ]),
      ),
    );
  }
}

class HalamanKelolaProduk extends StatefulWidget {
  const HalamanKelolaProduk({super.key});

  @override
  State<HalamanKelolaProduk> createState() => _HalamanKelolaProdukState();
}

class _HalamanKelolaProdukState extends State<HalamanKelolaProduk> {
  late Future<List<dynamic>> produk;

  @override
  void initState() {
    super.initState();
    produk = LayananApi.ambilProduk();
  }

  void segarkan() => setState(() => produk = LayananApi.ambilProduk());

  Future<void> formProduk({Map<String, dynamic>? item}) async {
    final nama = TextEditingController(text: item?['nama'] ?? '');
    final deskripsi = TextEditingController(text: item?['deskripsi'] ?? '');
    final harga = TextEditingController(text: item?['harga']?.toString() ?? '');
    final stok = TextEditingController(text: item?['stok']?.toString() ?? '');
    final kategori = TextEditingController(text: item?['kategori_id']?.toString() ?? '1');
    XFile? gambar;
    final formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, ubahDialog) => AlertDialog(
        title: Text(item == null ? 'Tambah Produk' : 'Edit Produk'),
        content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: nama, decoration: const InputDecoration(labelText: 'Nama produk'), validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null),
          TextFormField(controller: deskripsi, decoration: const InputDecoration(labelText: 'Deskripsi')),
          TextFormField(controller: harga, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga'), validator: (v) => double.tryParse(v ?? '') == null ? 'Harga tidak valid' : null),
          TextFormField(controller: stok, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok'), validator: (v) => int.tryParse(v ?? '') == null ? 'Stok tidak valid' : null),
          TextFormField(controller: kategori, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ID kategori (1=Makanan, 2=Minuman)'), validator: (v) => int.tryParse(v ?? '') == null ? 'Kategori tidak valid' : null),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: () async { final pilih = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80); if (pilih != null) ubahDialog(() => gambar = pilih); }, icon: const Icon(Icons.image), label: Text(gambar == null ? 'Pilih gambar dari galeri' : 'Gambar dipilih: ${gambar!.name}')),
        ]))),),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            try {
              await LayananApi.simpanProduk(id: item == null ? null : item['id'], gambar: gambar, data: {
                'nama': nama.text.trim(), 'deskripsi': deskripsi.text.trim(), 'harga': harga.text.trim(),
                'stok': stok.text.trim(), 'kategori_id': kategori.text.trim()
              });
              if (!mounted) return;
              Navigator.pop(dialogContext);
              pesan(this.context, 'Produk berhasil disimpan');
              segarkan();
            } catch (e) { pesan(this.context, e.toString().replaceFirst('Exception: ', '')); }
          }, child: const Text('Simpan'))
        ],
      )),
    );
  }

  Future<void> hapus(Map<String, dynamic> item) async {
    final yakin = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus Produk'), content: Text('Yakin ingin menghapus ${item['nama']}?'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))],
    ));
    if (yakin != true) return;
    try { await LayananApi.hapusProduk(item['id']); pesan(context, 'Produk berhasil dihapus'); segarkan(); }
    catch (e) { pesan(context, e.toString().replaceFirst('Exception: ', '')); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kelola Produk')),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => formProduk(), icon: const Icon(Icons.add), label: const Text('Tambah Produk')),
    body: FutureBuilder<List<dynamic>>(future: produk, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError) return Center(child: Text('Gagal memuat produk: ${snapshot.error}'));
      final data = snapshot.data ?? [];
      if (data.isEmpty) return const Center(child: Text('Belum ada produk'));
      return ListView.builder(padding: const EdgeInsets.only(bottom: 90), itemCount: data.length, itemBuilder: (context, index) {
        final item = Map<String, dynamic>.from(data[index]);
        final gambar = LayananApi.alamatGambar(item['gambar']);
        return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: ListTile(
          leading: SizedBox(width: 58, height: 58, child: gambar.isEmpty ? const Icon(Icons.fastfood, size: 35) : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(gambar, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fastfood)))),
          title: Text(item['nama'] ?? ''), subtitle: Text('Rp ${item['harga']} • Stok ${item['stok']} • ${item['nama_kategori'] ?? ''}'),
          trailing: Wrap(children: [IconButton(onPressed: () => formProduk(item: item), icon: const Icon(Icons.edit, color: Colors.blue)), IconButton(onPressed: () => hapus(item), icon: const Icon(Icons.delete, color: Colors.red))]),
        ));
      });
    }),
  );
}

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  late Future<List<dynamic>> pesanan;

  @override
  void initState() {
    super.initState();
    pesanan = ambil();
  }

  Future<List<dynamic>> ambil() async {
    final jawaban = await http.get(Uri.parse('$alamatApi/api/pesanan'), headers: LayananApi.kepala);
    final hasil = jsonDecode(jawaban.body);
    if (jawaban.statusCode != 200) throw Exception(hasil['pesan']);
    return hasil['data'];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: pesanan,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Gagal memuat pesanan: ${snapshot.error}'));
        final data = snapshot.data ?? [];
        if (data.isEmpty) return const Center(child: Text('Belum ada pesanan'));
        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.receipt)),
                title: Text('Pesanan #${item['id']}'),
                subtitle: Text('${item['daftar_produk'] ?? ''}\nStatus: ${item['status']}'),
                isThreeLine: true,
                trailing: Text('Rp ${item['total_harga']}'),
              ),
            );
          },
        );
      },
    );
  }
}

void pesan(BuildContext context, String isi) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isi)));
}
