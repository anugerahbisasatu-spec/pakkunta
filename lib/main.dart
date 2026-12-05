import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// ====== PENGATURAN (ganti di sini) ======
const kNomorAdmin = '6287742375633'; // format 62, tanpa +
const kHijau = Color(0xFF16834A);
const kBiru = Color(0xFF1976D2);
const kHijauMuda = Color(0xFFE8F5EC);
// =========================================

const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const hariPanjang = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Ahad'];

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class Kegiatan {
  final String id, nama, mulai, selesai, lokasi, jenis, deskripsi;
  final int kuota;
  final DateTime tanggal;
  Kegiatan.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        nama = j['nama'] as String,
        mulai = j['mulai'] as String,
        selesai = j['selesai'] as String,
        lokasi = j['lokasi'] as String,
        jenis = j['jenis'] as String,
        deskripsi = j['deskripsi'] as String,
        kuota = (j['kuota'] ?? 0) as int,
        tanggal = DateTime.parse(j['tanggal'] as String);
  String get tanggalPanjang => '${hariPanjang[tanggal.weekday - 1]}, ${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  String get tanggalPendek => '${tanggal.day} ${bulan[tanggal.month - 1].substring(0, 3)} ${tanggal.year}';
}

class Materi {
  final String kategori, judul, ringkas, isi, sumber, diperbarui;
  Materi.fromJson(Map<String, dynamic> j)
      : kategori = j['kategori'] as String,
        judul = j['judul'] as String,
        ringkas = j['ringkas'] as String,
        isi = j['isi'] as String,
        sumber = j['sumber'] as String,
        diperbarui = j['diperbarui'] as String;
}

class Data {
  final List<Kegiatan> kegiatan;
  final List<Materi> materi;
  Data(this.kegiatan, this.materi);
  List<Kegiatan> get mendatang {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final l = kegiatan.where((k) => !k.tanggal.isBefore(hariIni)).toList();
    l.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    return l;
  }
}

Future<void> bukaWhatsApp(BuildContext context, String pesan) async {
  final uri = Uri.parse('https://wa.me/$kNomorAdmin?text=${Uri.encodeComponent(pesan)}');
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('WhatsApp tidak bisa dibuka. Pastikan WhatsApp terpasang.')));
  }
}

Future<void> bukaUrl(BuildContext context, Uri uri) async {
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tautan tidak bisa dibuka di HP ini.')));
  }
}

class Riwayat {
  static const _kunci = 'riwayat';
  static Future<void> simpan(String nama, Kegiatan k) async {
    try {
      final p = await SharedPreferences.getInstance();
      final l = p.getStringList(_kunci) ?? <String>[];
      l.insert(0, jsonEncode({'nama': nama, 'kegiatan': k.nama, 'tanggal': k.tanggalPendek}));
      await p.setStringList(_kunci, l);
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> baca() async {
    try {
      final p = await SharedPreferences.getInstance();
      final l = p.getStringList(_kunci) ?? <String>[];
      return l.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    } catch (_) {
      return [];
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final k = jsonDecode(await rootBundle.loadString('assets/data/kegiatan.json')) as List;
  final m = jsonDecode(await rootBundle.loadString('assets/data/edukasi.json')) as List;
  runApp(App(Data(
    k.map((e) => Kegiatan.fromJson(e as Map<String, dynamic>)).toList(),
    m.map((e) => Materi.fromJson(e as Map<String, dynamic>)).toList(),
  )));
}

class App extends StatelessWidget {
  final Data data;
  const App(this.data, {super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Sedekah Sehat Indonesia Peduli',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kHijau, primary: kHijau, secondary: kBiru),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(backgroundColor: kHijau, foregroundColor: Colors.white),
        ),
        home: SplashPage(data),
      );
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 90});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [kHijau, kBiru], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Icon(Icons.volunteer_activism, color: Colors.white, size: size * 0.55),
      );
}

class SplashPage extends StatefulWidget {
  final Data data;
  const SplashPage(this.data, {super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomePage(widget.data)));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFEAF5FC), Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
          child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Logo(size: 110),
            SizedBox(height: 20),
            Text('Sedekah Sehat', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kHijau)),
            Text('Indonesia Peduli', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kBiru)),
            SizedBox(height: 10),
            Text('Peduli Sesama, Sehat Bersama', style: TextStyle(fontStyle: FontStyle.italic)),
            SizedBox(height: 30),
            SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: kHijau)),
          ]),
        ),
      );
}

class HomePage extends StatefulWidget {
  final Data data;
  const HomePage(this.data, {super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  static const judul = ['Beranda', 'Kalender', 'Edukasi', 'Profil'];
  @override
  Widget build(BuildContext context) {
    final pages = [
      BerandaTab(widget.data, pindah: (i) => setState(() => tab = i)),
      KalenderTab(widget.data),
      EdukasiTab(widget.data),
      const ProfilTab(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(judul[tab])),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Kalender'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Edukasi'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class KegiatanCard extends StatelessWidget {
  final Kegiatan k;
  final Data data;
  const KegiatanCard(this.k, this.data, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: kHijauMuda, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k.nama, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${k.tanggalPendek} • ${k.mulai}'),
          Text(k.lokasi),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(k, data))),
              child: const Text('Lihat Detail'),
            ),
          ),
        ]),
      );
}

class BerandaTab extends StatelessWidget {
  final Data data;
  final void Function(int) pindah;
  const BerandaTab(this.data, {super.key, required this.pindah});
  @override
  Widget build(BuildContext context) {
    final m = data.mendatang;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Center(child: Logo(size: 70)),
      const SizedBox(height: 10),
      const Center(child: Text("Assalamu'alaikum", style: TextStyle(color: kHijau, fontSize: 16))),
      const Center(child: Text('Selamat Datang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Kegiatan Terdekat', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => pindah(1), child: const Text('Lihat Semua')),
      ]),
      if (m.isEmpty)
        const Padding(padding: EdgeInsets.all(12), child: Text('Belum ada kegiatan mendatang. Cek lagi nanti.'))
      else
        ...m.take(3).map((k) => KegiatanCard(k, data)),
      const SizedBox(height: 8),
      ListTile(
        tileColor: kHijauMuda,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: const Icon(Icons.menu_book, color: kBiru),
        title: const Text('Edukasi Thibbun Nabawi'),
        subtitle: const Text('Bekam, herbal, dan pola hidup sehat'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => pindah(2),
      ),
    ]);
  }
}

class KalenderTab extends StatefulWidget {
  final Data data;
  const KalenderTab(this.data, {super.key});
  @override
  State<KalenderTab> createState() => _KalenderTabState();
}

class _KalenderTabState extends State<KalenderTab> {
  DateTime bln = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? dipilih;

  @override
  Widget build(BuildContext context) {
    final semua = widget.data.kegiatan;
    final offset = bln.weekday - 1;
    final total = DateTime(bln.year, bln.month + 1, 0).day;
    final sel = dipilih;
    final daftar = sel == null ? widget.data.mendatang : semua.where((k) => sameDay(k.tanggal, sel)).toList();
    final today = DateTime.now();

    final cells = <Widget>[
      for (final h in hariPendek) Center(child: Text(h, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
      for (var i = 0; i < offset; i++) const SizedBox(),
      for (var d = 1; d <= total; d++) _hari(DateTime(bln.year, bln.month, d), semua, today),
    ];

    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => bln = DateTime(bln.year, bln.month - 1))),
        Text('${bulan[bln.month - 1]} ${bln.year}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => bln = DateTime(bln.year, bln.month + 1))),
      ]),
      GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells),
      const SizedBox(height: 8),
      Row(children: [
        const Icon(Icons.circle, size: 10, color: kBiru),
        const SizedBox(width: 6),
        const Text('Ada kegiatan'),
        const Spacer(),
        if (sel != null) TextButton(onPressed: () => setState(() => dipilih = null), child: const Text('Tampilkan semua')),
      ]),
      const SizedBox(height: 8),
      Text(sel == null ? 'Kegiatan Mendatang' : 'Kegiatan ${sel.day} ${bulan[sel.month - 1]} ${sel.year}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (daftar.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('Tidak ada kegiatan.')),
      ...daftar.map((k) => KegiatanCard(k, widget.data)),
    ]);
  }

  Widget _hari(DateTime d, List<Kegiatan> semua, DateTime today) {
    final ada = semua.any((k) => sameDay(k.tanggal, d));
    final pilih = dipilih != null && sameDay(dipilih!, d);
    final isToday = sameDay(d, today);
    return GestureDetector(
      onTap: () => setState(() => dipilih = d),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pilih ? kHijau : null,
          border: isToday && !pilih ? Border.all(color: kHijau) : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${d.day}', style: TextStyle(color: pilih ? Colors.white : Colors.black87)),
          if (ada) Icon(Icons.circle, size: 6, color: pilih ? Colors.white : kBiru) else const SizedBox(height: 6),
        ]),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final Kegiatan k;
  final Data data;
  const DetailPage(this.k, this.data, {super.key});
  Widget baris(IconData i, String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(i, color: kHijau, size: 20), const SizedBox(width: 10), Expanded(child: Text(t))]),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail Kegiatan')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(k.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          baris(Icons.event, k.tanggalPanjang),
          baris(Icons.schedule, '${k.mulai} - ${k.selesai}'),
          baris(Icons.place, k.lokasi),
          baris(Icons.local_hospital, 'Jenis: ${k.jenis}'),
          if (k.kuota > 0) baris(Icons.people, 'Kuota: ${k.kuota} peserta'),
          const SizedBox(height: 12),
          const Text('Deskripsi:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(k.deskripsi),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.map),
                label: const Text('Lihat Peta'),
                onPressed: () => bukaUrl(context, Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(k.lokasi)}')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Bagikan'),
                onPressed: () => bukaUrl(
                    context,
                    Uri.parse('https://wa.me/?text=${Uri.encodeComponent("${k.nama}\n${k.tanggalPanjang}, ${k.mulai}\n${k.lokasi}\n\nAyo ikut! Aplikasi Sedekah Sehat Indonesia Peduli.")}')),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DaftarPage(data, k))),
            child: const Text('Daftar'),
          ),
        ]),
      );
}

class DaftarPage extends StatefulWidget {
  final Data data;
  final Kegiatan awal;
  const DaftarPage(this.data, this.awal, {super.key});
  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final form = GlobalKey<FormState>();
  final nama = TextEditingController();
  final wa = TextEditingController();
  late String pilihId = widget.awal.id;

  static String normalisasi(String s) {
    var d = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('0')) d = '62${d.substring(1)}';
    return d;
  }

  @override
  void dispose() {
    nama.dispose();
    wa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = widget.data.mendatang;
    final ada = pilihan.any((k) => k.id == pilihId);
    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: nama,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nama Lengkap', hintText: 'Contoh: Ahmad', border: OutlineInputBorder()),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: wa,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Nomor WhatsApp', hintText: '08xxxxxxxxxx', border: OutlineInputBorder()),
            validator: (v) => RegExp(r'^628\d{8,12}$').hasMatch(normalisasi(v ?? '')) ? null : 'Masukkan nomor WhatsApp Indonesia yang benar',
          ),
          const SizedBox(height: 14),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Pilih Kegiatan', border: OutlineInputBorder()),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: ada ? pilihId : null,
                hint: const Text('Pilih kegiatan'),
                items: pilihan.map((k) => DropdownMenuItem(value: k.id, child: Text('${k.nama} (${k.tanggalPendek})', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (id) => setState(() => pilihId = id ?? pilihId),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF8DC), borderRadius: BorderRadius.circular(10)),
            child: const Text('Pastikan data sudah benar sebelum mengirim. Nomor hanya dipakai untuk konfirmasi kegiatan.'),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
            onPressed: () {
              if (!form.currentState!.validate()) return;
              if (!ada) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih kegiatan terlebih dahulu.')));
                return;
              }
              final k = pilihan.firstWhere((k) => k.id == pilihId);
              Navigator.push(context, MaterialPageRoute(builder: (_) => KonfirmasiPage(nama.text.trim(), normalisasi(wa.text), k)));
            },
            child: const Text('Kirim Pendaftaran'),
          ),
        ]),
      ),
    );
  }
}

class KonfirmasiPage extends StatelessWidget {
  final String nama, wa;
  final Kegiatan k;
  const KonfirmasiPage(this.nama, this.wa, this.k, {super.key});
  @override
  Widget build(BuildContext context) {
    final pesan = "Assalamu'alaikum, saya ingin mendaftar kegiatan.\n\nNama: $nama\nNo. WhatsApp: $wa\nKegiatan: ${k.nama}\nTanggal: ${k.tanggalPendek}";
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi'), automaticallyImplyLeading: false),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.check_circle, color: kHijau, size: 90),
        const SizedBox(height: 10),
        const Center(child: Text('Satu langkah lagi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        const SizedBox(height: 6),
        const Text('Tekan tombol di bawah untuk mengirim pendaftaran ke admin lewat WhatsApp. Pendaftaran baru tercatat setelah pesan terkirim.', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: kHijauMuda, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Nama: $nama'),
            Text('WhatsApp: $wa'),
            Text('Kegiatan: ${k.nama}'),
            Text('Tanggal: ${k.tanggalPendek}'),
          ]),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
          icon: const Icon(Icons.send),
          label: const Text('Kirim lewat WhatsApp'),
          onPressed: () async {
            await Riwayat.simpan(nama, k);
            if (context.mounted) bukaWhatsApp(context, pesan);
          },
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          child: const Text('Kembali ke Beranda'),
        ),
      ]),
    );
  }
}

class EdukasiTab extends StatelessWidget {
  final Data data;
  const EdukasiTab(this.data, {super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        for (final m in data.materi)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: kHijauMuda, borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              leading: const Icon(Icons.eco, color: kHijau, size: 32),
              title: Text(m.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(m.ringkas),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MateriPage(m))),
            ),
          ),
      ]);
}

class MateriPage extends StatelessWidget {
  final Materi m;
  const MateriPage(this.m, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail Materi')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(m.judul, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Diperbarui: ${m.diperbarui}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          Text(m.isi, style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 16),
          const Text('Sumber Referensi:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(m.sumber),
          const SizedBox(height: 16),
          const Text('Informasi ini untuk edukasi, bukan pengganti pemeriksaan dokter.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54)),
        ]),
      );
}

class ProfilTab extends StatelessWidget {
  const ProfilTab({super.key});
  void _info(BuildContext c, String judul, String isi) => showDialog(
        context: c,
        builder: (_) => AlertDialog(title: Text(judul), content: Text(isi), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup'))]),
      );
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const Center(child: Logo(size: 80)),
        const SizedBox(height: 10),
        const Center(child: Text('Sedekah Sehat Indonesia Peduli', style: TextStyle(fontWeight: FontWeight.bold, color: kHijau))),
        const Center(child: Text('Versi 1.0.0')),
        const SizedBox(height: 16),
        ListTile(
            leading: const Icon(Icons.history, color: kBiru),
            title: const Text('Riwayat Pendaftaran'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPage()))),
        ListTile(
            leading: const Icon(Icons.info, color: kBiru),
            title: const Text('Tentang Aplikasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _info(context, 'Tentang Aplikasi', 'Aplikasi bakti sosial dan edukasi Thibbun Nabawi untuk masyarakat Kabupaten Klaten.')),
        ListTile(
            leading: const Icon(Icons.privacy_tip, color: kBiru),
            title: const Text('Kebijakan Privasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _info(context, 'Kebijakan Privasi', 'Nama dan nomor WhatsApp hanya dikirim ke admin untuk konfirmasi kegiatan. Aplikasi tidak menyimpan data Anda di server.')),
        ListTile(
            leading: const Icon(Icons.phone, color: kBiru),
            title: const Text('Hubungi Kami'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => bukaWhatsApp(context, "Assalamu'alaikum, saya ingin bertanya tentang Sedekah Sehat Indonesia Peduli.")),
      ]);
}

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Riwayat Pendaftaran')),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: Riwayat.baca(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final l = snap.data!;
            if (l.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Belum ada pendaftaran. Daftar kegiatan dari menu Kalender.', textAlign: TextAlign.center)));
            return ListView(padding: const EdgeInsets.all(16), children: [
              for (final r in l)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: kHijauMuda, borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle, color: kHijau),
                    title: Text('${r['kegiatan']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${r['nama']} • ${r['tanggal']}'),
                  ),
                ),
            ]);
          },
        ),
      );
}
