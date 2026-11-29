import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:archive/archive_io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/rvc_bridge.dart';

/// Records, imports and organises voice samples privately on this device.
/// Full RVC neural-network training is not advertised as an on-device feature.
class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});
  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final RVCBridge _bridge = RVCBridge();
  final List<String> _samples = [];
  final Set<String> _importedSamples = {};
  final TextEditingController _name = TextEditingController(text: 'Red Voice');
  bool _busy = false;
  bool _recording = false;
  String _status = 'Add clean voice samples to begin';
  String? _datasetPath;

  @override
  void initState() {
    super.initState();
    _restorePreparedDataset();
  }

  void _showTrainingLimits() {
    setState(() => _status =
        'This phone can record and prepare voice samples, but it cannot reliably train a full RVC neural voice model locally. No model has been trained. Your samples remain private in app storage; conversion of an existing compatible voice model is available in the conversion tools.');
  }

  Future<void> _restorePreparedDataset() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('red_rvc_last_dataset_path');
    final name = prefs.getString('red_rvc_last_dataset_name');
    final pendingSaved = prefs.getStringList('red_rvc_pending_recordings') ?? [];
    final pending = pendingSaved.where((p) => File(p).existsSync()).toList();
    await prefs.setStringList('red_rvc_pending_recordings', pending);
    if (!mounted) return;
    if (name != null && name.isNotEmpty) _name.text = name;
    final hasDataset = path != null && await Directory(path).exists();
    var restored = <String>[];
    if (hasDataset) {
      final audio = Directory('$path/audio');
      restored = await audio.exists()
          ? await audio.list().where((entity) => entity is File).cast<File>().map((file) => file.path).toList()
          : <String>[];
    } else {
      await prefs.remove('red_rvc_last_dataset_path');
      await prefs.remove('red_rvc_last_dataset_name');
    }
    restored.addAll(pending.where((p) => !restored.contains(p)));
    if (mounted && restored.isNotEmpty) {
      setState(() {
        _datasetPath = hasDataset ? path : null;
        _samples
          ..clear()
          ..addAll(restored);
        _status = !hasDataset
            ? 'Recovered recording sample(s). Prepare a dataset to keep them.'
            : 'Prepared dataset restored. You can export it or continue adding samples.';
      });
    }
  }

  Future<void> _rememberPendingRecording(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList('red_rvc_pending_recordings') ?? [];
    if (!pending.contains(path)) pending.add(path);
    await prefs.setStringList('red_rvc_pending_recordings', pending);
  }

  @override
  void dispose() {
    if (_recording) {
      unawaited(_bridge.stopRecording().then(_rememberPendingRecording).catchError((_) {}));
    }
    _name.dispose();
    super.dispose();
  }

  Future<void> _addAudio() async {
    if (_busy || _recording) return;
    try {
      // Use the same Android Storage Access Framework import route as Song Covers.
      // Samsung My Files often returns content:// URIs rather than filesystem paths;
      // FilePicker's path-only filter silently discarded those valid selections.
      final importedFiles = await _bridge.pickAndImportAudioFiles();
      if (importedFiles.isEmpty) return;
      final paths = <String>[];
      for (final imported in importedFiles) {
        final path = imported.path;
        final lower = path.toLowerCase();
        final supported = ['.wav','.flac','.mp3','.m4a','.ogg','.aac']
            .any((extension) => lower.endsWith(extension));
        if (supported && await File(path).exists()) {
          if (!paths.contains(path)) paths.add(path);
        } else {
          await _bridge.releaseImportedFile(path);
        }
      }
      if (!mounted) return;
      setState(() {
        for (final p in paths) { if (!_samples.contains(p)) _samples.add(p); _importedSamples.add(p); }
        _status = paths.isEmpty
            ? 'No supported audio files were imported. Choose WAV, FLAC, MP3, M4A, OGG or AAC.'
            : '${_samples.length} sample(s) selected';
      });
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not import audio: $e');
    }
  }

  Future<void> _recordSample() async {
    if (_busy) return;
    try {
      if (!_recording) {
        final permission = await Permission.microphone.request();
        if (!mounted) return;
        if (!permission.isGranted) {
          if (mounted) {
            setState(() => _status = permission.isPermanentlyDenied
                ? 'Microphone permission is blocked. Enable it in Android App settings.'
                : 'Microphone permission is required to record a voice sample.');
          }
          return;
        }
        await _bridge.startRecording();
        if (!mounted) {
          final path = await _bridge.stopRecording();
          await _rememberPendingRecording(path);
          return;
        }
        setState(() { _recording = true; _status = 'Recording…'; });
      } else {
        setState(() => _recording = false);
        final path = await _bridge.stopRecording();
        if (!mounted) {
          await _rememberPendingRecording(path);
          return;
        }
        setState(() {
          if (!_samples.contains(path)) _samples.add(path);
          _status = '${_samples.length} sample(s) selected';
        });
      }
    } catch (e) {
      if (mounted) setState(() { _recording = false; _status = 'Recording error: $e'; });
    }
  }

  Future<void> _prepareDataset() async {
    if (_samples.isEmpty || _busy || _recording) return;
    setState(() { _busy = true; _status = 'Checking sample audio and preparing your private dataset…'; });
    try {
      var totalSeconds = 0.0;
      for (final path in _samples) {
        if (!await File(path).exists()) continue;
        final duration = await _bridge.getAudioDuration(path);
        totalSeconds += duration.inMilliseconds / 1000.0;
      }
      if (totalSeconds < 60.0) {
        throw Exception('The genuine RVC training workflow needs at least 60 seconds of readable speech audio in total. You currently have about ${totalSeconds.toStringAsFixed(0)} seconds. Add more clean voice samples and try again.');
      }
      final docs = await getApplicationDocumentsDirectory();
      final safe = _name.text.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final root = Directory('${docs.path}/rvc_datasets/${safe.isEmpty ? 'voice' : safe}');
      final data = Directory('${root.path}/audio');
      await data.create(recursive: true);
      for (var i = 0; i < _samples.length; i++) {
        final src = File(_samples[i]);
        if (!await src.exists()) continue;
        if (src.absolute.path.startsWith(data.absolute.path + Platform.pathSeparator)) continue;
        final base = src.uri.pathSegments.last.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
        await src.copy('${data.path}/${i.toString().padLeft(4, '0')}_$base');
      }
      final totalSamples = await data.list().where((entity) => entity is File).length;
      await File('${root.path}/README.txt').writeAsString(
        "RED'S ULTIMATE RVC — DATASET\nVoice: ${_name.text.trim()}\nAudio files: $totalSamples\n\nThis is a prepared dataset only; no neural voice model or retrieval index has been trained.\n",
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('red_rvc_last_dataset_path', root.path);
      await prefs.setString('red_rvc_last_dataset_name', _name.text.trim());
      await prefs.remove('red_rvc_pending_recordings');
      if (mounted) setState(() {
        _datasetPath = root.path;
        _status = '$totalSamples sample(s) in the prepared dataset. No model has been trained.';
      });
    } catch (e) {
      if (mounted) setState(() => _status = 'Dataset preparation failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareDataset() async {
    if (_datasetPath == null || _busy || _recording) return;
    setState(() { _busy = true; _status = 'Preparing dataset for sharing…'; });
    try {
      final audio = Directory('$_datasetPath/audio');
      if (!await audio.exists()) throw Exception('Prepared audio folder is missing.');
      final files = await audio.list().where((entity) => entity is File).cast<File>().toList();
      if (files.isEmpty) throw Exception('There are no prepared audio samples to export.');
      final safeName = _name.text.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final zipPath = '${(await getTemporaryDirectory()).path}/${safeName.isEmpty ? 'voice' : safeName}_rvc_dataset.zip';
      final encoder = ZipFileEncoder();
      encoder.create(zipPath);
      encoder.addDirectory(audio, includeDirName: true);
      encoder.close();
      final archive = File(zipPath);
      if (!await archive.exists() || await archive.length() == 0) {
        throw Exception('Dataset ZIP could not be created.');
      }
      await Share.shareXFiles(
        [XFile(zipPath, mimeType: 'application/zip')],
        text: 'Red’s Ultimate RVC voice dataset — ${_name.text.trim()}',
      );
      if (mounted) setState(() => _status = 'Dataset exported as ${archive.uri.pathSegments.last} (${files.length} audio samples).');
    } catch (e) {
      if (mounted) setState(() => _status = 'Dataset export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<void> _openCloudTraining() async {
    if (_busy || _recording || _datasetPath == null) return;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF17131A),
        title: const Text('TRAIN A VOICE MODEL'),
        content: const Text(
          'This opens the free GitHub Actions CPU training workflow. First export your dataset ZIP, then upload it to a file host that gives you a direct HTTPS download link. You will paste that link into GitHub Actions and start the run yourself.\n\nImportant privacy warning: this repository and its workflow logs are public. Anyone with repository access may be able to see the dataset URL and run details. Do not use private or confidential recordings. The training may take several hours and is not performed on this phone.',
          style: TextStyle(color: Color(0xFFD0C5CC), height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('OPEN WORKFLOW')),
        ],
      ),
    );
    if (proceed != true) return;
    final uri = Uri.parse('https://github.com/GiggleLootCoin/RedsUltimateRVC/actions/workflows/train-rvc-cpu.yml');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (mounted) setState(() => _status = opened
        ? 'GitHub training workflow opened. Follow its instructions to submit the exported ZIP URL.'
        : 'Could not open GitHub. Visit the training workflow from the repository Actions tab.');
  }

  Future<void> _clear() async {
    if (_datasetPath != null) {
      final d = Directory(_datasetPath!);
      if (await d.exists()) await d.delete(recursive: true);
    }
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList('red_rvc_pending_recordings') ?? [];
    for (final path in pending) {
      try { await File(path).delete(); } catch (_) {}
    }
    await prefs.remove('red_rvc_last_dataset_path');
    await prefs.remove('red_rvc_last_dataset_name');
    await prefs.remove('red_rvc_pending_recordings');
    if (mounted) setState(() { _datasetPath = null; _samples.clear(); _status = 'Workspace cleared'; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF07080C),
    appBar: AppBar(
      backgroundColor: const Color(0xFF090A0F),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: const Text('VOICE DATASET LAB', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
      centerTitle: true,
    ),
    body: SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x77FF3154)),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF42101D), Color(0xFF19121A), Color(0xFF0D1118)]),
              boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Icon(Icons.graphic_eq_rounded, color: Color(0xFFFF91A2), size: 18), SizedBox(width: 8), Text('BUILD A VOICE THAT IS YOURS', style: TextStyle(color: Color(0xFFFFA0AE), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2))]),
              SizedBox(height: 12),
              Text('Your voice model\nstarts with your voice.', style: TextStyle(fontSize: 24, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.65)),
              SizedBox(height: 8),
              Text('Your samples are prepared and stored on this phone. Record or add clean speech samples; they stay in this app while you prepare your dataset.', style: TextStyle(color: Color(0xFFD0C5CC), fontSize: 11.5, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),
          _sectionLabel('01  NAME YOUR VOICE'),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'e.g. My Voice',
              prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFFFF7188)),
              filled: true, fillColor: const Color(0xFF11141B),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF303540))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF303540))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFFF3154), width: 1.3)),
            ),
          ),
          const SizedBox(height: 18),
          _sectionLabel('02  ADD VOICE RECORDINGS'),
          const SizedBox(height: 6),
          const Text('For genuine RVC training, prepare at least 60 seconds of clear speech in total. Several clean recordings are better than one noisy clip.', style: TextStyle(color: Color(0xFF9EA5B2), fontSize: 10.5, height: 1.35)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: SizedBox(height: 51, child: ElevatedButton.icon(
              onPressed: _busy ? null : _recordSample,
              icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
              label: Text(_recording ? 'STOP RECORDING' : 'RECORD VOICE'),
              style: ElevatedButton.styleFrom(backgroundColor: _recording ? const Color(0xFF7D2638) : const Color(0xFFFF3154), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .4)),
            ))),
            const SizedBox(width: 9),
            Expanded(child: SizedBox(height: 51, child: OutlinedButton.icon(
              onPressed: _busy || _recording ? null : _addAudio,
              icon: const Icon(Icons.library_add_rounded), label: const Text('ADD AUDIO'),
              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFFA0AE), side: const BorderSide(color: Color(0xFF783044)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
            ))),
          ]),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF11141B), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF2A303A))),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0x22FF3154), borderRadius: BorderRadius.circular(12)), child: Icon(_recording ? Icons.fiber_manual_record_rounded : Icons.audio_file_rounded, color: const Color(0xFFFF8295))),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_recording ? 'RECORDING IN PROGRESS' : '${_samples.length} AUDIO SAMPLE(S)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .5)),
                const SizedBox(height: 4),
                Text(_status, style: const TextStyle(color: Color(0xFFADB3BF), fontSize: 10.5, height: 1.35)),
              ])),
            ]),
          ),
          if (_samples.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: const Color(0xFF0E1117), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF272D37))),
              child: Column(children: [
                for (var i = 0; i < _samples.take(8).length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 48, color: Color(0xFF252B35)),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.graphic_eq_rounded, color: Color(0xFFFF7188), size: 19),
                    title: Text(_samples[i].split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                    subtitle: Text(_importedSamples.contains(_samples[i]) ? 'Imported audio' : 'Recorded on this phone', style: const TextStyle(color: Color(0xFF89909D), fontSize: 9)),
                  ),
                ],
                if (_samples.length > 8) Padding(padding: const EdgeInsets.all(10), child: Text('+ ${_samples.length - 8} more samples', style: const TextStyle(color: Color(0xFF9299A6), fontSize: 10))),
              ]),
            ),
          ],
          const SizedBox(height: 18),
          _sectionLabel('03  PREPARE YOUR TRAINING FILES'),
          const SizedBox(height: 8),
          SizedBox(height: 52, child: ElevatedButton.icon(
            onPressed: _busy || _recording || _samples.isEmpty ? null : _prepareDataset,
            icon: _busy ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.inventory_2_outlined),
            label: Text(_busy ? 'PREPARING YOUR DATASET…' : 'PREPARE MY DATASET'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF202631), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .65)),
          )),
          if (_datasetPath != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF101A17), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF285540))),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check_circle_outline_rounded, color: Color(0xFF78DFA6), size: 19),
                SizedBox(width: 10),
                Expanded(child: Text('Your dataset is prepared and saved privately on this phone. Export it when you are ready to use a compatible training service.', style: TextStyle(color: Color(0xFFC1D9CC), fontSize: 10.5, height: 1.4))),
              ]),
            ),
            const SizedBox(height: 9),
            SizedBox(height: 48, child: OutlinedButton.icon(
              onPressed: _busy || _recording ? null : _shareDataset,
              icon: const Icon(Icons.ios_share_rounded), label: const Text('EXPORT TRAINING PACKAGE'),
              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFFA0AE), side: const BorderSide(color: Color(0xFF783044)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            )),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFF17131A), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF5B2B3B))),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.cloud_outlined, color: Color(0xFFFF8295), size: 19), SizedBox(width: 8),
                Text('GENUINE RVC MODEL TRAINING', style: TextStyle(color: Color(0xFFFFA0AE), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)),
                Spacer(),
                Text('CPU WORKFLOW', style: TextStyle(color: Color(0xFF78DFA6), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .7)),
              ]),
              SizedBox(height: 9),
              Text('The GitHub Actions workflow runs genuine RVC v2 neural training and builds a matching .pth model plus FAISS .index. It runs on a hosted CPU runner, not on this phone. Export your prepared ZIP first. You must provide a direct HTTPS link to the ZIP when starting the workflow. When the run finishes, download its ZIP artifact within 14 days; it contains the .pth, matching .index and training information. Import the .pth and original .index into Voice Library.', style: TextStyle(color: Color(0xFFBFC0C9), fontSize: 10.5, height: 1.45)),
              SizedBox(height: 8),
              Text('Privacy: this public repository workflow can expose the dataset URL and run details to people with repository access. Do not submit confidential recordings.', style: TextStyle(color: Color(0xFFFFC17D), fontSize: 10, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: ElevatedButton.icon(
            onPressed: _busy || _recording || _datasetPath == null ? null : _openCloudTraining,
            icon: const Icon(Icons.model_training_rounded),
            label: const Text('OPEN GENUINE RVC TRAINING WORKFLOW'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7D2638), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: .35)),
          )),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy || _recording ? null : _showTrainingLimits,
            icon: const Icon(Icons.info_outline_rounded), label: const Text('CHECK ON-DEVICE TRAINING CAPABILITY'),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFB5BAC5), side: const BorderSide(color: Color(0xFF303540)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _busy || _recording ? null : _clear,
            icon: const Icon(Icons.delete_outline_rounded, size: 17), label: const Text('CLEAR VOICE DATASET'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF9299A6), textStyle: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );

  Widget _sectionLabel(String label) => Text(label, style: const TextStyle(color: Color(0xFFFF8295), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.25));
}
