import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor_frontend/main.dart';
import 'package:motor_frontend/models/motor_state.dart' show AppLanguage;
import 'package:motor_frontend/providers/motor_provider.dart';
import 'package:motor_frontend/screens/schedule_screen.dart';
import 'package:motor_frontend/widgets/floating_chatbot_button.dart';

void main() {
  testWidgets(
      'UNICON 5-tab UI renders in Marathi by default and translates dynamically across languages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    // Default Marathi labels
    expect(find.text('UNICON AGRO CONTROLS'), findsWidgets);
    expect(find.text('स्मार्ट मोटर साहाय्यक'), findsOneWidget);
    expect(find.text('मोटर बंद आहे'), findsOneWidget);
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('मोटर्स'), findsOneWidget);
    expect(find.text('वेळापत्रक'), findsWidgets);
    expect(find.text('विश्लेषण'), findsWidgets);
    expect(find.text('प्रोफाइल'), findsOneWidget);

    // Floating chatbot button is visible on Home
    expect(find.byType(FloatingChatbotButton), findsOneWidget);

    // Switch to English
    provider.setLanguage(AppLanguage.english);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Smart Motor Assistant'), findsOneWidget);
    expect(find.text('MOTOR OFF'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Motors'), findsOneWidget);
    expect(find.text('Schedules'), findsWidgets);
    expect(find.text('Analytics'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);

    // Switch to Hindi
    provider.setLanguage(AppLanguage.hindi);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('स्मार्ट मोटर सहायक'), findsOneWidget);
    expect(find.text('मोटर बंद है'), findsOneWidget);

    // Switch back to Marathi and test Start/Stop buttons
    provider.setLanguage(AppLanguage.marathi);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('सुरू'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('मोटर सुरू आहे'), findsOneWidget);

    await tester.tap(find.text('बंद').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('मोटर बंद आहे'), findsOneWidget);

    // Navigate to Schedules tab and confirm floating chatbot button stays visible
    await tester.tap(find.text('वेळापत्रक').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('वेळ सेट करा'), findsOneWidget);
    expect(find.byType(FloatingChatbotButton), findsOneWidget);

    // Navigate to Analytics tab (Marathi)
    await tester.tap(find.text('विश्लेषण').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('३-फेज वीज स्थिती'), findsOneWidget);
    expect(find.byType(FloatingChatbotButton), findsOneWidget);

    // Switch to English on Analytics and verify live translation
    provider.setLanguage(AppLanguage.english);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('3-Phase Power Health'), findsOneWidget);
    provider.setLanguage(AppLanguage.marathi);
    await tester.pump(const Duration(milliseconds: 200));

    // Navigate to Profile tab
    await tester.tap(find.text('प्रोफाइल'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Protection Hub'), findsOneWidget);
    expect(find.byType(FloatingChatbotButton), findsOneWidget);
  });

  testWidgets(
      'When motor is RUNNING and power cuts, motor auto-stops and alert banner + bell badge display',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    await provider.sendCommand('मोटर चालू करा');
    await tester.pump(const Duration(milliseconds: 300));
    expect(provider.simulatorState.isMotorRunning, isTrue);

    await provider.configureSimulator(powerStatus: 'UNAVAILABLE');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(provider.simulatorState.isMotorRunning, isFalse);
    expect(provider.safetyAlertMessage, isNotNull);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('सावधान! वीज खंडित · Safety Trip'), findsOneWidget);
    expect(provider.unreadNotificationCount, 1);
    expect(find.byType(Badge), findsOneWidget);

    // Dismiss popup card first, then verify alert is cleared and still in Notification Center
    await tester.tap(find.text('बंद करा'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(Dialog), findsNothing);
    expect(provider.safetyAlertMessage, isNull);

    // Open Notification Center via tooltip
    await tester.tap(find.byTooltip('सूचना केंद्र'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('सूचना केंद्र'), findsWidgets);
    expect(find.text('CRITICAL'), findsOneWidget);
    expect(provider.unreadNotificationCount, 0);
  });

  testWidgets(
      'Auto-Start arms standby when power is off, and auto-starts motor when power returns',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    await provider.configureSimulator(powerStatus: 'UNAVAILABLE', motorStatus: 'OFF');
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.simulatorState.isPowerAvailable, isFalse);

    await provider.toggleAutoStart(enable: true);
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.isAutoStartEnabled, isTrue);
    expect(find.text('प्रतीक्षा'), findsOneWidget);

    await provider.configureSimulator(powerStatus: 'AVAILABLE');
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.simulatorState.isMotorRunning, isTrue);
    expect(find.text('मोटर सुरू आहे'), findsOneWidget);
    expect(find.text('सक्रिय'), findsOneWidget);
  });

  testWidgets(
      '3-Phase live pills show R, Y, B and strictly show 0V on power cut',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('R'), findsOneWidget);
    expect(find.text('Y'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);

    await provider.configureSimulator(powerStatus: 'UNAVAILABLE');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('0V'), findsWidgets);
  });

  testWidgets(
      'Compound Marathi commands, 3-phase query, and diagnostic reply work unchanged',
      (WidgetTester tester) async {
    final provider = MotorProvider();

    await provider.sendCommand('लाईट आहे का चेक कर असेल तर मोटर चालू कर');
    expect(provider.simulatorState.isMotorRunning, isTrue);
    expect(provider.assistantReply, contains('मोटर चालू'));

    await provider.sendCommand('मोटर बंद करा');
    expect(provider.simulatorState.isMotorRunning, isFalse);

    await provider.sendCommand('थ्री फेस अवेलेबल आहे का');
    expect(provider.assistantReply, contains('तिन्ही फेज उपलब्ध'));

    await provider.sendCommand(
        'कालपासून माझी मोटर बंद आहे. व्होल्टेजचा प्रॉब्लेम आहे का? आधी तीनही फेज चेक कर आणि मग मला सांग की मोटर का बंद आहे.');
    expect(provider.assistantReply, contains('व्होल्टेज सामान्य आहे'));
    expect(provider.assistantReply, contains('स्टार्टर किंवा ओव्हरलोड रिले'));
  });

  testWidgets(
      'Floating chatbot button opens voice assistant sheet with text input and mic',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byType(FloatingChatbotButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('आवाज साहाय्यक'), findsOneWidget);
    expect(find.byIcon(Icons.translate_rounded), findsWidgets);
  });

  testWidgets('Floating chatbot button drags smoothly and snaps to left edge',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    final fabFinder = find.byType(FloatingChatbotButton);
    final startCenter = tester.getCenter(fabFinder);

    // Drag across screen toward the left side and release
    await tester.fling(fabFinder, const Offset(-300, -140), 900);
    await tester.pump(const Duration(milliseconds: 900));

    final endCenter = tester.getCenter(fabFinder);
    expect(endCenter.dx, lessThan(startCenter.dx / 2));
    expect(endCenter.dy, lessThan(startCenter.dy));
  });

  testWidgets('Schedule analog clock updates duration and saves new schedule',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
    await tester.pump(const Duration(milliseconds: 200));

    final initialCount = provider.schedules.length;
    await tester.tap(find.text('वेळापत्रक').last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('कालावधी: 4 तास'), findsOneWidget);
    await tester.tap(find.text('2–5 PM'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('कालावधी: 3 तास'), findsOneWidget);

    final saveBtn = find.text('वेळापत्रक सेव्ह आणि सक्रिय करा');
    final scheduleList = find
        .descendant(
          of: find.byType(ScheduleScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      saveBtn,
      250,
      scrollable: scheduleList,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(saveBtn);
    await tester.pump(const Duration(milliseconds: 300));

    expect(provider.schedules.length, initialCount + 1);
  });

  testWidgets('Splash screen advances to Login screen and OTP login opens dashboard',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = MotorProvider();
    await tester.pumpWidget(SmartMotorApp(motorProvider: provider));
    await tester.pump(const Duration(milliseconds: 200));

    // Splash renders
    expect(find.text('Loading...'), findsOneWidget);
    expect(find.text('UNICON AGRO CONTROLS'), findsOneWidget);

    // Advance past splash auto-timer
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pump(const Duration(milliseconds: 500));

    // Login screen renders
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login with OTP'), findsOneWidget);

    // Open OTP sheet and verify
    final otpBtn = find.text('Login with OTP');
    await tester.ensureVisible(otpBtn);
    await tester.tap(otpBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Verify & Continue'), findsOneWidget);

    await tester.tap(find.text('Verify & Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Dashboard is now shown
    expect(find.text('Main Pump'), findsOneWidget);
    expect(find.byType(FloatingChatbotButton), findsOneWidget);
  });

  testWidgets('Zero layout overflows across small phone, standard, large phone, and tablet',
      (WidgetTester tester) async {
    const sizes = <Size>[
      Size(320, 640), // Small phone
      Size(390, 844), // Standard phone
      Size(430, 932), // Large phone
      Size(800, 1280), // Tablet
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final provider = MotorProvider();
      await tester.pumpWidget(SmartMotorApp(motorProvider: provider, skipAuth: true));
      await tester.pump(const Duration(milliseconds: 200));

      // Verify all 5 tabs render cleanly with zero RenderFlex overflows
      for (final tab in ['मोटर्स', 'वेळापत्रक', 'विश्लेषण', 'प्रोफाइल', 'होम']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull,
            reason: 'Overflow on tab "$tab" at size $size');
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });
}
