import 'dart:convert';

import 'package:aj_ai/chat_session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('migrates the previous single chat without deleting legacy data', () async {
    final legacy = jsonEncode({
      'version': 2,
      'messages': [
        {'type': 'aj', 'text': 'पुरानी बातचीत'},
        {'type': 'user', 'text': 'मेरा सवाल'},
      ],
      'pendingQueue': <Object>[],
    });
    SharedPreferences.setMockInitialValues({
      ChatSessionStore.legacyChatStateKey: legacy,
    });

    final state = await ChatSessionStore.load();
    expect(state.sessions, hasLength(1));
    expect(state.sessions.single.messages.last['text'], 'मेरा सवाल');
    expect(state.activeSessionId, state.sessions.single.id);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ChatSessionStore.sessionsKey), isNotNull);
    expect(prefs.getString(ChatSessionStore.legacyChatStateKey), legacy);

    final restored = await ChatSessionStore.load();
    expect(restored.sessions.single.messages.last['text'], 'मेरा सवाल');
  });

  test('stores and restores multiple independent chat sessions', () async {
    final first = ChatSession(
      id: 'session-one',
      title: 'पहली बातचीत',
      updatedAt: DateTime.utc(2026, 12, 7),
      messages: [
        {'type': 'aj', 'text': ChatSession.greeting},
        {'type': 'user', 'text': 'पहला सवाल'},
      ],
      pendingQueue: const [],
    );
    final second = ChatSession(
      id: 'session-two',
      title: 'दूसरी बातचीत',
      updatedAt: DateTime.utc(2026, 12, 8),
      messages: [
        {'type': 'aj', 'text': ChatSession.greeting},
        {'type': 'user', 'text': 'दूसरा सवाल'},
      ],
      pendingQueue: const [],
    );

    expect(
      await ChatSessionStore.save([first, second], second.id),
      isTrue,
    );

    final restored = await ChatSessionStore.load();
    expect(restored.sessions, hasLength(2));
    expect(restored.activeSessionId, second.id);
    final active = restored.sessions.firstWhere(
      (session) => session.id == restored.activeSessionId,
    );
    expect(active.messages.last['text'], 'दूसरा सवाल');
  });

  test('does not overwrite malformed session storage', () async {
    const malformed = '{"sessions":"not-a-list"}';
    SharedPreferences.setMockInitialValues({
      ChatSessionStore.sessionsKey: malformed,
      ChatSessionStore.legacyChatStateKey: jsonEncode({
        'version': 2,
        'messages': <Object>[],
        'pendingQueue': <Object>[],
      }),
    });

    expect(ChatSessionStore.load(), throwsFormatException);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ChatSessionStore.sessionsKey), malformed);
  });
}
