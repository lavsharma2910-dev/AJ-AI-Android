
import 'dart:async';
import 'package:aj_ai/pending_chat_message.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:aj_ai/voice_chat_screen.dart';
import 'package:aj_ai/chat_session_store.dart';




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
  int selectedTab = 0;

  void preview(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name अभी निर्माण के चरण में है।'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: card,
      ),
    );
  }

  void openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF17132E), bg, Color(0xFF101B32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: selectedTab == 0
              ? buildHome()
              : buildOtherPage(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111326),
        indicatorColor: purple.withOpacity(0.22),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          if (index == 1) {
            openChat();
          } else {
            setState(() => selectedTab = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.face_retouching_natural),
            label: 'Avatar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [purple, pink],
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AJ SOFTWARE LABS',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'AJ AI Companion',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => preview('Notifications'),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),

          const SizedBox(height: 27),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF38265F),
                  Color(0xFF20274F),
                  Color(0xFF171B35),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: purple.withOpacity(0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: purple.withOpacity(0.16),
                  blurRadius: 28,
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 8, color: Color(0xFF62E6AE)),
                      SizedBox(width: 7),
                      Text(
                        'YOUR AI COMPANION',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Container(
                  height: 155,
                  width: 155,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [purple, pink, Color(0xFF5948C9)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: pink.withOpacity(0.3),
                        blurRadius: 35,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF211B42),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 92,
                      color: Color(0xFFE6C8FF),
                    ),
                  ),
                ),

                const SizedBox(height: 17),
                const Text(
                  'AJ',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your Personal AI Companion',
                  style: TextStyle(color: Color(0xFFD5C8F4)),
                ),
                const SizedBox(height: 20),
                const Text(
                  'नमस्ते! मैं AJ हूँ 💜',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'आज आप क्या करना चाहेंगे?',
                  style: TextStyle(
                    color: Color(0xFFD0CDE2),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          const Text(
            'आपकी AJ से मुलाकात',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: FeatureCard(
                  icon: Icons.chat_bubble_rounded,
                  title: 'AI Chat',
                  subtitle: 'बातचीत शुरू करें',
                  colors: const [
                    Color(0xFF8055D9),
                    Color(0xFF5037A2),
                  ],
                  onTap: openChat,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FeatureCard(
                  icon: Icons.mic_rounded,
                  title: 'Voice Chat',
                  subtitle: 'बोलकर बात करें',
                  colors: const [
                    Color(0xFFD16DBD),
                    Color(0xFF8A438E),
                  ],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VoiceChatScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          const Text(
            'Explore AJ',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'आपके लिए खास सुविधाएँ',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 14),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.65,
            children: [
              SmallFeature(
                icon: Icons.code_rounded,
                title: 'Code Studio',
                subtitle: 'Coding assistant',
                onTap: () => preview('Code Studio'),
              ),
              SmallFeature(
                icon: Icons.travel_explore_rounded,
                title: 'Web Search',
                subtitle: 'Explore information',
                onTap: () => preview('Web Search'),
              ),
              SmallFeature(
                icon: Icons.folder_open_rounded,
                title: 'My Files',
                subtitle: 'File assistant',
                onTap: () => preview('My Files'),
              ),
              SmallFeature(
                icon: Icons.psychology_alt_rounded,
                title: 'Memory',
                subtitle: 'Personal memory',
                onTap: () => preview('Memory'),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.07),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: pink, size: 27),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AJ AI is evolving',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'कुछ सुविधाएँ अभी निर्माण के चरण में हैं।',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 17),
          const Center(
            child: Text(
              'BUILD • INNOVATE • AUTOMATE',
              style: TextStyle(
                color: muted,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOtherPage() {
    final isAvatar = selectedTab == 2;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAvatar ? Icons.face_rounded : Icons.person_rounded,
              size: 75,
              color: purple,
            ),
            const SizedBox(height: 20),
            Text(
              isAvatar ? 'AJ Avatar' : 'My Profile',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'यह सेक्शन अगले विकास चरण में उपलब्ध होगा।',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => setState(() => selectedTab = 0),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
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
  List<ChatSession> sessions = [];
  String activeSessionId = '';

  bool isLoading = false;
  bool historyLoaded = false;
  bool queueProcessing = false;
  bool sendSaving = false;
  bool restoreFailed = false;

  final List<PendingChatMessage> pendingQueue = [];
  final List<Map<String, String>> messages = [];

  List<Map<String, String>> buildChatContext() {
    final pendingCounts = <String, int>{};
    for (final item in pendingQueue) {
      pendingCounts[item.text] = (pendingCounts[item.text] ?? 0) + 1;
    }

    final completed = List<Map<String, String>>.from(messages);

    for (var i = completed.length - 1; i >= 0; i--) {
      final item = completed[i];
      if (item["type"] == "user") {
        final value = item["text"] ?? "";
        final count = pendingCounts[value] ?? 0;
        if (count > 0) {
          completed.removeAt(i);
          pendingCounts[value] = count - 1;
        }
      }
    }

    final context = <Map<String, String>>[];
    for (final item in completed) {
      final type = item["type"];
      final value = (item["text"] ?? "").trim();
      if (value.isEmpty) continue;

      if (type == "user") {
        context.add({"role": "user", "text": value});
      } else if (type == "aj" &&
          !value.startsWith("नमस्ते!") &&
          !value.startsWith("संदेश भेजा नहीं जा सका।") &&
          !value.startsWith("Queue सेव नहीं हो पाई।")) {
        context.add({"role": "model", "text": value});
      }
    }

    final recent = context.length <= 12
        ? List<Map<String, String>>.from(context)
        : context.sublist(context.length - 12);

    while (recent.isNotEmpty && recent.first["role"] != "user") {
      recent.removeAt(0);
    }
    return recent;
  }

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  bool queueRestoreSafe = true;

  Future<void> loadHistory() async {
    try {
      final stored = await ChatSessionStore.load();
      sessions = stored.sessions;
      activeSessionId = stored.activeSessionId;

      final active = sessions.firstWhere(
        (session) => session.id == activeSessionId,
      );
      messages
        ..clear()
        ..addAll(active.messages);
      pendingQueue
        ..clear()
        ..addAll(active.pendingQueue);
    } catch (e) {
      queueRestoreSafe = false;
      restoreFailed = true;
      debugPrint('Chat restore error; storage left untouched: $e');
      if (mounted) setState(() => historyLoaded = true);
      return;
    }

    if (!queueRestoreSafe) return;

    if (messages.isEmpty) {
      messages.add({
        'type': 'aj',
        'text': ChatSession.greeting,
      });
    }

    if (!await saveChatState()) {
      queueRestoreSafe = false;
      restoreFailed = true;
      debugPrint('Chat session initialization could not be saved.');
      if (mounted) setState(() => historyLoaded = true);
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
      sessions.clear();
      activeSessionId = '';
      historyLoaded = false;
      restoreFailed = false;
      queueRestoreSafe = true;
    });

    await loadHistory();
  }

  void _captureActiveSession() {
    final index = sessions.indexWhere(
      (session) => session.id == activeSessionId,
    );
    if (index < 0) return;

    sessions[index] = sessions[index].copyWith(
      updatedAt: DateTime.now().toUtc(),
      messages: List<Map<String, String>>.from(messages),
      pendingQueue: List<PendingChatMessage>.from(pendingQueue),
    );
  }

  Future<bool> saveChatState() async {
    if (activeSessionId.isEmpty || sessions.isEmpty) return false;
    _captureActiveSession();
    return ChatSessionStore.save(sessions, activeSessionId);
  }

  bool get canSwitchChats =>
      historyLoaded &&
      !restoreFailed &&
      !sendSaving &&
      !isLoading &&
      !queueProcessing &&
      pendingQueue.isEmpty;

  String _makeSessionTitle(String message) {
    final compact = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.length <= 34) return compact;
    return '${compact.substring(0, 31)}…';
  }

  Future<void> createNewChat() async {
    if (!canSwitchChats) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('पहले वर्तमान Chat के Pending संदेश पूरे करें।'),
        ),
      );
      return;
    }

    if (!await saveChatState()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('वर्तमान Chat सेव नहीं हुई। नया Chat नहीं बनाया गया।')),
      );
      return;
    }

    final previousSessions = List<ChatSession>.from(sessions);
    final previousId = activeSessionId;
    final previousMessages = List<Map<String, String>>.from(messages);
    final previousQueue = List<PendingChatMessage>.from(pendingQueue);
    final newSession = ChatSession(
      id: createRequestId(),
      title: 'नई बातचीत',
      updatedAt: DateTime.now().toUtc(),
      messages: [
        {'type': 'aj', 'text': ChatSession.greeting},
      ],
      pendingQueue: const [],
    );

    setState(() {
      sessions.insert(0, newSession);
      activeSessionId = newSession.id;
      messages
        ..clear()
        ..addAll(newSession.messages);
      pendingQueue.clear();
    });

    if (!await saveChatState()) {
      if (!mounted) return;
      setState(() {
        sessions
          ..clear()
          ..addAll(previousSessions);
        activeSessionId = previousId;
        messages
          ..clear()
          ..addAll(previousMessages);
        pendingQueue
          ..clear()
          ..addAll(previousQueue);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('नया Chat सेव नहीं हुआ; पुरानी बातचीत सुरक्षित है।')),
      );
      return;
    }

    controller.clear();
    scrollToBottom();
  }

  Future<void> showChatHistory() async {
    if (!canSwitchChats) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('History बदलने से पहले Pending संदेश पूरे करें।'),
        ),
      );
      return;
    }

    final ordered = List<ChatSession>.from(sessions)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final selectedId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: card,
        title: const Text('Chat History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 360,
          child: ordered.isEmpty
              ? const Center(child: Text('अभी कोई पुरानी बातचीत नहीं है।'))
              : ListView.separated(
                  itemCount: ordered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final session = ordered[index];
                    final date = session.updatedAt.toLocal().toString();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        session.id == activeSessionId
                            ? Icons.chat_rounded
                            : Icons.chat_bubble_outline_rounded,
                        color: pink,
                      ),
                      title: Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        date.length >= 16 ? date.substring(0, 16) : date,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                      trailing: session.id == activeSessionId
                          ? const Icon(Icons.check_circle, color: pink, size: 19)
                          : null,
                      onTap: () => Navigator.pop(dialogContext, session.id),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('बंद करें'),
          ),
        ],
      ),
    );

    if (selectedId != null && selectedId != activeSessionId) {
      await switchChatSession(selectedId);
    }
  }

  Future<void> switchChatSession(String sessionId) async {
    if (!canSwitchChats) return;

    final targetIndex = sessions.indexWhere(
      (session) => session.id == sessionId,
    );
    if (targetIndex < 0 || sessionId == activeSessionId) return;

    if (!await saveChatState()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('वर्तमान Chat सेव नहीं हुई।')),
      );
      return;
    }

    final previousId = activeSessionId;
    final previousMessages = List<Map<String, String>>.from(messages);
    final previousQueue = List<PendingChatMessage>.from(pendingQueue);
    final target = sessions[targetIndex];

    setState(() {
      activeSessionId = target.id;
      messages
        ..clear()
        ..addAll(target.messages);
      pendingQueue
        ..clear()
        ..addAll(target.pendingQueue);
    });

    if (!await saveChatState()) {
      if (!mounted) return;
      setState(() {
        activeSessionId = previousId;
        messages
          ..clear()
          ..addAll(previousMessages);
        pendingQueue
          ..clear()
          ..addAll(previousQueue);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chat बदल नहीं सकी; पुरानी बातचीत खुली रखी गई।')),
      );
      return;
    }

    controller.clear();
    scrollToBottom();
    if (pendingQueue.isNotEmpty) processQueue();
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

          final data = jsonDecode(response.body);
          if (response.statusCode != 200) {
            throw Exception(
              data is Map
                  ? (data['error'] ?? data['detail'] ??
                      'Server error ${response.statusCode}').toString()
                  : 'Server error ${response.statusCode}',
            );
          }

          final answer = data is Map ? data['reply'] : null;
          if (answer == null || answer.toString().trim().isEmpty) {
            throw Exception('AI से खाली जवाब मिला।');
          }
          if (!mounted) break;

          // Commit reply and queue removal together in the same state record.
          final oldMessages = List<Map<String, String>>.from(messages);
          final oldQueue = List<PendingChatMessage>.from(pendingQueue);

          setState(() {
            pendingQueue.removeWhere((item) => item.id == queuedMessage.id);
            messages.add({'type': 'aj', 'text': answer.toString()});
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
          if (!mounted) break;
          if (persistenceFailed) break;
          setState(() {
            messages.add({
              'type': 'aj',
              'text': 'संदेश भेजा नहीं जा सका। Queue में सुरक्षित है। Retry बाद में करें।\n\n$e',
            });
          });
          await saveChatState();
          break;
        } finally {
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
    if (messages.isEmpty) return;

    final transcript = messages.map((item) {
      final isUser = item['type'] == 'user';
      return '${isUser ? 'आप' : 'AJ AI'}:\n${item['text'] ?? ''}';
    }).join('\n\n--------------------\n\n');

    await Clipboard.setData(ClipboardData(text: transcript));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('पूरी बातचीत Copy हो गई')),
    );
  }

  Future<void> showConversation() async {
    if (!mounted) return;

    final transcript = messages.map((item) {
      final isUser = item['type'] == 'user';
      return '${isUser ? 'आप' : 'AJ AI'}:\n${item['text'] ?? ''}';
    }).join('\n\n--------------------\n\n');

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
        content: const Text('क्या आप इस बातचीत के सभी संदेश मिटाना चाहते हैं? बाकी Chat History सुरक्षित रहेगी।'),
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
    final activeIndex = sessions.indexWhere(
      (session) => session.id == activeSessionId,
    );
    final oldTitle = activeIndex >= 0 ? sessions[activeIndex].title : 'नई बातचीत';
    setState(() {
      messages
        ..clear()
        ..add({
          'type': 'aj',
          'text': ChatSession.greeting,
        });
      if (activeIndex >= 0) {
        sessions[activeIndex] = sessions[activeIndex].copyWith(
          title: 'नई बातचीत',
          updatedAt: DateTime.now().toUtc(),
        );
      }
    });

    if (!await saveChatState()) {
      if (!mounted) return;
      setState(() {
        messages
          ..clear()
          ..addAll(oldMessages);
        if (activeIndex >= 0) {
          sessions[activeIndex] = sessions[activeIndex].copyWith(title: oldTitle);
        }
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
    final oldSessions = List<ChatSession>.from(sessions);

    sendSaving = true;
    setState(() {
      final sessionIndex = sessions.indexWhere(
        (session) => session.id == activeSessionId,
      );
      if (sessionIndex >= 0 &&
          sessions[sessionIndex].title == 'नई बातचीत') {
        sessions[sessionIndex] = sessions[sessionIndex].copyWith(
          title: _makeSessionTitle(value),
          updatedAt: DateTime.now().toUtc(),
        );
      }
      messages.add({'type': 'user', 'text': value});
      pendingQueue.add(PendingChatMessage(
        id: createRequestId(),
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
        sessions
          ..clear()
          ..addAll(oldSessions);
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
              child: Icon(Icons.auto_awesome_rounded, color: Colors.white),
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
        actions: [
          PopupMenuButton<String>(
            tooltip: 'New Chat और History',
            onSelected: (value) {
              if (value == 'new') createNewChat();
              if (value == 'history') showChatHistory();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'new',
                enabled: canSwitchChats,
                child: const Row(
                  children: [
                    Icon(Icons.add_comment_outlined, size: 20),
                    SizedBox(width: 10),
                    Text('New Chat'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'history',
                enabled: canSwitchChats,
                child: const Row(
                  children: [
                    Icon(Icons.history_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('Chat History'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Copy All',
            onPressed: messages.isEmpty ? null : copyConversation,
            icon: const Icon(Icons.copy_all_rounded),
          ),
          IconButton(
            tooltip: 'View / Select All',
            onPressed: messages.isEmpty ? null : showConversation,
            icon: const Icon(Icons.select_all_rounded),
          ),
          IconButton(
            tooltip: 'Clear Chat',
            onPressed: (!historyLoaded ||
                    restoreFailed ||
                    sendSaving ||
                    isLoading ||
                    queueProcessing ||
                    pendingQueue.isNotEmpty)
                ? null
                : clearChat,
            icon: const Icon(Icons.delete_outline),
          ),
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

                      return Align(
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
