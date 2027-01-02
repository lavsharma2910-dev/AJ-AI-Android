import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aj_ai/main.dart';
import 'package:aj_ai/holographic_rings.dart';

void main() {
  testWidgets('AJ AI application launches successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AJAIApp());

    expect(find.byType(AJAIApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('home shows the Hindi welcome and abstract AI core',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AJAIApp());

    expect(find.text('नमस्ते! मैं AJ हूँ 💜'), findsOneWidget);
    expect(find.text('आज आप क्या करना चाहेंगे?'), findsOneWidget);
    expect(find.byIcon(Icons.all_inclusive_rounded), findsOneWidget);
    expect(find.byType(HolographicRings), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'AJ AI holographic infinity core',
      ),
      findsOneWidget,
    );
    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Voice Chat'), findsOneWidget);
  });

  testWidgets('infinity core animates and disposes its ticker safely',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: HolographicInfinityCore())),
    );

    expect(find.byType(HolographicInfinityCore), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('orbital rings animate and dispose their ticker safely',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HolographicRings(size: 140)),
      ),
    );

    expect(find.byType(HolographicRings), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI Hub navigation explains that the section is pending',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AJAIApp());

    await tester.tap(find.text('AI Hub'));
    await tester.pump(const Duration(milliseconds: 500));

    // The persistent bottom navigation also labels this tab "AI Hub".
    // Select the page heading specifically to avoid a duplicate-text match.
    expect(find.text('AI Hub').last, findsOneWidget);
    expect(find.text('यह सेक्शन अगले विकास चरण में उपलब्ध होगा।'),
        findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('नमस्ते! मैं AJ हूँ 💜'), findsOneWidget);
  });

  testWidgets('Voice Chat clearly reports preview status',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AJAIApp());

    final voiceCard = find.text('Voice Chat');
    await tester.ensureVisible(voiceCard);
    await tester.tap(voiceCard);
    await tester.pump();

    expect(find.text('Voice Chat अभी निर्माण के चरण में है।'),
        findsOneWidget);
  });

  testWidgets('home remains usable on a compact phone viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AJAIApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('AJ AI Companion'), findsOneWidget);
    final chatCard = find.text('AI Chat');
    await tester.ensureVisible(chatCard);
    await tester.pump(const Duration(milliseconds: 100));

    expect(chatCard, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI Chat home card opens the chat composer',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AJAIApp());

    final chatCard = find.text('AI Chat');
    await tester.ensureVisible(chatCard);
    await tester.tap(chatCard);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('AI Assistant • Online'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
