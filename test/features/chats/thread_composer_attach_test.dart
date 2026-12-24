import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:companion/features/chats/logic/attachment_picker.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/voice/voice_recorder.dart';
import 'package:companion/features/chats/widgets/thread_composer.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Picker implements AttachmentPicker {
  _Picker(this.sources);

  @override
  final List<AttachmentSource> sources;
  final asked = <AttachmentSource?>[];
  Completer<List<PickedAttachment>> answer = Completer();
  VoidCallback? preparing;

  @override
  Future<List<PickedAttachment>> pick({ui.Rect? anchor, AttachmentSource? source, VoidCallback? onPreparing}) {
    asked.add(source);
    preparing = onPreparing;
    return answer.future;
  }
}

/// A chat list that never arrives: the composer does not need it.
class _NoChats extends Fake implements ChatsRepository {
  @override
  Future<List<ChatSummary>> list() => Completer<List<ChatSummary>>().future;
}

class _NoVoice extends Fake implements VoiceCapture {}

void main() {
  /// The composer at the foot of a right-to-left phone, over a keyboard of [keyboard].
  Future<void> show(WidgetTester tester, _Picker picker, {double keyboard = 0, Size screen = const Size(402, 874), EdgeInsets beside = EdgeInsets.zero}) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attachmentPickerProvider.overrideWithValue(picker),
          chatsRepositoryProvider.overrideWithValue(_NoChats()),
          voiceCaptureProvider.overrideWithValue(_NoVoice()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: Scaffold(
            body: Padding(
              padding: beside,
              child: const Column(children: [Spacer(), ThreadComposer(chatId: 'c1', hint: 'כתבו הודעה…')]),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder clip() => find.bySemanticsLabel('צירוף קובץ');

  testWidgets('on an iPhone the paperclip asks where from, above the keyboard, and opens what was chosen', (tester) async {
    final picker = _Picker(AttachmentSource.values);
    await show(tester, picker, keyboard: 336);
    await tester.tap(clip());
    await tester.pumpAndSettle();
    expect(picker.asked, isEmpty);
    for (final label in ['ספריית התמונות', 'צילום תמונה', 'צילום סרטון', 'בחירת קבצים']) {
      expect(find.text(label).hitTestable(), findsOneWidget);
      expect(tester.getRect(find.text(label)).bottom, lessThan(tester.getRect(clip()).top));
    }
    await tester.tap(find.text('ספריית התמונות'));
    await tester.pumpAndSettle();
    expect(picker.asked, [AttachmentSource.library]);
    expect(find.text('ספריית התמונות'), findsNothing);
  });

  testWidgets('on an iPad, where the conversation is on the left half, the menu still opens above the paperclip', (tester) async {
    await show(tester, _Picker(AttachmentSource.values), screen: const Size(1194, 834), beside: const EdgeInsets.only(right: 700));
    await tester.tap(clip());
    await tester.pumpAndSettle();
    final last = tester.getRect(find.text('בחירת קבצים').hitTestable());
    expect(last.bottom, lessThan(tester.getRect(clip()).top));
    expect(last.left, greaterThan(0));
  });

  testWidgets('elsewhere the paperclip opens the system picker straight away', (tester) async {
    final picker = _Picker(const []);
    await show(tester, picker);
    await tester.tap(clip());
    await tester.pump();
    expect(picker.asked, [null]);
  });

  testWidgets('while the files are made ready the tray says so and the paperclip waits', (tester) async {
    final picker = _Picker(const []);
    await show(tester, picker);
    await tester.tap(clip());
    await tester.pump();
    expect(find.byType(AttachmentLoadingTile), findsNothing);
    picker.preparing!();
    await tester.pump();
    expect(find.byType(AttachmentLoadingTile), findsOneWidget);
    await tester.tap(clip());
    await tester.pump();
    expect(picker.asked, hasLength(1));
    picker.answer.complete([
      PickedAttachment(bytes: Uint8List(4), name: 'הצעה.pdf', mime: 'application/pdf'),
      PickedAttachment(bytes: Uint8List(0), size: attachmentMaxBytes + 1, name: 'video.mp4', mime: 'video/mp4'),
    ]);
    await tester.pump();
    await tester.pump();
    expect(find.byType(AttachmentLoadingTile), findsNothing);
    expect(find.text('הצעה.pdf'), findsOneWidget);
    expect(find.text('video.mp4 גדול מדי לשליחה (עד 25MB)'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a refused camera ends in words', (tester) async {
    final picker = _Picker(const []);
    await show(tester, picker);
    await tester.tap(clip());
    picker.answer.completeError(const AttachmentPickError('אין גישה למצלמה. אפשר לאשר אותה בהגדרות הטלפון, תחת Companion.'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('אין גישה למצלמה'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  test('only the iPhone app has a menu of ours', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    List<AttachmentSource> sources(TargetPlatform platform) {
      debugDefaultTargetPlatformOverride = platform;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return container.read(attachmentPickerProvider).sources;
    }

    expect(sources(TargetPlatform.iOS), AttachmentSource.values);
    expect(sources(TargetPlatform.android), isEmpty);
  });
}
