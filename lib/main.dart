
import 'dart:async';
import 'package:aj_ai/pending_chat_message.dart';
import 'package:aj_ai/chat_context.dart';
import 'package:aj_ai/request_diagnostics.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';




void main() {
  runApp(const AJAIApp());
}

const Color bg = Color(0xFF090B18);
const Color purple = Color(0xFF9B6DFF);
const Color pink = Color(0xFFE58BDB);
const Color card = Color(0xFF171A2E);
const Color muted = Color(0xFF9DA3BD);

class AJAIApp extends StatelessWidget {
  const AJAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AJ AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String assistantName = 'AJ AI';
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadAssistantName();
  }

  Future<void> _loadAssistantName() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('aj_assistant_display_name');
    if (mounted && saved != null && saved.trim().isNotEmpty) {
      setState(() => assistantName = saved.trim());
    }
  }

  Future<void> _saveAssistantName(String value) async {
    final clean = value.trim().isEmpty ? 'AJ AI' : value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aj_assistant_display_name', clean);
    if (mounted) setState(() => assistantName = clean);
  }

  void _openChat() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen()));
  }

  void _openSettings() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => AssistantSettingsScreen(
        currentName: assistantName,
        onSaveName: _saveAssistantName,
      ),
    ));
  }

  void _openFeedback() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()));
  }

  Future<void> _confirmExit() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF151B35),
        title: const Text('ऐप से बाहर निकलें?'),
        content: const Text(
          'इस बिल्ड में अलग अकाउंट लॉगिन/लॉगआउट सिस्टम उपलब्ध नहीं है। '
          'अभी आप ऐप बंद कर सकते हैं; आपकी सेव की गई चैट हिस्ट्री नहीं मिटेगी।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('रद्द करें'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ऐप बंद करें'),
          ),
        ],
      ),
    );
    if (exit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B1B),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _AjBrandMark(),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AJ SOFTWARE LABS', style: TextStyle(
                          color: Color(0xFF8DA9D9), fontSize: 10,
                          letterSpacing: 2, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('Build. Innovate. Automate.', style: TextStyle(
                          color: Color(0xFFB9C9E8), fontSize: 11)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: _openSettings,
                    icon: const Icon(Icons.tune_rounded, color: Color(0xFFB7DFFF)),
                  ),
                ],
              ),
              const SizedBox(height: 27),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E2840),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0xFF27C8FF).withOpacity(.45)),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.circle, size: 7, color: Color(0xFF57E6B1)),
                        SizedBox(width: 8),
                        Text('PERSONAL AI COMPANION', style: TextStyle(
                          color: Color(0xFFBCEEFF), fontSize: 9,
                          letterSpacing: 1.4, fontWeight: FontWeight.bold)),
                      ]),
                    ),
                    const SizedBox(height: 23),
                    const _HolographicAjCore(size: 174),
                    const SizedBox(height: 17),
                    Text(assistantName, style: const TextStyle(
                      fontSize: 29, fontWeight: FontWeight.w800,
                      letterSpacing: 2, color: Color(0xFFEAF7FF))),
                    const SizedBox(height: 6),
                    const Text('आपका AI साथी', style: TextStyle(
                      color: Color(0xFF9DB9DF), fontSize: 14)),
                    const SizedBox(height: 19),
                    const Text('नमस्ते! मैं AJ हूँ', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                        color: Color(0xFFF1F6FF))),
                    const SizedBox(height: 7),
                    const Text('आज आप क्या करना चाहेंगे?',
                      style: TextStyle(color: Color(0xFF9FB2D4), fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              _SectionHeading(title: 'शुरू करें', subtitle: 'अपने AI साथी से सीधे बातचीत करें'),
              const SizedBox(height: 13),
              _NeonActionCard(
                icon: Icons.forum_rounded,
                title: 'AI Chat',
                subtitle: 'हिंदी या English में बातचीत शुरू करें',
                accent: const Color(0xFF28C8FF),
                onTap: _openChat,
              ),
              const SizedBox(height: 12),
              const _FeatureStatusCard(
                icon: Icons.graphic_eq_rounded,
                title: 'Voice Assistant',
                subtitle: 'Voice सुविधा अभी इस build में चालू नहीं है',
                accent: Color(0xFFAA8BFF),
              ),
              const SizedBox(height: 25),
              _SectionHeading(title: 'AI Hub', subtitle: 'आगे आने वाले मॉड्यूल — स्थिति साफ़ दिखाई गई है'),
              const SizedBox(height: 13),
              const GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisSpacing: 11,
                mainAxisSpacing: 11,
                childAspectRatio: 1.42,
                children: [
                  _FeatureStatusCard(icon: Icons.travel_explore_rounded,
                    title: 'Web Research', subtitle: 'अभी सक्रिय नहीं', accent: Color(0xFF32D6D0)),
                  _FeatureStatusCard(icon: Icons.code_rounded,
                    title: 'Code Studio', subtitle: 'अभी सक्रिय नहीं', accent: Color(0xFF9A8BFF)),
                  _FeatureStatusCard(icon: Icons.folder_open_rounded,
                    title: 'File Assistant', subtitle: 'अभी सक्रिय नहीं', accent: Color(0xFFFFB86B)),
                  _FeatureStatusCard(icon: Icons.psychology_alt_rounded,
                    title: 'Memory Hub', subtitle: 'अभी सक्रिय नहीं', accent: Color(0xFFFF7DB8)),
                ],
              ),
              const SizedBox(height: 23),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF101A32),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF315A88).withOpacity(.6)),
                ),
                child: const Row(children: [
                  Icon(Icons.shield_moon_outlined, color: Color(0xFF63D9FF), size: 25),
                  SizedBox(width: 12),
                  Expanded(child: Text(
                    'सुरक्षा और पारदर्शिता: जो सुविधा अभी तैयार नहीं है, उसे सक्रिय बताकर नहीं दिखाया जाएगा।',
                    style: TextStyle(color: Color(0xFFB8CBE7), fontSize: 11, height: 1.45))),
                ]),
              ),
              const SizedBox(height: 22),
              const Center(child: Text('MADE IN INDIA  🇮🇳',
                style: TextStyle(color: Color(0xFF6DCFFF), fontSize: 10,
                  letterSpacing: 2, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0B1227),
          border: Border(top: BorderSide(color: Color(0xFF1B3B60))),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomNavItem(icon: Icons.home_rounded, label: 'Home',
                  selected: selectedTab == 0, onTap: () => setState(() => selectedTab = 0)),
                _BottomNavItem(icon: Icons.logout_rounded, label: 'Logout',
                  selected: false, onTap: _confirmExit),
                _BottomNavItem(icon: Icons.settings_rounded, label: 'Settings',
                  selected: false, onTap: _openSettings),
                _BottomNavItem(icon: Icons.feedback_outlined, label: 'Feedback',
                  selected: false, onTap: _openFeedback),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AjBrandMark extends StatelessWidget {
  const _AjBrandMark();
  @override
  Widget build(BuildContext context) => Container(
    width: 43, height: 43,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      gradient: const LinearGradient(colors: [Color(0xFF24CFFF), Color(0xFF765BFF)]),
      boxShadow: [BoxShadow(color: const Color(0xFF24CFFF).withOpacity(.22), blurRadius: 17)],
    ),
    child: const Icon(Icons.all_inclusive_rounded, color: Colors.white, size: 28),
  );
}

class _HolographicAjCore extends StatelessWidget {
  final double size;
  const _HolographicAjCore({required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size, height: size,
    child: Stack(alignment: Alignment.center, children: [
      Container(width: size, height: size, decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF28D6FF).withOpacity(.7), width: 1.4),
        boxShadow: [BoxShadow(color: const Color(0xFF287BFF).withOpacity(.35), blurRadius: 35, spreadRadius: 5)],
      )),
      Transform.rotate(angle: .55, child: Container(width: size*.86, height: size*.43,
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFF9C72FF), width: 2),
          borderRadius: BorderRadius.circular(100)))),
      Transform.rotate(angle: -.55, child: Container(width: size*.86, height: size*.43,
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFF35E1FF).withOpacity(.9), width: 1.5),
          borderRadius: BorderRadius.circular(100)))),
      Container(width: size*.55, height: size*.55, decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(colors: [Color(0xFFD7FBFF), Color(0xFF328BFF), Color(0xFF29145D)]),
        boxShadow: [BoxShadow(color: const Color(0xFF36D8FF).withOpacity(.65), blurRadius: 25)],
      )),
      Icon(Icons.all_inclusive_rounded, color: Colors.white, size: size*.43),
      Positioned(top: size*.15, right: size*.19,
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16)),
    ]),
  );
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionHeading({required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFEAF3FF))),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF8FA8CE))),
  ]);
}

class _NeonActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  const _NeonActionCard({required this.icon, required this.title, required this.subtitle,
    required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF101C35),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18), onTap: onTap,
      child: Container(padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withOpacity(.55)),
          boxShadow: [BoxShadow(color: accent.withOpacity(.08), blurRadius: 20)]),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(
            color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: accent, size: 26)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF9CB2D4))),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, color: accent, size: 16),
        ]),
      ),
    ),
  );
}

class _FeatureStatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  const _FeatureStatusCard({required this.icon, required this.title,
    required this.subtitle, required this.accent});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFF10182E),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withOpacity(.28))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: accent, size: 23),
      const Spacer(),
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 9, color: Color(0xFF91A5C5))),
    ]),
  );
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _BottomNavItem({required this.icon, required this.label,
    required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(13),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: selected ? const Color(0xFF39D8FF) : const Color(0xFF8498B8), size: 21),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600,
          color: selected ? const Color(0xFF8DEBFF) : const Color(0xFF8498B8))),
      ]),
    ),
  );
}

class AssistantSettingsScreen extends StatefulWidget {
  final String currentName;
  final Future<void> Function(String) onSaveName;
  const AssistantSettingsScreen({super.key, required this.currentName, required this.onSaveName});
  @override
  State<AssistantSettingsScreen> createState() => _AssistantSettingsScreenState();
}

class _AssistantSettingsScreenState extends State<AssistantSettingsScreen> {
  late final TextEditingController _nameController;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSaveName(_nameController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('नाम सेव हो गया।')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('सेव नहीं हो पाया। कृपया दोबारा कोशिश करें।')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D1E),
    appBar: AppBar(title: const Text('Settings'), backgroundColor: const Color(0xFF0C1730)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Assistant Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('यह नाम Home स्क्रीन पर दिखाई देगा और इसी डिवाइस में सेव रहेगा।',
        style: TextStyle(color: Color(0xFF9CB2D4), fontSize: 12)),
      const SizedBox(height: 16),
      TextField(controller: _nameController, maxLength: 24,
        decoration: const InputDecoration(labelText: 'Assistant का नाम', hintText: 'AJ AI',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.edit_rounded))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _saving ? null : _save,
        icon: const Icon(Icons.save_rounded),
        label: Text(_saving ? 'सेव हो रहा है…' : 'नाम सेव करें')),
      const SizedBox(height: 25),
      const ListTile(leading: Icon(Icons.lock_outline, color: Color(0xFF48D9FF)),
        title: Text('Privacy & Security'), subtitle: Text('इस स्क्रीन पर कोई API key या password नहीं मांगा जाता।')),
      const ListTile(leading: Icon(Icons.info_outline, color: Color(0xFF48D9FF)),
        title: Text('Build status'), subtitle: Text('यह development build है; सभी AI Hub modules अभी सक्रिय नहीं हैं।')),
    ]),
  );
}

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  bool _sharing = false;
  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
  Future<void> _shareFeedback() async {
    final message = _feedbackController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पहले अपना सुझाव लिखें।')));
      return;
    }
    setState(() => _sharing = true);
    try {
      await Share.share('AJ AI Feedback:\n$message');
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback share नहीं हो पाया।')));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D1E),
    appBar: AppBar(title: const Text('Feedback'), backgroundColor: const Color(0xFF0C1730)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('आपका सुझाव AJ AI को बेहतर बनाने में मदद करेगा।',
        style: TextStyle(fontSize: 16, color: Color(0xFFDDEBFF))),
      const SizedBox(height: 14),
      TextField(controller: _feedbackController, minLines: 5, maxLines: 9,
        maxLength: 3000, decoration: const InputDecoration(
          hintText: 'यहाँ अपनी समस्या या सुझाव लिखें…', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _sharing ? null : _shareFeedback,
        icon: const Icon(Icons.share_rounded),
        label: Text(_sharing ? 'खुल रहा है…' : 'Share Feedback')),
      const SizedBox(height: 8),
      const Text('नोट: Feedback अभी ईमेल/मैसेज ऐप के जरिए आप स्वयं भेजेंगे; ऐप इसे किसी सर्वर पर जमा नहीं करता।',
        style: TextStyle(color: Color(0xFF91A5C5), fontSize: 11, height: 1.4)),
    ]),
  );
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Ink(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 29, color: Colors.white),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFE9DDF8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SmallFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SmallFeature({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.07),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: pink, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  static const apiUrl =
      'https://aj-ai-backend.lavsharma2910.workers.dev/chat';
  static const chatStateKey = 'aj_ai_chat_state_v2';
  static const historyKey = 'aj_ai_chat_history_v1';
  static const queueKey = 'aj_ai_pending_queue_v1';
  static const conversationsKey = 'aj_ai_conversations_v1';
  static const activeConversationKey = 'aj_ai_active_conversation_v1';

  String conversationId = DateTime.now().microsecondsSinceEpoch.toString();
  String conversationTitle = 'नई बातचीत';
  bool isSavedConversation = false;
  bool selectionMode = false;
  final Set<int> selectedMessages = <int>{};

  bool isLoading = false;
  bool historyLoaded = false;
  bool queueProcessing = false;
  bool sendSaving = false;
  bool restoreFailed = false;

  final List<PendingChatMessage> pendingQueue = [];
  final List<Map<String, String>> messages = [];

  List<Map<String, String>> buildChatContext() {
    return buildReliableChatContext(
      messages: messages,
      pendingQueue: pendingQueue,
    );
  }

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  bool queueRestoreSafe = true;

  Future<void> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedV2 = prefs.getString(chatStateKey);

      if (savedV2 != null) {
        final decoded = jsonDecode(savedV2);
        if (decoded is! Map ||
            decoded['messages'] is! List ||
            decoded['pendingQueue'] is! List) {
          throw const FormatException('Invalid AJ chat state v2');
        }

        for (final item in decoded['messages']) {
          if (item is! Map ||
              item['type'] is! String ||
              item['text'] is! String) {
            throw const FormatException('Invalid saved message');
          }
          messages.add({
            'type': item['type'] as String,
            'text': item['text'] as String,
            if (item['requestId'] is String)
              'requestId': item['requestId'] as String,
          });
        }

        final ids = <String>{};
        for (final item in decoded['pendingQueue']) {
          final queued = PendingChatMessage.fromJson(item);
          if (!ids.add(queued.id)) {
            throw const FormatException('Duplicate queued request ID');
          }
          pendingQueue.add(queued);
        }
      } else {
        // One-time migration from the two legacy keys.
        final savedHistory = prefs.getString(historyKey);
        final savedQueue = prefs.getString(queueKey);

        if (savedHistory != null) {
          final decoded = jsonDecode(savedHistory);
          if (decoded is! List) {
            throw const FormatException('Invalid legacy chat history');
          }
          for (final item in decoded) {
            if (item is! Map ||
                item['type'] == null ||
                item['text'] == null) {
              throw const FormatException('Invalid legacy message');
            }
            messages.add({
              'type': item['type'].toString(),
              'text': item['text'].toString(),
              if (item['requestId'] is String)
                'requestId': item['requestId'].toString(),
            });
          }
        }

        if (savedQueue != null) {
          final decoded = jsonDecode(savedQueue);
          if (decoded is! List) {
            throw const FormatException('Invalid legacy pending queue');
          }
          final ids = <String>{};
          for (final item in decoded) {
            if (item is String && item.trim().isEmpty) continue;
            var queued = PendingChatMessage.fromJson(item);
            if (!ids.add(queued.id)) {
              queued = PendingChatMessage(
                id: createRequestId(),
                text: queued.text,
                createdAt: queued.createdAt,
                retryCount: queued.retryCount,
              );
              ids.add(queued.id);
            }
            pendingQueue.add(queued);
          }
        }
      }
    } catch (e) {
      queueRestoreSafe = false;
      restoreFailed = true;
      debugPrint('Chat restore error; storage left untouched: $e');
      if (mounted) {
        setState(() => historyLoaded = true);
      }
      return;
    }

    if (!queueRestoreSafe) return;

    if (messages.isEmpty) {
      messages.add({
        'type': 'aj',
        'text': 'नमस्ते! 😊 मैं AJ हूँ। अब आप मुझसे सीधे AI चैट कर सकते हैं।',
      });
    }

    // A request left in "processing" means the app closed mid-flight.
    // Re-queue it with the same stable request ID after restoring state.
    for (var i = 0; i < pendingQueue.length; i++) {
      if (pendingQueue[i].status == 'processing') {
        pendingQueue[i] = pendingQueue[i].copyWith(status: 'pending');
      }
    }

    // Persist migration/initial state before any network processing.
    if (!await saveChatState()) {
      queueRestoreSafe = false;
      restoreFailed = true;
      debugPrint('Chat state initialization could not be saved.');
      if (mounted) {
        setState(() => historyLoaded = true);
      }
      return;
    }

    if (!mounted) return;
    setState(() => historyLoaded = true);
    scrollToBottom();

    if (queueRestoreSafe && pendingQueue.isNotEmpty) {
      processQueue();
    }
  }

  Future<void> retryHistoryRestore() async {
    if (!mounted || !restoreFailed || queueProcessing || sendSaving) return;

    setState(() {
      messages.clear();
      pendingQueue.clear();
      historyLoaded = false;
      restoreFailed = false;
      queueRestoreSafe = true;
    });

    await loadHistory();
  }

  Future<bool> saveChatState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAt = DateTime.now().toUtc().toIso8601String();
      final state = {
        'version': 3,
        'conversationId': conversationId,
        'title': conversationTitle,
        'isSaved': isSavedConversation,
        'messages': messages,
        'pendingQueue': pendingQueue.map((item) => item.toJson()).toList(),
        'savedAt': savedAt,
      };
      final encoded = jsonEncode(state);
      final conversations = <Map<String, dynamic>>[];
      final raw = prefs.getString(conversationsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map && entry['id'] is String &&
                entry['id'] != conversationId) {
              conversations.add(Map<String, dynamic>.from(entry));
            }
          }
        }
      }
      conversations.insert(0, {
        'id': conversationId,
        'title': conversationTitle,
        'isSaved': isSavedConversation,
        'savedAt': savedAt,
        'messageCount': messages.length,
        'state': state,
      });
      // Keep a bounded local history to prevent unbounded preference growth.
      final bounded = conversations.take(50).toList();
      final historySaved = await prefs.setString(
        conversationsKey, jsonEncode(bounded));
      if (!historySaved) return false;
      final activeSaved = await prefs.setString(chatStateKey, encoded);
      if (!activeSaved) return false;
      return await prefs.setString(activeConversationKey, conversationId);
    } catch (e) {
      debugPrint('Chat state save error: $e');
      return false;
    }
  }

  String _transcript(Iterable<Map<String, String>> items) =>
      items.map((item) {
        final who = item['type'] == 'user' ? 'आप' : 'AJ AI';
        return '$who:\n${item['text'] ?? ''}';
      }).join('\n\n--------------------\n\n');

  Future<void> shareText(String text) async {
    if (text.trim().isEmpty) return;
    await Share.share(text, subject: 'AJ AI Chat');
  }

  Future<void> saveConversation() async {
    final old = isSavedConversation;
    setState(() => isSavedConversation = true);
    if (!await saveChatState()) {
      if (mounted) setState(() => isSavedConversation = old);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Save नहीं हो पाया; दोबारा प्रयास करें।')));
      return;
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('बातचीत Saved History में सुरक्षित है।')));
  }

  Future<void> newChat() async {
    if (!historyLoaded || restoreFailed || sendSaving ||
        queueProcessing || pendingQueue.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('पहले pending messages पूरे होने दें।')));
      return;
    }
    if (messages.length <= 1 && messages.isNotEmpty && messages[0]['type'] == 'aj') return;
    final ok = await saveChatState();
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('पुरानी चैट सेव नहीं हुई; नई चैट नहीं खोली।')));
      return;
    }
    setState(() {
      conversationId = DateTime.now().microsecondsSinceEpoch.toString();
      conversationTitle = 'नई बातचीत';
      isSavedConversation = false;
      messages
        ..clear()
        ..add({'type': 'aj', 'text': 'नमस्ते! 😊 मैं AJ हूँ। नई बातचीत शुरू करें।'});
      selectedMessages.clear();
      selectionMode = false;
    });
    if (!await saveChatState() && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('नई चैट सेव नहीं हो सकी।')));
    }
    scrollToBottom();
  }

  Future<void> openHistory() async {
    if (!historyLoaded || sendSaving || queueProcessing || pendingQueue.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('History खोलने से पहले pending messages पूरे करें।')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(conversationsKey);
    final entries = <Map<String, dynamic>>[];
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map && item['state'] is Map) {
              entries.add(Map<String, dynamic>.from(item));
            }
          }
        }
      } catch (e) {
        debugPrint('History read error: $e');
      }
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * .7,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chat History', style: TextStyle(
                  fontSize: 19, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: entries.isEmpty
                  ? const Center(child: Text('अभी कोई पुरानी चैट नहीं है।'))
                  : ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final savedState = Map<String, dynamic>.from(entry['state'] as Map);
                        final title = (entry['title'] ?? 'बातचीत').toString();
                        final date = (entry['savedAt'] ?? '').toString();
                        return ListTile(
                          leading: Icon(
                            entry['isSaved'] == true ? Icons.bookmark : Icons.chat_bubble_outline,
                            color: pink),
                          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('$date • ${entry['messageCount'] ?? 0} messages',
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () async {
                            Navigator.pop(sheetContext);
                            await _restoreConversation(savedState);
                          },
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _restoreConversation(Map<String, dynamic> state) async {
    if (!await saveChatState()) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('वर्तमान चैट सेव नहीं हुई; History नहीं बदली।')));
      return;
    }
    try {
      final restoredMessages = <Map<String, String>>[];
      final restoredQueue = <PendingChatMessage>[];
      for (final item in (state['messages'] as List? ?? [])) {
        if (item is Map && item['type'] is String && item['text'] is String) {
          restoredMessages.add({
            'type': item['type'],
            'text': item['text'],
            if (item['requestId'] is String)
              'requestId': item['requestId'] as String,
          });
        }
      }
      for (final item in (state['pendingQueue'] as List? ?? [])) {
        restoredQueue.add(PendingChatMessage.fromJson(item));
      }
      setState(() {
        conversationId = (state['conversationId'] ?? DateTime.now().microsecondsSinceEpoch.toString()).toString();
        conversationTitle = (state['title'] ?? 'बातचीत').toString();
        isSavedConversation = state['isSaved'] == true;
        messages
          ..clear()
          ..addAll(restoredMessages);
        pendingQueue
          ..clear()
          ..addAll(restoredQueue);
        selectionMode = false;
        selectedMessages.clear();
      });
      if (!await saveChatState()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('चैट लोड हुई, लेकिन सेविंग की पुष्टि नहीं हुई।')));
      } else if (pendingQueue.isNotEmpty) {
        processQueue();
      }
      scrollToBottom();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('History restore नहीं हुई: $e')));
    }
  }

  Future<void> deleteConversation() async {
    if (pendingQueue.isNotEmpty || queueProcessing || sendSaving) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: card,
        title: const Text('Delete conversation?'),
        content: const Text('यह बातचीत History से स्थायी रूप से हट जाएगी।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('रद्द करें')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(conversationsKey);
    final entries = raw == null ? <dynamic>[] : (jsonDecode(raw) as List);
    final filtered = entries.where((e) => e is! Map || e['id'] != conversationId).toList();
    if (!await prefs.setString(conversationsKey, jsonEncode(filtered))) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delete सेव नहीं हुआ।')));
      return;
    }
    setState(() {
      conversationId = DateTime.now().microsecondsSinceEpoch.toString();
      conversationTitle = 'नई बातचीत';
      isSavedConversation = false;
      messages
        ..clear()
        ..add({'type': 'aj', 'text': 'नमस्ते! 😊 मैं AJ हूँ।'});
      selectedMessages.clear();
      selectionMode = false;
    });
    await saveChatState();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('बातचीत Delete कर दी गई।')));
  }

  void toggleMessageSelection(int index) {
    setState(() {
      selectionMode = true;
      if (!selectedMessages.add(index)) selectedMessages.remove(index);
      if (selectedMessages.isEmpty) selectionMode = false;
    });
  }

  Future<void> performSelectedAction(String action) async {
    final indexes = selectedMessages.toList()..sort();
    final selected = indexes.where((i) => i >= 0 && i < messages.length)
        .map((i) => Map<String, String>.from(messages[i])).toList();
    if (selected.isEmpty) return;
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: _transcript(selected)));
    } else if (action == 'share') {
      await shareText(_transcript(selected));
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: card,
          title: const Text('Delete selected messages?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('रद्द करें')),
            TextButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete')),
          ],
        ),
      );
      if (confirm != true) return;
      final old = List<Map<String, String>>.from(messages);
      for (final i in indexes.reversed) {
        if (i >= 0 && i < messages.length) messages.removeAt(i);
      }
      if (!await saveChatState()) {
        setState(() => messages
          ..clear()
          ..addAll(old));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delete सेव नहीं हुआ; messages वापस रखे गए।')));
        return;
      }
    }
    if (mounted) setState(() {
      selectedMessages.clear();
      selectionMode = false;
    });
  }

  void _insertAssistantMessageForRequest(String requestId, String text) {
    insertAssistantReply(
      messages,
      requestId: requestId,
      text: text,
    );
  }

  Future<void> processQueue() async {
    if (!queueRestoreSafe || !historyLoaded || queueProcessing || !mounted) {
      return;
    }

    queueProcessing = true;
    try {
      while (mounted && pendingQueue.isNotEmpty) {
        final queuedMessage = pendingQueue.first;
        setState(() => isLoading = true);
        scrollToBottom();

        var persistenceFailed = false;
        final requestMetric = ChatRequestMetric();
        try {
          final response = await http.post(
            Uri.parse(apiUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': queuedMessage.text,
              'requestId': queuedMessage.id,
              'history': buildChatContext(),
            }),
          ).timeout(const Duration(seconds: 60));
          requestMetric.stop();
          requestMetric.responseReceived(response.statusCode);

          final data = jsonDecode(response.body);
          if (response.statusCode != 200) {
            requestMetric.markFailure();
            throw Exception(
              data is Map
                  ? (data['error'] ?? data['detail'] ??
                      'Server error ${response.statusCode}').toString()
                  : 'Server error ${response.statusCode}',
            );
          }

          final answer = data is Map ? data['reply'] : null;
          if (answer == null || answer.toString().trim().isEmpty) {
            requestMetric.markFailure();
            throw Exception('AI से खाली जवाब मिला।');
          }
          requestMetric.markSuccess();
          if (!mounted) break;

          // Commit reply and queue removal together in the same state record.
          final oldMessages = List<Map<String, String>>.from(messages);
          final oldQueue = List<PendingChatMessage>.from(pendingQueue);

          setState(() {
            pendingQueue.removeWhere((item) => item.id == queuedMessage.id);
            _insertAssistantMessageForRequest(
              queuedMessage.id,
              answer.toString(),
            );
          });

          if (!await saveChatState()) {
            if (!mounted) break;
            setState(() {
              messages
                ..clear()
                ..addAll(oldMessages);
              pendingQueue
                ..clear()
                ..addAll(oldQueue);
            });
            persistenceFailed = true;
            break;
          }
        } catch (e) {
          requestMetric.stop();
          requestMetric.markFailure();
          if (!mounted) break;
          if (persistenceFailed) break;
          setState(() {
            upsertRequestFailureNotice(
              messages,
              requestId: queuedMessage.id,
              text: 'संदेश नहीं भेजा जा सका। Queue सुरक्षित है। Retry करें।\n\n$e',
            );
          });
          await saveChatState();
          break;
        } finally {
          if (kDebugMode) debugPrint(requestMetric.diagnosticLine());
          if (mounted) {
            setState(() => isLoading = false);
            scrollToBottom();
          }
        }
      }
    } finally {
      queueProcessing = false;
      if (mounted) setState(() => isLoading = false);
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> copyMessage(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message copied'),
        duration: Duration(seconds: 1),
      ),
    );
  }


  Future<void> copyConversation() async {
    if (!historyLoaded || messages.isEmpty) return;
    final snapshot = List<Map<String, String>>.from(messages);
    final transcript = _transcript(snapshot);
    if (transcript.trim().isEmpty) return;
    try {
      await Clipboard.setData(ClipboardData(text: transcript));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('पूरी बातचीत कॉपी हुई • ${snapshot.length} संदेश')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कॉपी नहीं हो पाई। फिर से प्रयास करें।')),
      );
      debugPrint('Copy all failed: $error');
    }
  }

  Future<void> shareConversation() async {
    if (!historyLoaded || messages.isEmpty) return;
    final snapshot = List<Map<String, String>>.from(messages);
    final transcript = _transcript(snapshot);
    if (transcript.trim().isEmpty) return;
    try {
      await shareText(transcript);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('पूरी बातचीत शेयर नहीं हो पाई।')),
      );
      debugPrint('Share all failed: $error');
    }
  }

  Future<void> showConversation() async {
    if (!mounted) return;

    final transcript = _transcript(List<Map<String, String>>.from(messages));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: card,
        title: const Text('पूरी बातचीत'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(transcript),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: transcript));
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Copy All'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('बंद करें'),
          ),
        ],
      ),
    );
  }

  Future<void> clearChat() async {
    if (!mounted ||
        !historyLoaded ||
        restoreFailed ||
        sendSaving ||
        pendingQueue.isNotEmpty ||
        queueProcessing) {
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        title: const Text('Clear Chat?'),
        content: const Text('क्या आप पूरी Chat History मिटाना चाहते हैं?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('रद्द करें'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('मिटाएँ'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final oldMessages = List<Map<String, String>>.from(messages);
    setState(() {
      messages
        ..clear()
        ..add({
          'type': 'aj',
          'text': 'नमस्ते! 😊 मैं AJ हूँ। अब आप मुझसे सीधे AI चैट कर सकते हैं।',
        });
    });

    if (!await saveChatState()) {
      if (!mounted) return;
      setState(() {
        messages
          ..clear()
          ..addAll(oldMessages);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chat save नहीं हुई; पुरानी History सुरक्षित रखी गई।')),
        );
      }
      return;
    }
    scrollToBottom();
  }

  Future<void> send() async {
    if (!historyLoaded || !queueRestoreSafe || sendSaving || !mounted) {
      return;
    }

    final value = controller.text.trim();
    if (value.isEmpty) return;

    final oldMessages = List<Map<String, String>>.from(messages);
    final oldQueue = List<PendingChatMessage>.from(pendingQueue);

    final requestId = createRequestId();
    sendSaving = true;
    setState(() {
      messages.add({
        'type': 'user',
        'text': value,
        'requestId': requestId,
      });
      pendingQueue.add(PendingChatMessage(
        id: requestId,
        text: value,
        createdAt: DateTime.now().toUtc(),
      ));
    });
    controller.clear();
    scrollToBottom();

    var saved = false;
    try {
      saved = await saveChatState();
    } catch (e) {
      debugPrint('Send persistence error: $e');
    }

    if (!mounted) return;

    if (!saved) {
      setState(() {
        messages
          ..clear()
          ..addAll(oldMessages);
        pendingQueue
          ..clear()
          ..addAll(oldQueue);
      });
      controller.text = value;
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('संदेश सेव नहीं हुआ। टेक्स्ट वापस रखा गया है।'),
        ),
      );
    }

    if (!mounted) return;
    setState(() => sendSaving = false);

    if (saved) {
      processQueue();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF111326),
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFF6746AE),
              child: Icon(Icons.all_inclusive_rounded, color: Color(0xFFE6F5FF)),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AJ AI', style: TextStyle(fontSize: 17)),
                Text('AI Assistant • Online',
                    style: TextStyle(fontSize: 10, color: muted)),
              ],
            ),
          ],
        ),
        actions: selectionMode
          ? [
              IconButton(tooltip: 'Copy selected', onPressed: () => performSelectedAction('copy'), icon: const Icon(Icons.copy)),
              IconButton(tooltip: 'Share selected', onPressed: () => performSelectedAction('share'), icon: const Icon(Icons.share)),
              IconButton(tooltip: 'Delete selected', onPressed: () => performSelectedAction('delete'), icon: const Icon(Icons.delete_outline)),
              IconButton(tooltip: 'Cancel selection', onPressed: () => setState(() { selectionMode = false; selectedMessages.clear(); }), icon: const Icon(Icons.close)),
            ]
          : [
              IconButton(tooltip: 'New Chat', onPressed: newChat, icon: const Icon(Icons.add_comment_outlined)),
              IconButton(tooltip: 'History', onPressed: openHistory, icon: const Icon(Icons.history)),
              IconButton(tooltip: 'Save', onPressed: saveConversation, icon: Icon(isSavedConversation ? Icons.bookmark : Icons.bookmark_border)),
              IconButton(tooltip: 'Share all chat', onPressed: shareConversation, icon: const Icon(Icons.share)),
              IconButton(tooltip: 'Select', onPressed: () => setState(() => selectionMode = true), icon: const Icon(Icons.checklist)),
              PopupMenuButton<String>(
                tooltip: 'More chat options',
                onSelected: (value) {
                  if (value == 'copy_all') copyConversation();
                  if (value == 'share_all') shareConversation();
                  if (value == 'view_all') showConversation();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'copy_all', child: ListTile(dense: true, leading: Icon(Icons.copy_all_rounded), title: Text('Copy All'), contentPadding: EdgeInsets.zero)),
                  PopupMenuItem(value: 'share_all', child: ListTile(dense: true, leading: Icon(Icons.ios_share_rounded), title: Text('Share All'), contentPadding: EdgeInsets.zero)),
                  PopupMenuItem(value: 'view_all', child: ListTile(dense: true, leading: Icon(Icons.article_outlined), title: Text('पूरी बातचीत देखें'), contentPadding: EdgeInsets.zero)),
                ],
                icon: const Icon(Icons.more_vert_rounded),
              ),
              IconButton(tooltip: 'Delete', onPressed: deleteConversation, icon: const Icon(Icons.delete_outline)),
            ],
      ),
      body: Column(
        children: [
          Expanded(
            child: restoreFailed
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: Colors.orange, size: 42),
                          const SizedBox(height: 12),
                          const Text(
                            'Chat History restore नहीं हो सकी। आपका पुराना डेटा सुरक्षित रखा गया है।',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: retryHistoryRestore,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry Restore'),
                          ),
                        ],
                      ),
                    ),
                  )
                : !historyLoaded
                    ? const Center(child: CircularProgressIndicator(color: pink))
                    : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (isLoading && index == messages.length) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: pink,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('AJ जवाब लिख रही है...  •  बाकी: ${pendingQueue.length}'),
                            ],
                          ),
                        );
                      }

                      final item = messages[index];
                      final isUser = item['type'] == 'user';
                      final messageText = item['text'] ?? '';
                      final isSelected = selectedMessages.contains(index);

                      return GestureDetector(
                        onLongPress: () => toggleMessageSelection(index),
                        child: Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 13),
                          padding: const EdgeInsets.all(10),
                          constraints: const BoxConstraints(maxWidth: 310),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF6344A5)
                                : card,
                            border: isSelected ? Border.all(color: pink, width: 2) : null,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(19),
                              topRight: const Radius.circular(19),
                              bottomLeft: Radius.circular(isUser ? 19 : 4),
                              bottomRight: Radius.circular(isUser ? 4 : 19),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SelectableText(
                                messageText,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                              if (selectionMode)
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (_) => toggleMessageSelection(index),
                                  activeColor: pink,
                                ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: 'Copy message',
                                onPressed: () => copyMessage(messageText),
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 17,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    },
                  ),
          ),
          if (historyLoaded && pendingQueue.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: const Color(0xFF191B32),
              child: Row(
                children: [
                  const Icon(Icons.pending_actions, color: pink, size: 19),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pending messages: ${pendingQueue.length}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: (isLoading || queueProcessing)
                        ? null
                        : processQueue,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              color: const Color(0xFF111326),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: historyLoaded && !sendSaving && !restoreFailed,
                      minLines: 1,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'AJ को संदेश लिखें...',
                        filled: true,
                        fillColor: card,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [purple, pink]),
                    ),
                    child: IconButton(
                      onPressed: (!historyLoaded || sendSaving || restoreFailed) ? null : send,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
