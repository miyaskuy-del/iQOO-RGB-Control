import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:monster_halo/monster_halo.dart';

void main() => runApp(const IQOORGBApp());

class IQOORGBApp extends StatelessWidget {
  const IQOORGBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iQOO RGB Control',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HaloDashboard(),
    );
  }
}

class HaloDashboard extends StatefulWidget {
  const HaloDashboard({super.key});

  @override
  State<HaloDashboard> createState() => _HaloDashboardState();
}

class _HaloDashboardState extends State<HaloDashboard> {
  final MonsterHalo _halo = MonsterHalo.instance;
  Color _color = const Color(0xFF00E5FF);
  int _brightness = 85;
  int _period = 700;
  String _status = 'Belum diuji';
  HaloHandle? _lastHandle;
  bool _busy = false;

  HaloColor get _haloColor => HaloColor.fromColor(_color);

  Future<void> _run(String label, Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = 'Menjalankan: $label...';
    });
    try {
      await action();
      if (mounted) setState(() => _status = '$label berhasil dikirim ke layanan LED.');
    } on PlatformException catch (e) {
      if (mounted) setState(() => _status = 'Gagal: ${e.code} ${e.message ?? ''}');
    } catch (e) {
      if (mounted) setState(() => _status = 'Gagal: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _solid() => _run('Warna solid', () async {
    final effect = HaloEffectBuilder()
        .style(HaloStyle.solid)
        .color(_haloColor)
        .brightness(_brightness)
        .build();
    _lastHandle = await _halo.play(effect);
  });

  Future<void> _perLed() => _run('Empat warna', () async {
    final effect = HaloEffectBuilder()
        .style(HaloStyle.perLedSolid)
        .perLed(
          HaloColor.fromColor(_color),
          HaloColor.fromColor(Colors.purple),
          HaloColor.fromColor(Colors.blue),
          HaloColor.fromColor(Colors.cyan),
        )
        .brightness(_brightness)
        .build();
    _lastHandle = await _halo.play(effect);
  });

  Future<void> _effect(HaloStyle style, String label) => _run(label, () async {
    final effect = HaloEffectBuilder()
        .style(style)
        .colors([
          _haloColor,
          HaloColor.fromColor(Colors.purple),
          HaloColor.fromColor(Colors.cyan),
          HaloColor.fromColor(Colors.white),
        ])
        .periodMs(_period)
        .count(30)
        .brightness(_brightness)
        .build();
    _lastHandle = await _halo.play(effect);
  });

  Future<void> _preset(String label, HaloEffect effect) => _run(label, () async {
    _lastHandle = await _halo.play(effect);
  });

  Future<void> _stop() => _run('Matikan efek', () async {
    await _halo.stopAll();
    _lastHandle = null;
  });

  Future<void> _check() => _run('Pemeriksaan layanan', () async {
    final found = await _halo.hasLight();
    if (!mounted) return;
    setState(() => _status = found
        ? 'Layanan Monster Halo terdeteksi.'
        : 'Layanan Monster Halo tidak terdeteksi pada sistem ini.');
  });

  Widget _section(String title, List<Widget> children) => Card(
    color: const Color(0xFF141925),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ]),
    ),
  );

  Widget _button(String label, VoidCallback onPressed, {bool primary = false}) =>
      FilledButton.tonal(
        style: FilledButton.styleFrom(
          backgroundColor: primary ? const Color(0xFF006C80) : const Color(0xFF252D3D),
          foregroundColor: Colors.white,
        ),
        onPressed: _busy ? null : onPressed,
        child: Text(label),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('iQOO RGB CONTROL'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Cek layanan LED',
            onPressed: _busy ? null : _check,
            icon: const Icon(Icons.radar),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF102B3B), Color(0xFF17152E), Color(0xFF24152D)],
              ),
              border: Border.all(color: const Color(0xFF00D9FF).withOpacity(.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('MONSTER HALO', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(children: [
                Container(width: 18, height: 18, decoration: BoxDecoration(
                  color: _color, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: _color.withOpacity(.8), blurRadius: 16)],
                )),
                const SizedBox(width: 10),
                const Expanded(child: Text('Eksperimental • tanpa root')),
                const Icon(Icons.bolt, color: Color(0xFF00E5FF)),
              ]),
              const SizedBox(height: 14),
              Text(_status, style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 12),
          _section('COLOR STUDIO', [
            _button('Cyan', () => setState(() => _color = Colors.cyan)),
            _button('Ungu', () => setState(() => _color = Colors.purpleAccent)),
            _button('Merah', () => setState(() => _color = Colors.redAccent)),
            _button('Hijau', () => setState(() => _color = Colors.greenAccent)),
            _button('Biru', () => setState(() => _color = Colors.blueAccent)),
            _button('Putih', () => setState(() => _color = Colors.white)),
            _button('Kirim warna', _solid, primary: true),
            _button('4 LED warna', _perLed),
          ]),
          const SizedBox(height: 12),
          _section('DYNAMIC EFFECTS', [
            _button('Rainbow', () => _preset('Rainbow', HaloPresets.rgbRainbow), primary: true),
            _button('Heartbeat', () => _preset('Heartbeat', HaloPresets.heartbeat)),
            _button('Police', () => _preset('Police', HaloPresets.policeStrobe)),
            _button('Comet', () => _preset('Comet', HaloPresets.cometRainbow)),
            _button('Chase', () => _effect(HaloStyle.chase, 'Chase')),
            _button('Strobe', () => _effect(HaloStyle.strobe, 'Strobe')),
            _button('Breathing', () => _effect(HaloStyle.slowPulse, 'Breathing')),
            _button('Pair Flip', () => _effect(HaloStyle.pairFlip, 'Pair Flip')),
          ]),
          const SizedBox(height: 12),
          _section('TUNING', [
            SizedBox(width: double.infinity, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Brightness: $_brightness%'),
              Slider(value: _brightness.toDouble(), min: 1, max: 100,
                onChanged: (v) => setState(() => _brightness = v.round())),
              Text('Speed / period: $_period ms'),
              Slider(value: _period.toDouble(), min: 100, max: 5000,
                onChanged: (v) => setState(() => _period = v.round())),
            ])),
          ]),
          const SizedBox(height: 12),
          _section('CONTROL', [
            _button('TEST LED SERVICE', _check, primary: true),
            _button('STOP ALL', _stop),
          ]),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Catatan: fitur ini mengirim perintah langsung ke layanan vivo_light_service. '
              'Kompatibilitas OriginOS 7 belum terverifikasi. Aktifkan Dynamic Light bawaan '
              'sebelum mengetes. Otomasi musik/notifikasi/baterai belum dimasukkan ke build awal.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
