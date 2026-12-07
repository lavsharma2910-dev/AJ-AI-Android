import 'dart:convert';

import 'package:aj_ai/pending_chat_message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatSession {
  static const greeting =
      'नमस्ते! 😊 मैं AJ हूँ। अब आप मुझसे सीधे AI चैट कर सकते हैं।';

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<Map<String, String>> messages;
  final List<PendingChatMessage> pendingQueue;

  const ChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
    required this.pendingQueue,
  });

  ChatSession copyWith({
    String? title,
    DateTime? updatedAt,
    List<Map<String, String>>? messages,
    List<PendingChatMessage>? pendingQueue,
  }) {
    return ChatSession(
      id: id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      pendingQueue: pendingQueue ?? this.pendingQueue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'messages': messages,
        'pendingQueue': pendingQueue.map((item) => item.toJson()).toList(),
      };

  factory ChatSession.fromJson(dynamic value) {
    if (value is! Map ||
        value['id'] is! String ||
        (value['id'] as String).isEmpty ||
        value['title'] is! String ||
        value['messages'] is! List ||
        value['pendingQueue'] is! List) {
      throw const FormatException('Invalid saved chat session');
    }

    final parsedMessages = <Map<String, String>>[];
    for (final item in value['messages']) {
      if (item is! Map ||
          item['type'] is! String ||
          item['text'] is! String) {
        throw const FormatException('Invalid saved chat message');
      }
      parsedMessages.add({
        'type': item['type'] as String,
        'text': item['text'] as String,
      });
    }

    final parsedQueue = <PendingChatMessage>[];
    final ids = <String>{};
    for (final item in value['pendingQueue']) {
      final queued = PendingChatMessage.fromJson(item);
      if (!ids.add(queued.id)) {
        throw const FormatException('Duplicate queued request ID');
      }
      parsedQueue.add(queued);
    }

    final rawDate = value['updatedAt'];
    final updatedAt = rawDate is String
        ? DateTime.tryParse(rawDate)
        : null;

    return ChatSession(
      id: value['id'] as String,
      title: (value['title'] as String).trim().isEmpty
          ? 'नई बातचीत'
          : value['title'] as String,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
      messages: parsedMessages,
      pendingQueue: parsedQueue,
    );
  }
}

class ChatSessionState {
  final List<ChatSession> sessions;
  final String activeSessionId;

  const ChatSessionState({
    required this.sessions,
    required this.activeSessionId,
  });
}

class ChatSessionStore {
  static const sessionsKey = 'aj_ai_chat_sessions_v1';
  static const legacyChatStateKey = 'aj_ai_chat_state_v2';
  static const legacyHistoryKey = 'aj_ai_chat_history_v1';
  static const legacyQueueKey = 'aj_ai_pending_queue_v1';

  static Future<ChatSessionState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSessions = prefs.getString(sessionsKey);

    if (savedSessions != null) {
      final decoded = jsonDecode(savedSessions);
      if (decoded is! Map || decoded['sessions'] is! List) {
        throw const FormatException('Invalid AJ chat sessions storage');
      }

      final sessions = <ChatSession>[];
      final ids = <String>{};
      for (final item in decoded['sessions']) {
        final session = ChatSession.fromJson(item);
        if (!ids.add(session.id)) {
          throw const FormatException('Duplicate chat session ID');
        }
        sessions.add(session);
      }

      if (sessions.isEmpty) {
        throw const FormatException('No saved chat sessions found');
      }

      final requestedActiveId = decoded['activeSessionId'];
      final activeSessionId = requestedActiveId is String &&
              ids.contains(requestedActiveId)
          ? requestedActiveId
          : sessions.first.id;

      return ChatSessionState(
        sessions: sessions,
        activeSessionId: activeSessionId,
      );
    }

    // One-time, non-destructive migration from the previous single-chat store.
    final messages = <Map<String, String>>[];
    final pendingQueue = <PendingChatMessage>[];
    final savedV2 = prefs.getString(legacyChatStateKey);

    if (savedV2 != null) {
      final decoded = jsonDecode(savedV2);
      if (decoded is! Map ||
          decoded['messages'] is! List ||
          decoded['pendingQueue'] is! List) {
        throw const FormatException('Invalid legacy AJ chat state');
      }

      for (final item in decoded['messages']) {
        if (item is! Map ||
            item['type'] is! String ||
            item['text'] is! String) {
          throw const FormatException('Invalid legacy chat message');
        }
        messages.add({
          'type': item['type'] as String,
          'text': item['text'] as String,
        });
      }

      final ids = <String>{};
      for (final item in decoded['pendingQueue']) {
        final queued = PendingChatMessage.fromJson(item);
        if (!ids.add(queued.id)) {
          throw const FormatException('Duplicate legacy queue request ID');
        }
        pendingQueue.add(queued);
      }
    } else {
      final savedHistory = prefs.getString(legacyHistoryKey);
      final savedQueue = prefs.getString(legacyQueueKey);

      if (savedHistory != null) {
        final decoded = jsonDecode(savedHistory);
        if (decoded is! List) {
          throw const FormatException('Invalid legacy chat history');
        }
        for (final item in decoded) {
          if (item is! Map ||
              item['type'] == null ||
              item['text'] == null) {
            throw const FormatException('Invalid legacy chat message');
          }
          messages.add({
            'type': item['type'].toString(),
            'text': item['text'].toString(),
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

    if (messages.isEmpty) {
      messages.add({'type': 'aj', 'text': ChatSession.greeting});
    }

    var initialTitle = 'नई बातचीत';
    for (final message in messages) {
      if (message['type'] == 'user' &&
          (message['text'] ?? '').trim().isNotEmpty) {
        final firstPrompt = (message['text'] ?? '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        initialTitle = firstPrompt.length <= 34
            ? firstPrompt
            : '${firstPrompt.substring(0, 31)}…';
        break;
      }
    }

    final initialSession = ChatSession(
      id: createRequestId(),
      title: initialTitle,
      updatedAt: DateTime.now().toUtc(),
      messages: messages,
      pendingQueue: pendingQueue,
    );
    final state = ChatSessionState(
      sessions: [initialSession],
      activeSessionId: initialSession.id,
    );

    if (!await save(state.sessions, state.activeSessionId)) {
      throw StateError('Could not save migrated chat sessions');
    }

    // Legacy keys are deliberately retained until migration is verified.
    return state;
  }

  static Future<bool> save(
    List<ChatSession> sessions,
    String activeSessionId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'version': 1,
        'activeSessionId': activeSessionId,
        'sessions': sessions.map((session) => session.toJson()).toList(),
        'savedAt': DateTime.now().toUtc().toIso8601String(),
      };
      return await prefs.setString(sessionsKey, jsonEncode(payload));
    } catch (_) {
      return false;
    }
  }
}
