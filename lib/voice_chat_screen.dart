import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';

const Color _bg = Color(0xFF090B18);
const Color _purple = Color(0xFF9B6DFF);
const Color _pink = Color(0xFFE58BDB);
const Color _card = Color(0xFF171A2E);

class VoiceChatScreen extends StatefulWidget {
  const VoiceChatScreen({super.key});
  @override
  State<VoiceChatScreen> createState() => _VoiceChatScreenState();
}

class _VoiceChatScreenState extends State<VoiceChatScreen> {
  static const _apiUrl = 'https://aj-ai-backend.lavsharma2910.workers.dev/chat';
  final _speech = SpeechToText();
  final _tts = FlutterTts();
  final _text = TextEditingController();
  bool _available = false, _listening = false, _sending = false, _speaking = false;
  String _locale = 'hi_IN', _answer = '';
  String _status = 'माइक्रोफोन शुरू करने के लिए दबाएँ';
  String? _voiceKey;
  List<Map<String, dynamic>> _voices = [];

  @override
  void initState() { super.initState(); _initialize(); }

  Future<void> _initialize() async {
    try {
      final available = await _speech.initialize(
        options: [SpeechToText.androidNoBluetooth],
        onStatus: (status) {
          if (mounted) setState(() => _listening = status == 'listening');
        },
        onError: (error) {
          if (mounted) setState(() {
            _listening = false;
            _status = 'आवाज़ पहचानने में समस्या: ${error.errorMsg}';
          });
        },
      );
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(_locale);
      await _tts.setSpeechRate(0.48);
      final dynamic result = await _tts.getVoices;
      final voices = <Map<String, dynamic>>[];
      if (result is List) {
        for (final voice in result) {
          if (voice is Map) voices.add(Map<String, dynamic>.from(voice));
        }
      }
      if (!mounted) return;
      setState(() {
        _available = available;
        _voices = voices;
        _status = available ? 'तैयार • हिंदी या English में बोलें'
            : 'इस फ़ोन पर Speech Recognition उपलब्ध नहीं है';
      });
    } catch (error) {
      if (mounted) setState(() => _status = 'Voice शुरू नहीं हो सकी: $error');
    }
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_available) { await _initialize(); if (!_available) return; }
    await _tts.stop();
    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _text.text = result.recognizedWords;
            _text.selection = TextSelection.collapsed(offset: _text.text.length);
          });
        },
        localeId: _locale,
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 3),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
      if (mounted) setState(() {
        _listening = true;
        _status = 'सुन रहा हूँ… बोलना पूरा होने पर रोकें';
      });
    } catch (error) {
      if (mounted) setState(() {
        _listening = false;
        _status = 'माइक्रोफोन शुरू नहीं हुआ: $error';
      });
    }
  }

  Future<void> _askAj() async {
    final message = _text.text.trim();
    if (message.isEmpty || _sending) return;
    if (_listening) await _speech.stop();
    await _tts.stop();
    setState(() { _sending = true; _listening = false; _answer = ''; _status = 'AJ जवाब तैयार कर रही है…'; });
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message, 'history': <Object>[]}),
      ).timeout(const Duration(seconds: 60));
      final data = jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data is Map && data['error'] != null
            ? data['error'].toString() : 'सर्वर त्रुटि: ${response.statusCode}');
      }
      final reply = data is Map ? data['reply']?.toString() ?? '' : '';
      if (reply.trim().isEmpty) throw Exception('AJ से खाली जवाब मिला।');
      if (!mounted) return;
      setState(() { _answer = reply; _status = 'जवाब मिल गया'; });
      await _speakAnswer();
    } catch (error) {
      if (mounted) setState(() => _status = 'जवाब नहीं मिल सका: $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _speakAnswer() async {
    if (_answer.trim().isEmpty) return;
    try {
      await _tts.stop();
      await _tts.setLanguage(_locale);
      final matches = _voices.where(
        (voice) => '${voice['name']}|${voice['locale']}' == _voiceKey,
      );
      if (matches.isNotEmpty) {
        final voice = matches.first.map((k, v) => MapEntry(k.toString(), v.toString()));
        await _tts.setVoice(voice);
      }
      if (mounted) setState(() => _speaking = true);
      await _tts.speak(_answer);
    } catch (error) {
      if (mounted) setState(() => _status = 'आवाज़ चलाने में समस्या: $error');
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _stopAll() async {
    await _speech.stop(); await _tts.stop();
    if (mounted) setState(() { _listening = false; _speaking = false; _status = 'Voice रुक गई'; });
  }

  @override
  void dispose() { _speech.stop(); _tts.stop(); _text.dispose(); super.dispose(); }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint, filled: true, fillColor: const Color(0xFF101326),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );

  Widget _panel(String title, Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withOpacity(0.07))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), child,
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final voiceItems = _voices.map((voice) {
      final name = voice['name']?.toString() ?? 'Device voice';
      final locale = voice['locale']?.toString() ?? '';
      return DropdownMenuItem<String>(value: '$name|$locale',
        child: Text(locale.isEmpty ? name : '$name • $locale', overflow: TextOverflow.ellipsis));
    }).toList();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: const Color(0xFF111326),
        title: const Row(children: [Icon(Icons.auto_awesome_rounded, color: _pink),
          SizedBox(width: 10), Text('AJ Voice Chat')]),
        actions: [IconButton(tooltip: 'आवाज़ बंद करें', onPressed: _stopAll,
          icon: const Icon(Icons.stop_circle_outlined))]),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF17132E), _bg, Color(0xFF101B32)],
          begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(colors: [Color(0xFF38265F), Color(0xFF20274F)]),
              border: Border.all(color: _purple.withOpacity(0.4))),
            child: Column(children: [
              Container(width: 142, height: 142,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [_purple, _pink, Color(0xFF5948C9)]),
                  boxShadow: [BoxShadow(color: _pink.withOpacity(0.28), blurRadius: 30, spreadRadius: 3)]),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 76)),
              const SizedBox(height: 18),
              const Text('AJ से बोलकर बात करें', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 18),
              GestureDetector(onTap: _toggleMic,
                child: Container(width: 76, height: 76,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: _listening ? Colors.redAccent : _pink),
                  child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white, size: 36))),
              const SizedBox(height: 8),
              Text(_listening ? 'सुनना बंद करें' : 'बोलने के लिए दबाएँ',
                style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 18),
          _panel('बातचीत की भाषा', DropdownButtonFormField<String>(
            value: _locale, dropdownColor: _card, decoration: _decoration('भाषा चुनें'),
            items: const [DropdownMenuItem(value: 'hi_IN', child: Text('हिंदी')),
              DropdownMenuItem(value: 'en_IN', child: Text('English (India)'))],
            onChanged: (value) async {
              if (value == null) return;
              await _tts.setLanguage(value);
              if (mounted) setState(() => _locale = value);
            })),
          const SizedBox(height: 14),
          _panel('डिवाइस की उपलब्ध आवाज़', Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              DropdownButtonFormField<String>(
                value: voiceItems.any((item) => item.value == _voiceKey) ? _voiceKey : null,
                dropdownColor: _card, decoration: _decoration('आवाज़ चुनें'),
                items: voiceItems, onChanged: (value) => setState(() => _voiceKey = value)),
              const SizedBox(height: 6),
              const Text('पुरुष/महिला आवाज़ का चुनाव तभी संभव है जब फ़ोन का TTS इंजन अलग आवाज़ें उपलब्ध कराए।',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
            ])),
          const SizedBox(height: 14),
          _panel('आपका संदेश', TextField(controller: _text, minLines: 2, maxLines: 5,
            keyboardType: TextInputType.multiline, decoration: _decoration('बोलकर आए शब्द या संदेश लिखें…'))),
          const SizedBox(height: 14),
          SizedBox(height: 52, child: ElevatedButton.icon(
            onPressed: _sending ? null : _askAj,
            style: ElevatedButton.styleFrom(backgroundColor: _purple, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            icon: _sending ? const SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded),
            label: Text(_sending ? 'जवाब आ रहा है…' : 'AJ से पूछें'))),
          if (_answer.isNotEmpty) ...[
            const SizedBox(height: 18),
            _panel('AJ का जवाब', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SelectableText(_answer, style: const TextStyle(fontSize: 15, height: 1.5)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                OutlinedButton.icon(onPressed: _speaking ? _stopAll : _speakAnswer,
                  icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up),
                  label: Text(_speaking ? 'रोकें' : 'जवाब सुनें')),
                OutlinedButton.icon(onPressed: () {
                  _text.clear();
                  setState(() { _answer = ''; _status = 'नया सवाल पूछने के लिए तैयार'; });
                }, icon: const Icon(Icons.refresh_rounded), label: const Text('नया सवाल')),
              ]),
            ])),
          ],
        ])),
      ),
    );
  }
}
