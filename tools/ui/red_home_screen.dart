import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RedHomeScreen extends StatelessWidget {
  final VoidCallback onGenerate, onSongCovers, onRealtime, onVoiceChanger;
  final VoidCallback onModels, onTrain, onAudioTools, onSettings, onFullRvc, onYouTube;

  const RedHomeScreen({
    super.key,
    required this.onGenerate,
    required this.onSongCovers,
    required this.onRealtime,
    required this.onVoiceChanger,
    required this.onModels,
    required this.onTrain,
    required this.onAudioTools,
    required this.onSettings,
    required this.onFullRvc,
    required this.onYouTube,
  });

  static const bg = Color(0xFF050508);
  static const panel = Color(0xFF101016);
  static const red = Color(0xFFFF294F);
  static const muted = Color(0xFF96939E);
  static const line = Color(0xFF29232D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(17, 13, 17, 30),
              sliver: SliverList(delegate: SliverChildListDelegate([
                _topBar(),
                const SizedBox(height: 22),
                _hero(),
                const SizedBox(height: 27),
                _sectionHeader('THE STUDIO', 'YOUR SOUND. YOUR RULES.'),
                const SizedBox(height: 13),
                _featureGrid(),
                const SizedBox(height: 28),
                _sectionHeader('YOUR VOICE VAULT', 'MODELS, TRAINING & SOUND TOOLS'),
                const SizedBox(height: 13),
                _vault(),
                const SizedBox(height: 18),
                _privacyPanel(),
                const SizedBox(height: 22),
                _creatorFooter(),
              ])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => Row(children: [
    Container(
      width: 54, height: 54,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF541020), Color(0xFF160A10)]),
        border: Border.all(color: const Color(0x99FF3154), width: 1.1),
        boxShadow: const [BoxShadow(color: Color(0x44FF1748), blurRadius: 23, spreadRadius: 1)],
      ),
      child: SvgPicture.asset('assets/images/reds-ultimate-rvc-logo.svg'),
    ),
    const SizedBox(width: 12),
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text("RED'S ULTIMATE", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.25)),
      SizedBox(height: 2),
      Text('R V C  /  AUDIO LAB', style: TextStyle(color: Color(0xFFFF7188), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 2.1)),
    ])),
    _iconButton(Icons.tune_rounded, onSettings, 'Studio settings'),
  ]);

  Widget _hero() => Container(
    height: 315,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(29),
      border: Border.all(color: const Color(0x99A52A45), width: 1),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF501020), Color(0xFF24101B), Color(0xFF0C0B12), Color(0xFF08090E)],
        stops: [0, .34, .72, 1]),
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 32, offset: Offset(0, 16))],
    ),
    child: Stack(children: [
      Positioned(right: -38, top: 8, child: Icon(Icons.graphic_eq_rounded, size: 235, color: Colors.white.withOpacity(.055))),
      Positioned(right: 8, top: 43, child: Container(
        width: 150, height: 150,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x33FF7890), width: 1.2),
          boxShadow: const [BoxShadow(color: Color(0x44FF1748), blurRadius: 48, spreadRadius: 8)]),
        child: const Center(child: Icon(Icons.mic_none_rounded, size: 91, color: Color(0x55FFFFFF))),
      )),
      Positioned(left: 0, right: 0, bottom: 0, height: 92, child: CustomPaint(painter: _WavePainter())),
      Padding(padding: const EdgeInsets.fromLTRB(20, 19, 20, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: const Color(0x44FFFFFF), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0x44FFFFFF))),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.graphic_eq_rounded, color: Color(0xFFFFA0B0), size: 13),
              SizedBox(width: 6),
              Text('THE VOICE STUDIO', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
            ])),
          const Spacer(),
          const Icon(Icons.circle, color: Color(0xFF72D9A0), size: 7),
          const SizedBox(width: 6),
          const Text('ENGINE READY', style: TextStyle(color: Color(0xFFB5E8C9), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ]),
        const SizedBox(height: 27),
        const Text('YOUR VOICE.\nYOUR SIGNATURE.', style: TextStyle(fontSize: 29, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1.1)),
        const SizedBox(height: 10),
        const SizedBox(width: 220, child: Text('Shape, transform and create with your own voice models.', style: TextStyle(color: Color(0xFFD5C8CE), fontSize: 11, height: 1.45))),
        const Spacer(),
        SizedBox(height: 49, width: double.infinity, child: ElevatedButton(
          onPressed: onGenerate,
          style: ElevatedButton.styleFrom(
            backgroundColor: red, foregroundColor: Colors.white, elevation: 8,
            shadowColor: const Color(0x99FF1748),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.graphic_eq_rounded, size: 19),
            SizedBox(width: 9),
            Text('OPEN VOICE CONVERSION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.05)),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 16),
          ]),
        )),
      ])),
    ]),
  );

  Widget _sectionHeader(String title, String subtitle) => Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.35)),
    ])),
    Container(width: 38, height: 2, decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(5),
      boxShadow: const [BoxShadow(color: Color(0x88FF3154), blurRadius: 8)])),
  ]);

  Widget _featureGrid() => LayoutBuilder(builder: (context, constraints) {
    final w = (constraints.maxWidth - 12) / 2;
    return Wrap(spacing: 12, runSpacing: 12, children: [
      _FeatureCard(width: w, number: '01', icon: Icons.music_video_rounded, title: 'SONG COVERS', description: 'Separate vocals, convert with your PTH voice, then mix the full song.', onTap: onSongCovers, featured: true),
      _FeatureCard(width: w, number: '02', icon: Icons.mic_external_on_rounded, title: 'VOICE CHANGER', description: 'Record, transform, listen.', onTap: onVoiceChanger),
      _FeatureCard(width: w, number: '03', icon: Icons.bolt_rounded, title: 'REALTIME', description: 'Live voice conversion · experimental.', onTap: onRealtime),
      _FeatureCard(width: w, number: '04', icon: Icons.tune_rounded, title: 'PRO WORKSPACE', description: 'Explore the complete RVC controls.', onTap: onFullRvc),
    ]);
  });

  Widget _vault() => Container(
    decoration: BoxDecoration(
      color: panel, borderRadius: BorderRadius.circular(22),
      border: Border.all(color: line),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 20, offset: Offset(0, 8))],
    ),
    child: Column(children: [
      _VaultRow(icon: Icons.library_music_rounded, title: 'VOICE LIBRARY', subtitle: 'Your imported PTH voice models', onTap: onModels),
      _separator(),
      _VaultRow(icon: Icons.auto_awesome_rounded, title: 'TRAIN A NEW VOICE', subtitle: 'Record samples and prepare a dataset', onTap: onTrain, accent: true),
      _separator(),
      _VaultRow(icon: Icons.equalizer_rounded, title: 'AUDIO & INDEX TOOLS', subtitle: 'Manage audio and retrieval indexes', onTap: onAudioTools),
    ]),
  );

  Widget _separator() => const Divider(height: 1, indent: 65, color: line);

  Widget _privacyPanel() => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: const Color(0xFF0D1113), borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFF263C34)),
    ),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_moon_outlined, color: Color(0xFF83DDB0), size: 21),
      SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('YOUR VOICE. YOUR CONTROL.', style: TextStyle(color: Color(0xFFB2E7C9), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        SizedBox(height: 5),
        Text('Imported models and local conversions stay on your phone. Compatible RVC v2 PTH checkpoints are supported. Cloud training is not yet connected; recordings are not uploaded automatically.', style: TextStyle(color: Color(0xFFAEBBB5), fontSize: 10, height: 1.5)),
      ])),
    ]),
  );

  Widget _creatorFooter() => Column(children: [
    TextButton.icon(onPressed: onYouTube, icon: const Icon(Icons.play_circle_outline_rounded, size: 17),
      label: const Text('LITTLE RED BIG SMILE'),
      style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF8295),
        textStyle: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4))),
    const Text('CREATED BY LittleRedBigSmile', style: TextStyle(color: Color(0xFF68636E), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
  ]);

  Widget _iconButton(IconData icon, VoidCallback action, String tooltip) => Tooltip(
    message: tooltip,
    child: Material(color: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: line)),
      child: InkWell(onTap: action, borderRadius: BorderRadius.circular(15),
        child: SizedBox(width: 46, height: 46, child: Icon(icon, color: const Color(0xFFE8DDE2), size: 20))),
    ),
  );
}

class _FeatureCard extends StatelessWidget {
  final double width;
  final String number, title, description;
  final IconData icon;
  final VoidCallback onTap;
  final bool featured;
  const _FeatureCard({required this.width, required this.number, required this.icon, required this.title, required this.description, required this.onTap, this.featured = false});

  @override
  Widget build(BuildContext context) => SizedBox(width: width, height: 157, child: Material(
    color: const Color(0xFF101016), borderRadius: BorderRadius.circular(21),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: featured ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF42101F), Color(0xFF171018), Color(0xFF101016)]) : null,
          border: Border.all(color: featured ? const Color(0x99C33250) : const Color(0xFF29232D)),
          boxShadow: featured ? const [BoxShadow(color: Color(0x221F0009), blurRadius: 16)] : null,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 42, height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: featured ? [const Color(0xFFFF4969), const Color(0xFF8D1632)] : [const Color(0xFF34202A), const Color(0xFF1B151D)]),
                boxShadow: featured ? const [BoxShadow(color: Color(0x55FF3154), blurRadius: 14)] : null,
              ),
              child: Icon(icon, color: featured ? Colors.white : const Color(0xFFFF8298), size: 21)),
            const Spacer(),
            Text(number, style: const TextStyle(color: Color(0xFF71636D), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ]),
          const Spacer(),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8)),
          const SizedBox(height: 5),
          Text(description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFAAA3AE), fontSize: 9, height: 1.35)),
        ]),
      ),
    ),
  ));
}

class _VaultRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool accent;
  const _VaultRow({required this.icon, required this.title, required this.subtitle, required this.onTap, this.accent = false});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), child: Row(children: [
        Container(width: 42, height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: accent ? const Color(0xFF35111F) : const Color(0xFF211923),
            border: Border.all(color: accent ? const Color(0x66FF3154) : const Color(0xFF342A36)),
          ),
          child: Icon(icon, color: const Color(0xFFFF8298), size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .9)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF9B95A0), fontSize: 9.5)),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF77707B), size: 13),
      ])),
    ),
  );
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.15;
    for (var layer = 0; layer < 3; layer++) {
      p.color = [const Color(0x66FF4265), const Color(0x33FF7890), const Color(0x22FFFFFF)][layer];
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 3) {
        final y = size.height * (.48 + layer * .12) +
            (10 + layer * 5) * (0.55 * math.sin(x / size.width * 18) + 0.45 * math.cos(x / size.width * 31));
        if (x == 0) { path.moveTo(x, y); } else { path.lineTo(x, y); }
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
