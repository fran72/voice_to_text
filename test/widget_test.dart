import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vozatexto/main.dart';

void main() {
  testWidgets(
    'Listening is enabled only after speech initialization succeeds',
    (tester) async {
      const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');
      final firstInitialization = Completer<bool>();
      var initializationCount = 0;
      var listenCount = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'initialize') {
              initializationCount++;
              return initializationCount == 1
                  ? firstInitialization.future
                  : true;
            }
            if (call.method == 'listen') {
              listenCount++;
              return true;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      await tester.pumpWidget(const MyApp());
      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNull,
      );
      expect(find.text('Initializing speech recognition...'), findsOneWidget);

      firstInitialization.complete(false);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNull,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(listenCount, 0);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(initializationCount, 2);
      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      expect(listenCount, 1);
    },
  );
}
