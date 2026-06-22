import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FamilyVoicePage extends StatefulWidget {
  const FamilyVoicePage({super.key});

  @override
  State<FamilyVoicePage> createState() => _FamilyVoicePageState();
}

class _FamilyVoicePageState extends State<FamilyVoicePage> {
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  List<String> _recordings = [];
  StreamSubscription<void>? _playerCompleteSubscription;

  @override
  void initState() {
    super.initState();
    _loadRecordings();
  }

  Future<void> _loadRecordings() async {
    final dir = await getApplicationDocumentsDirectory();
    final voiceDir = Directory('${dir.path}/family_voices');
    if (await voiceDir.exists()) {
      final files = voiceDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.m4a'))
          .map((f) => f.path)
          .toList();
      setState(() => _recordings = files);
    }
  }

  Future<void> _startRecording() async {
    // 检查麦克风权限
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('需要麦克风权限才能录音')),
        );
      }
      return;
    }

    if (await _audioRecorder.hasPermission()) {
      final dir = await getApplicationDocumentsDirectory();
      final voiceDir = Directory('${dir.path}/family_voices');
      if (!await voiceDir.exists()) {
        await voiceDir.create(recursive: true);
      }

      final fileName =
          'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final path = '${voiceDir.path}/$fileName';

      // iOS 使用 AAC，Android 使用 AAC/默认编码器（部分设备 AAC 支持有限）
      final config = Platform.isIOS
          ? const RecordConfig(
              encoder: AudioEncoder.aacLc,
              sampleRate: 44100,
            )
          : const RecordConfig(
              encoder: AudioEncoder.aacLc,
              sampleRate: 44100,
              bitRate: 128000,
            );
      await _audioRecorder.start(config, path: path);

      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    final path = await _audioRecorder.stop();
    if (path != null) {
      setState(() {
        _isRecording = false;
      });
      await _loadRecordings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('录音已保存')),
        );
      }
    }
  }

  Future<void> _playRecording(String path) async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      setState(() => _isPlaying = false);
      return;
    }

    await _audioPlayer.play(DeviceFileSource(path));
    setState(() => _isPlaying = true);

    // 取消之前的监听，避免内存泄漏
    await _playerCompleteSubscription?.cancel();
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    });
  }

  Future<void> _deleteRecording(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
      await _loadRecordings();
    }
  }

  @override
  void dispose() {
    _playerCompleteSubscription?.cancel();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('亲情语音'),
        backgroundColor: Colors.purple.shade50,
      ),
      body: Column(
        children: [
          const SizedBox(height: 40),
          // 录音按钮
          GestureDetector(
            onTap: _isRecording ? _stopRecording : _startRecording,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _isRecording ? Colors.red : Colors.purple,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.red : Colors.purple)
                        .withAlpha(102),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: _isRecording
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('停止',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white)),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.mic, color: Colors.white, size: 40),
                          const SizedBox(height: 4),
                          Text('录音',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isRecording ? '正在录音...' : '点击开始录制亲情语音',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),

          // 录音列表
          Expanded(
            child: _recordings.isEmpty
                ? Center(
                    child: Text('暂无录音',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _recordings.length,
                    itemBuilder: (context, index) {
                      final path = _recordings[index];
                      final fileName = path.split('/').last;
                      final timestamp = fileName
                          .replaceAll('voice_', '')
                          .replaceAll('.m4a', '');
                      final dateStr = _formatTimestamp(timestamp);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.purple.withAlpha(26),
                            child: const Icon(Icons.audiotrack,
                                color: Colors.purple),
                          ),
                          title: Text('亲情语音 $dateStr',
                              style: theme.textTheme.bodyMedium),
                          subtitle: Text(fileName,
                              style: theme.textTheme.bodySmall),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  _isPlaying ? Icons.stop : Icons.play_arrow,
                                  color: Colors.purple,
                                ),
                                onPressed: () => _playRecording(path),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _deleteRecording(path),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(String ts) {
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(int.parse(ts));
      return '${dt.month}月${dt.day}日 ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return ts;
    }
  }
}
