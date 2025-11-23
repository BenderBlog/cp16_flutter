import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cp16_flutter/src/rust/api/cp16.dart';
import 'package:cp16_flutter/src/rust/frb_generated.dart';

Future<void> main() async {
  await RustLib.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CP16 Player',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const Cp16Page(),
    );
  }
}

class Cp16Page extends StatefulWidget {
  const Cp16Page({super.key});

  @override
  State<Cp16Page> createState() => _Cp16PageState();
}

class _Cp16PageState extends State<Cp16Page> {
  final _textController = TextEditingController(text: "测试输出");

  final _startFreqController = TextEditingController(text: '1000');
  final _stepController = TextEditingController(text: '100');
  final List<int> _sampleRateOptions = [
    8000,
    16000,
    32000,
    44100,
    48000,
    96000,
  ];
  int _sampleRate = 44100;
  final _timePerFontController = TextEditingController(text: '1.5');

  bool _isVerticalDisplayOnWaterfall = true;
  bool _isReverse = false;
  bool _isRunning = false;

  @override
  void dispose() {
    _textController.dispose();
    _startFreqController.dispose();
    _stepController.dispose();
    _timePerFontController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _onPlayPressed() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showSnack('请输入要发送/播放的文本', error: true);
      return;
    }

    int? parseInt(String s) => int.tryParse(s.trim());
    double? parseDouble(String s) => double.tryParse(s.trim());

    final startFreq = parseInt(_startFreqController.text);
    if (startFreq == null) {
      _showSnack('起始频率(startFreq)必须是整数', error: true);
      return;
    }

    final step = parseInt(_stepController.text);
    if (step == null) {
      _showSnack('步进(step)必须是整数', error: true);
      return;
    }

    final sampleRate = _sampleRate;

    final timePerFont = parseDouble(_timePerFontController.text);
    if (timePerFont == null) {
      _showSnack('每个字元时间(timePerFont)必须是小数', error: true);
      return;
    }

    setState(() => _isRunning = true);
    try {
      await playCp16(
        text: text,
        startFreq: startFreq,
        step: step,
        sampleRate: sampleRate,
        isVerticalDisplayOnWaterfall: _isVerticalDisplayOnWaterfall,
        timePerFont: timePerFont,
        isReverse: _isReverse,
      );
    } catch (e) {
      _showSnack('播放失败: $e', error: true);
    } finally {
      if (mounted) {
        setState(() => _isRunning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = const SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CP16 播放器'),
        actions: [
          IconButton(
            onPressed: () => showAboutDialog(
              context: context,
              applicationIcon: Icon(Icons.info, size: 72),
              applicationVersion: "v1.0.0 - 正在开发",
              applicationLegalese:
                  "BenderBlog Rodriguez / BI9CKG, 2025-11-23\n"
                  "差暂停功能，询问 Gemini 一个下午到晚上失败了\n"
                  "Listening The Girl from Ipanema while programming",
            ),
            icon: Icon(Icons.info),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Text to play
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: '文本 (text)',
                hintText: '输入要播放/发送的文本',
                border: OutlineInputBorder(),
              ),
              maxLines: null,
              textInputAction: TextInputAction.newline,
            ),
            spacing,

            // startFreq
            TextField(
              controller: _startFreqController,
              decoration: const InputDecoration(
                labelText: '起始频率 (startFreq, Hz)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                signed: false,
                decimal: false,
              ),
            ),
            spacing,

            // step
            TextField(
              controller: _stepController,
              decoration: const InputDecoration(
                labelText: '步进 (step, Hz)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                signed: false,
                decimal: false,
              ),
            ),
            spacing,

            // sampleRate dropdown
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: '采样率 (sampleRate, Hz)',
                border: OutlineInputBorder(),
              ),
              initialValue: _sampleRate,
              items: _sampleRateOptions
                  .map(
                    (rate) => DropdownMenuItem<int>(
                      value: rate,
                      child: Text('$rate'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _sampleRate = value);
                }
              },
            ),
            spacing,

            // timePerFont
            TextField(
              controller: _timePerFontController,
              decoration: const InputDecoration(
                labelText: '每字元时间 (timePerFont, 秒)',
                hintText: '例如: 0.2',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                signed: false,
                decimal: true,
              ),
            ),
            spacing,

            // Switches
            SwitchListTile(
              title: const Text('瀑布图垂直显示 (disableVertical)'),
              value: !_isVerticalDisplayOnWaterfall,
              onChanged: (v) => setState(() {
                _isVerticalDisplayOnWaterfall = !v;
                if (_isVerticalDisplayOnWaterfall) {
                  // vertical enabled -> reverse determined by isNotReverse
                  _isReverse = !_isReverse;
                } else {
                  // vertical disabled -> reverse forced false
                  _isReverse = false;
                }
              }),
            ),
            SwitchListTile(
              title: const Text('非反向播放 (isNotReverse，仅在垂直显示时有效)'),
              value: !_isReverse,
              onChanged: !_isVerticalDisplayOnWaterfall
                  ? null
                  : (v) => setState(() => _isReverse = !v),
            ),
            spacing,

            FilledButton.icon(
              onPressed: _isRunning ? null : _onPlayPressed,
              icon: _isRunning
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isRunning ? '正在播放...' : '播放'),
            ),
          ],
        ),
      ),
    );
  }
}
