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

  static const bg = Color(0xFF07080C);
  static const panel = Color(0xFF11141B);
  static const red = Color(0xFFFF3154);
  static const muted = Color(0xFFA8ABB6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _topBar(),
                  const SizedBox(height: 19),
                  _hero(),
                  const SizedBox(height: 22),
                  _sectionHeader('THE STUDIO', 'Everything you need to shape a voice'),
                  const SizedBox(height: 12),
                  _primaryGrid(),
                  const SizedBox(height: 23),
                  _sectionHeader('YOUR VOICE COLLECTION', 'Models, training and sound tools'),
                  const SizedBox(height: 12),
                  _libraryPanel(),
                  const SizedBox(height: 20),
                  _bottomPanel(),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: onYouTube,
                      icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                      label: const Text('LITTLE RED BIG SMILE'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFF8295),
                        textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1, fontSize: 10),
                      ),
                    ),
                  ),
                  const Center(
                    child: Text('CREATED BY LittleRedBigSmile', style: TextStyle(color: Color(0xFF666B76), fontSize: 9, letterSpacing: 1.25, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => Row(
    children: [
      Container(
        width: 43, height: 43,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF171018),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x66FF3154)),
          boxShadow: const [BoxShadow(color: Color(0x22FF3154), blurRadius: 18)],
        ),
        child: SvgPicture.asset('assets/images/reds-ultimate-rvc-logo.svg'),
      ),
      const SizedBox(width: 11),
      const Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("RED'S ULTIMATE RVC", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: .65)),
          SizedBox(height: 3),
          Text('VOICE PRODUCTION STUDIO', style: TextStyle(color: muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.55)),
        ]),
      ),
      _roundAction(Icons.tune_rounded, onSettings, 'Settings'),
    ],
  );

  Widget _hero() => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(27),
      border: Border.all(color: const Color(0x77FF3154)),
      gradient: const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF48101F), Color(0xFF1A111A), Color(0xFF0D1119)],
        stops: [0, .48, 1],
      ),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 28, offset: Offset(0, 13))],
    ),
    child: Stack(
      children: [
        Positioned(right: -32, top: -38, child: Icon(Icons.graphic_eq_rounded, size: 190, color: Colors.white.withOpacity(.045))),
        Padding(
          padding: const EdgeInsets.fromLTRB(19, 18, 19, 19),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const _Pill(icon: Icons.offline_bolt_rounded, label: 'LOCAL CONVERSION'),
              const Spacer(),
              Container(
                width: 7, height: 7,
                decoration: const BoxDecoration(color: Color(0xFF62D99A), shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text('READY', style: TextStyle(color: Color(0xFF9AE8B8), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            ]),
            const SizedBox(height: 17),
            const Text('MAKE EVERY\\nVOICE YOURS.', style: TextStyle(fontSize: 30, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1.1)),
            const SizedBox(height: 9),
            const Text('A complete voice-conversion workspace, designed for your Android phone.', style: TextStyle(color: Color(0xFFD0C7CE), height: 1.4, fontSize: 12)),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity, height: 49,
              child: ElevatedButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.graphic_eq_rounded),
                label: const Text('START VOICE CONVERSION'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: red, foregroundColor: Colors.white,
                  elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .65, fontSize: 11),
                ),
              ),
            ),
          ]),
        ),
      ],
    ),
  );

  Widget _sectionHeader(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: Color(0xFFFF7188), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.9)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 11.5)),
    ],
  );

  Widget _primaryGrid() => LayoutBuilder(builder: (context, constraints) {
    final width = (constraints.maxWidth - 11) / 2;
    return Wrap(spacing: 11, runSpacing: 11, children: [
      _StudioTile(width: width, icon: Icons.music_video_rounded, title: 'SONG COVERS', subtitle: 'Separate vocals, convert with your PTH voice, then mix the full song', onTap: onSongCovers, featured: true),
      _StudioTile(width: width, icon: Icons.mic_external_on_rounded, title: 'VOICE CHANGER', subtitle: 'Record and convert your voice', onTap: onVoiceChanger),
      _StudioTile(width: width, icon: Icons.bolt_rounded, title: 'REALTIME MODE', subtitle: 'Live conversion · experimental', onTap: onRealtime, caution: true),
      _StudioTile(width: width, icon: Icons.dashboard_customize_rounded, title: 'FULL WORKSPACE', subtitle: 'Open all RVC controls and tools', onTap: onFullRvc),
    ]);
  });

  Widget _libraryPanel() => Container(
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(21), border: Border.all(color: const Color(0xFF292D38))),
    child: Column(children: [
      _LibraryRow(icon: Icons.library_music_rounded, title: 'Voice library', subtitle: 'Import and manage PTH models', onTap: onModels),
      const Divider(height: 1, indent: 58, color: Color(0xFF292D38)),
      _LibraryRow(icon: Icons.auto_awesome_rounded, title: 'Train a new voice', subtitle: 'Record samples and prepare a training set', onTap: onTrain, highlight: true),
      const Divider(height: 1, indent: 58, color: Color(0xFF292D38)),
      _LibraryRow(icon: Icons.equalizer_rounded, title: 'Audio & index tools', subtitle: 'Inspect and prepare RVC index files', onTap: onAudioTools),
    ]),
  );

  Widget _bottomPanel() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF0D1016), borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFF272C36)),
    ),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_moon_outlined, color: Color(0xFFFF7188), size: 19),
      SizedBox(width: 10),
      Expanded(child: Text(
        'Your imported voice models and local conversions stay on your phone. Native PTH support is for compatible RVC v2 checkpoints (768 dimensions / 100 fps). Cloud training is not yet activated; your recordings are never uploaded automatically.',
        style: TextStyle(color: Color(0xFFB8BDC8), fontSize: 10.5, height: 1.45),
      )),
    ]),
  );

  Widget _roundAction(IconData icon, VoidCallback action, String tooltip) => Tooltip(
    message: tooltip,
    child: Material(
      color: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFF303440))),
      child: InkWell(onTap: action, borderRadius: BorderRadius.circular(14), child: SizedBox(width: 43, height: 43, child: Icon(icon, color: const Color(0xFFD7D9E0), size: 20))),
    ),
  );
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pill({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0x33FFFFFF))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: const Color(0xFFFFA0AE), size: 12),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .8)),
    ]),
  );
}

class _StudioTile extends StatelessWidget {
  final double width;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool featured;
  final bool caution;
  const _StudioTile({required this.width, required this.icon, required this.title, required this.subtitle, required this.onTap, this.featured = false, this.caution = false});

  @override
  Widget build(BuildContext context) {
    final accent = caution ? const Color(0xFFFFB66D) : RedHomeScreen.red;
    return SizedBox(
      width: width,
      height: 137,
      child: Material(
        color: const Color(0xFF11141B),
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: featured ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF32131D), Color(0xFF11141B)]) : null,
              border: Border.all(color: featured ? const Color(0x88FF3154) : const Color(0xFF2A2F39)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 37, height: 37,
                decoration: BoxDecoration(color: accent.withOpacity(.13), borderRadius: BorderRadius.circular(12), border: Border.all(color: accent.withOpacity(.23))),
                child: Icon(icon, color: accent, size: 20),
              ),
              const Spacer(),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: .45)),
              const SizedBox(height: 4),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: RedHomeScreen.muted, fontSize: 9.5, height: 1.25)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _LibraryRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool highlight;
  const _LibraryRow({required this.icon, required this.title, required this.subtitle, required this.onTap, this.highlight = false});
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
    leading: Container(
      width: 39, height: 39,
      decoration: BoxDecoration(color: highlight ? const Color(0x22FF3154) : const Color(0xFF20242E), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: highlight ? RedHomeScreen.red : const Color(0xFFCFD2DC), size: 20),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
    subtitle: Text(subtitle, style: const TextStyle(color: RedHomeScreen.muted, fontSize: 10)),
    trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF747A87)),
  );
}
