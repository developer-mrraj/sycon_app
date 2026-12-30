import '../models/motor_state.dart' show AppLanguage;

class AppStrings {
  final AppLanguage language;

  const AppStrings(this.language);

  static AppStrings of(AppLanguage language) => AppStrings(language);

  bool get isMarathi => language == AppLanguage.marathi;
  bool get isHindi => language == AppLanguage.hindi;
  bool get isEnglish => language == AppLanguage.english;

  // ── 1. App Header ───────────────────────────────────────────────
  String get appTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'स्मार्ट मोटर साहाय्यक';
      case AppLanguage.hindi:
        return 'स्मार्ट मोटर सहायक';
      case AppLanguage.english:
        return 'Smart Motor Assistant';
    }
  }

  String get appSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'साहाय्यक';
      case AppLanguage.hindi:
        return 'सहायक';
      case AppLanguage.english:
        return 'Assistant';
    }
  }

  String get notificationsTooltip {
    switch (language) {
      case AppLanguage.marathi:
        return 'सूचना केंद्र';
      case AppLanguage.hindi:
        return 'सूचना केंद्र';
      case AppLanguage.english:
        return 'Notifications';
    }
  }

  // ── 2. Greeting Header ──────────────────────────────────────────
  String get greetingTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'नमस्कार! मी कशी मदत करू?';
      case AppLanguage.hindi:
        return 'नमस्ते! मैं कैसे मदद कर सकता हूँ?';
      case AppLanguage.english:
        return 'Hello! How can I help?';
    }
  }

  String get greetingSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'तुमच्या पसंतीच्या भाषेत बोला किंवा आज्ञा द्या.';
      case AppLanguage.hindi:
        return 'अपनी पसंदीदा भाषा में बोलें या आदेश दें।';
      case AppLanguage.english:
        return 'Speak naturally in your preferred language.';
    }
  }

  // ── 3. Telemetry Card ───────────────────────────────────────────
  String get motorRunning {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर सुरू आहे';
      case AppLanguage.hindi:
        return 'मोटर चालू है';
      case AppLanguage.english:
        return 'MOTOR RUNNING';
    }
  }

  String get motorOff {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर बंद आहे';
      case AppLanguage.hindi:
        return 'मोटर बंद है';
      case AppLanguage.english:
        return 'MOTOR OFF';
    }
  }

  String get motorRunningSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'पाणी प्रवाह सुरू आहे · मोटर व्यवस्थित सुरू आहे';
      case AppLanguage.hindi:
        return 'पानी का बहाव जारी है · मोटर चल रही है';
      case AppLanguage.english:
        return 'Flowing water detected · Motor is running';
    }
  }

  String get motorOffSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर सध्या थांबलेली आहे (बंद). चालू करण्यासाठी टॅप करा.';
      case AppLanguage.hindi:
        return 'मोटर अभी बंद है। चालू करने के लिए टैप करें।';
      case AppLanguage.english:
        return 'The motor is currently stopped. Tap to start.';
    }
  }

  // ── 4. Auto-Start Card ──────────────────────────────────────────
  String get autoStartTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो-स्टार्ट मोड';
      case AppLanguage.hindi:
        return 'ऑटो-स्टार्ट मोड';
      case AppLanguage.english:
        return 'Auto-Start Mode';
    }
  }

  String get autoStartActiveTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो-स्टार्ट सक्रिय';
      case AppLanguage.hindi:
        return 'ऑटो-स्टार्ट सक्रिय';
      case AppLanguage.english:
        return 'Auto-Start Active';
    }
  }

  String get autoStartWaitingTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो-स्टार्ट (प्रतीक्षा)';
      case AppLanguage.hindi:
        return 'ऑटो-स्टार्ट (प्रतीक्षा)';
      case AppLanguage.english:
        return 'Auto-Start (Standby)';
    }
  }

  String get autoStartActiveSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज उपलब्ध आहे · मोटर आपोआप सुरू आहे';
      case AppLanguage.hindi:
        return 'बिजली उपलब्ध है · मोटर चालू है';
      case AppLanguage.english:
        return 'Power is available · Motor is running';
    }
  }

  String get autoStartWaitingSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज येताच मोटर आपोआप सुरू होईल (वीज प्रतीक्षा)';
      case AppLanguage.hindi:
        return 'बिजली आते ही मोटर अपने आप चालू होगी (प्रतीक्षा जारी)';
      case AppLanguage.english:
        return 'Motor will start automatically as soon as power returns';
    }
  }

  String get autoStartOffSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद · वीज आल्यावर मोटर आपोआप सुरू होणार नाही';
      case AppLanguage.hindi:
        return 'बंद · बिजली आने पर मोटर अपने आप चालू नहीं होगी';
      case AppLanguage.english:
        return 'Disabled · Motor will not start automatically';
    }
  }

  String get badgeActive {
    switch (language) {
      case AppLanguage.marathi:
        return 'सक्रिय';
      case AppLanguage.hindi:
        return 'सक्रिय';
      case AppLanguage.english:
        return 'ACTIVE';
    }
  }

  String get badgeArmed {
    switch (language) {
      case AppLanguage.marathi:
        return 'प्रतीक्षा';
      case AppLanguage.hindi:
        return 'प्रतीक्षा';
      case AppLanguage.english:
        return 'ARMED';
    }
  }

  String get badgeOff {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद';
      case AppLanguage.hindi:
        return 'बंद';
      case AppLanguage.english:
        return 'OFF';
    }
  }

  // ── 5. Quick Commands ───────────────────────────────────────────
  String get quickCommandsTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'जलद आज्ञा';
      case AppLanguage.hindi:
        return 'त्वरित आदेश';
      case AppLanguage.english:
        return 'Quick Commands';
    }
  }

  String get slideForMore {
    switch (language) {
      case AppLanguage.marathi:
        return 'आणखी पाहण्यासाठी सरकवा';
      case AppLanguage.hindi:
        return 'और देखने के लिए स्वाइप करें';
      case AppLanguage.english:
        return 'Slide for more';
    }
  }

  String get cmdStartMotor {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर चालू कर';
      case AppLanguage.hindi:
        return 'मोटर चालू करो';
      case AppLanguage.english:
        return 'Start Motor';
    }
  }

  String get cmdStopMotor {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर बंद कर';
      case AppLanguage.hindi:
        return 'मोटर बंद करो';
      case AppLanguage.english:
        return 'Stop Motor';
    }
  }

  String get cmdAutoStart {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो स्टार्ट (Auto-Start)';
      case AppLanguage.hindi:
        return 'ऑटो स्टार्ट (Auto-Start)';
      case AppLanguage.english:
        return 'Auto-Start Mode';
    }
  }

  String get cmdCheckPower {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज तपासा (Power)';
      case AppLanguage.hindi:
        return 'बिजली जांचें (Power)';
      case AppLanguage.english:
        return 'Check Power';
    }
  }

  String get cmdCheckWater {
    switch (language) {
      case AppLanguage.marathi:
        return 'पाणी तपासा';
      case AppLanguage.hindi:
        return 'पानी जांचें';
      case AppLanguage.english:
        return 'Check Water';
    }
  }

  String get cmdCheckVoltage {
    switch (language) {
      case AppLanguage.marathi:
        return 'व्होल्टेज तपासा';
      case AppLanguage.hindi:
        return 'वोल्टेज जांचें';
      case AppLanguage.english:
        return 'Check Voltage';
    }
  }

  String get cmdSetTimer {
    switch (language) {
      case AppLanguage.marathi:
        return 'टाइमर लावा';
      case AppLanguage.hindi:
        return 'टाइमर लगाएं';
      case AppLanguage.english:
        return 'Set Timer';
    }
  }

  // ── 6. Bottom Navigation Tabs ───────────────────────────────────
  String get tabAssistant {
    switch (language) {
      case AppLanguage.marathi:
        return 'साहाय्यक';
      case AppLanguage.hindi:
        return 'सहायक';
      case AppLanguage.english:
        return 'Assistant';
    }
  }

  String get tabHistory {
    switch (language) {
      case AppLanguage.marathi:
        return 'इतिहास';
      case AppLanguage.hindi:
        return 'इतिहास';
      case AppLanguage.english:
        return 'History';
    }
  }

  String get tabSettings {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेटिंग्ज';
      case AppLanguage.hindi:
        return 'सेटिंग्स';
      case AppLanguage.english:
        return 'Settings';
    }
  }

  // ── 7. Voice Assistant Sheet ────────────────────────────────────
  String get tapToSpeakOrType {
    switch (language) {
      case AppLanguage.marathi:
        return 'बोलण्यासाठी किंवा टाइप करण्यासाठी टॅप करा';
      case AppLanguage.hindi:
        return 'बोलने या टाइप करने के लिए टैप करें';
      case AppLanguage.english:
        return 'Tap to Speak or Type';
    }
  }

  String get voiceAssistantTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'आवाज साहाय्यक';
      case AppLanguage.hindi:
        return 'आवाज़ सहायक';
      case AppLanguage.english:
        return 'Voice Assistant';
    }
  }

  String get voiceAssistantSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'आवाज साहाय्यक · बोला किंवा टाइप करा';
      case AppLanguage.hindi:
        return 'आवाज़ सहायक · बोलें या टाइप करें';
      case AppLanguage.english:
        return 'Voice Assistant · Speak or Type';
    }
  }

  String get tapToSpeak {
    switch (language) {
      case AppLanguage.marathi:
        return 'बोलण्यासाठी टॅप करा';
      case AppLanguage.hindi:
        return 'बोलने के लिए टैप करें';
      case AppLanguage.english:
        return 'Tap to speak';
    }
  }

  String get listening {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऐकत आहे... कृपया बोला';
      case AppLanguage.hindi:
        return 'सुन रहा हूँ... कृपया बोलिए';
      case AppLanguage.english:
        return 'Listening... Speak now';
    }
  }

  String get typeCommandHint {
    switch (language) {
      case AppLanguage.marathi:
        return 'तुमची आज्ञा येथे टाइप करा...';
      case AppLanguage.hindi:
        return 'अपना आदेश यहाँ टाइप करें...';
      case AppLanguage.english:
        return 'Type your command here...';
    }
  }

  String get simulationModeNotice {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेशन मोड · प्रत्यक्ष मोटर जोडलेली नाही';
      case AppLanguage.hindi:
        return 'सिमुलेशन मोड · भौतिक मोटर जुड़ी नहीं है';
      case AppLanguage.english:
        return 'SIMULATION MODE · No physical motor connected';
    }
  }

  // ── 8. Safety Trip & Alerts ─────────────────────────────────────
  String get safetyTripTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सावधान! वीज खंडित · Safety Trip';
      case AppLanguage.hindi:
        return 'सावधान! बिजली बंद · Safety Trip';
      case AppLanguage.english:
        return 'SAFETY TRIP · Power Cut';
    }
  }

  // ── 9. Notifications Sheet ──────────────────────────────────────
  String get notificationCenterTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सूचना केंद्र';
      case AppLanguage.hindi:
        return 'सूचना केंद्र';
      case AppLanguage.english:
        return 'Notification Center';
    }
  }

  String notificationSubtitle(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count सूचना आणि सुरक्षा नोंदी';
      case AppLanguage.hindi:
        return '$count सूचनाएं एवं सुरक्षा लॉग';
      case AppLanguage.english:
        return '$count alerts & safety updates';
    }
  }

  String get clearAll {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व हटवा';
      case AppLanguage.hindi:
        return 'सभी हटाएं';
      case AppLanguage.english:
        return 'Clear All';
    }
  }

  String get noNotifications {
    switch (language) {
      case AppLanguage.marathi:
        return 'कोणतीही नवीन सूचना नाही';
      case AppLanguage.hindi:
        return 'कोई नई सूचना नहीं है';
      case AppLanguage.english:
        return 'No new notifications';
    }
  }

  String get noNotificationsSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व प्रणाली सुरळीत सुरू आहे';
      case AppLanguage.hindi:
        return 'सभी प्रणालियां सामान्य रूप से काम कर रही हैं';
      case AppLanguage.english:
        return 'All systems operating normally';
    }
  }

  // ── 10. History Screen ──────────────────────────────────────────
  String get auditHistoryTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑडिट इतिहास';
      case AppLanguage.hindi:
        return 'ऑडिट इतिहास';
      case AppLanguage.english:
        return 'Audit History';
    }
  }

  String get auditHistorySubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'नोंदणीकृत आज्ञा व सुरक्षितता नोंदी';
      case AppLanguage.hindi:
        return 'आदेश एवं सुरक्षा लॉग';
      case AppLanguage.english:
        return 'Command Log & Safety Events';
    }
  }

  String get filterAll {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व';
      case AppLanguage.hindi:
        return 'सभी';
      case AppLanguage.english:
        return 'All';
    }
  }

  String get filterTrips {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरक्षा ट्रिप';
      case AppLanguage.hindi:
        return 'सुरक्षा ट्रिप';
      case AppLanguage.english:
        return 'Safety Trips';
    }
  }

  String get filterCommands {
    switch (language) {
      case AppLanguage.marathi:
        return 'आज्ञा';
      case AppLanguage.hindi:
        return 'आदेश';
      case AppLanguage.english:
        return 'Commands';
    }
  }

  String get noEventsRecorded {
    switch (language) {
      case AppLanguage.marathi:
        return 'कोणतीही नोंद उपलब्ध नाही';
      case AppLanguage.hindi:
        return 'कोई घटना दर्ज नहीं है';
      case AppLanguage.english:
        return 'No events recorded';
    }
  }

  String get clearHistoryPrompt {
    switch (language) {
      case AppLanguage.marathi:
        return 'तुम्हाला सर्व इतिहास हटवायचा आहे का?';
      case AppLanguage.hindi:
        return 'क्या आप सारा इतिहास साफ़ करना चाहते हैं?';
      case AppLanguage.english:
        return 'Are you sure you want to clear all history?';
    }
  }

  String get cancel {
    switch (language) {
      case AppLanguage.marathi:
        return 'रद्द करा';
      case AppLanguage.hindi:
        return 'रद्द करें';
      case AppLanguage.english:
        return 'Cancel';
    }
  }

  String get confirmClear {
    switch (language) {
      case AppLanguage.marathi:
        return 'हटवा';
      case AppLanguage.hindi:
        return 'साफ़ करें';
      case AppLanguage.english:
        return 'Clear';
    }
  }

  // ── 11. Settings Screen ─────────────────────────────────────────
  String get settingsHeader {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेटिंग्ज आणि सर्व्हर रचना';
      case AppLanguage.hindi:
        return 'सेटिंग्स और सर्वर कॉन्फ़िगरेशन';
      case AppLanguage.english:
        return 'Settings & Backend Configuration';
    }
  }

  String get languageSectionHeader {
    switch (language) {
      case AppLanguage.marathi:
        return 'ॲपची भाषा निवडा';
      case AppLanguage.hindi:
        return 'ऐप की भाषा चुनें';
      case AppLanguage.english:
        return 'Select App Language';
    }
  }

  String get serverSectionHeader {
    switch (language) {
      case AppLanguage.marathi:
        return 'बॅकएंड सर्व्हर URL';
      case AppLanguage.hindi:
        return 'बैकएंड सर्वर URL';
      case AppLanguage.english:
        return 'Backend Server URL';
    }
  }

  String get save {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेव्ह करा';
      case AppLanguage.hindi:
        return 'सहेजें';
      case AppLanguage.english:
        return 'Save';
    }
  }

  String get simulatorControlsHeader {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेटर नियंत्रणे (Simulator Controls)';
      case AppLanguage.hindi:
        return 'सिमुलेटर नियंत्रण (Simulator Controls)';
      case AppLanguage.english:
        return 'Simulator Controls (POST /config)';
    }
  }

  String get simulatedPowerTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेटेड ३-फेज वीज पुरवठा';
      case AppLanguage.hindi:
        return 'सिमुलेटेड 3-फेज बिजली आपूर्ति';
      case AppLanguage.english:
        return 'Simulated 3-Phase Power';
    }
  }

  String get powerAvailableSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज पुरवठा: उपलब्ध (४१५V सामान्य)';
      case AppLanguage.hindi:
        return 'बिजली आपूर्ति: उपलब्ध (415V सामान्य)';
      case AppLanguage.english:
        return 'Grid Power: AVAILABLE (415V)';
    }
  }

  String get powerUnavailableSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज पुरवठा: खंडित (पावर कट)';
      case AppLanguage.hindi:
        return 'बिजली आपूर्ति: बंद (पावर कट)';
      case AppLanguage.english:
        return 'Grid Power: UNAVAILABLE (Power Cut)';
    }
  }

  String get autoCycleTitle {
    switch (language) {
      case AppLanguage.marathi:
        return '३० सेकंद ऑटो-सायकल चक्र';
      case AppLanguage.hindi:
        return '30 सेकंड ऑटो-साइकिल लूप';
      case AppLanguage.english:
        return '30s Auto-Cycle Loop';
    }
  }

  String autoCycleSubtitle(int seconds) {
    switch (language) {
      case AppLanguage.marathi:
        return 'दर ३० सेकंदांनी वीज आपोआप बदलते (पुढील बदल: $seconds सेकंद)';
      case AppLanguage.hindi:
        return 'हर 30 सेकंड में बिजली बदलती है (अगला: $seconds से)';
      case AppLanguage.english:
        return 'Alternates power automatically every 30s (Next: ${seconds}s)';
    }
  }

  String get autoStartSettingTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो-स्टार्ट मोड (Auto-Start)';
      case AppLanguage.hindi:
        return 'ऑटो-स्टार्ट मोड (Auto-Start)';
      case AppLanguage.english:
        return 'Auto-Start Mode';
    }
  }

  String get autoStartSettingActive {
    switch (language) {
      case AppLanguage.marathi:
        return 'सक्रिय: वीज उपलब्ध आहे, मोटर सुरू आहे';
      case AppLanguage.hindi:
        return 'सक्रिय: बिजली उपलब्ध है, मोटर चल रही है';
      case AppLanguage.english:
        return 'Armed & Active: Power is ON, Motor is RUNNING';
    }
  }

  String get autoStartSettingWaiting {
    switch (language) {
      case AppLanguage.marathi:
        return 'प्रतीक्षा: वीज येताच मोटर आपोआप सुरू होईल';
      case AppLanguage.hindi:
        return 'प्रतीक्षा: बिजली आते ही मोटर अपने आप चालू होगी';
      case AppLanguage.english:
        return 'Armed & Standby: Waiting for power to start motor';
    }
  }

  String get autoStartSettingOff {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद: वीज आल्यावर मोटर आपोआप सुरू होणार नाही';
      case AppLanguage.hindi:
        return 'बंद: बिजली आने पर मोटर अपने आप चालू नहीं होगी';
      case AppLanguage.english:
        return 'Disabled: Motor will not auto-start when power returns';
    }
  }

  String get ttsTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'आवाज ऑडिओ उत्तरे (TTS)';
      case AppLanguage.hindi:
        return 'आवाज़ ऑडियो उत्तर (TTS)';
      case AppLanguage.english:
        return 'Voice Audio Responses (TTS)';
    }
  }

  String get ttsSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'मराठी, हिंदी आणि इंग्रजीत उत्तर ऐकवा';
      case AppLanguage.hindi:
        return 'मराठी, हिंदी और अंग्रेजी में उत्तर सुनाएं';
      case AppLanguage.english:
        return 'Speaks Marathi, Hindi, and English replies using TTS';
    }
  }

  String get speakingSpeed {
    switch (language) {
      case AppLanguage.marathi:
        return 'बोलण्याचा वेग (Speed)';
      case AppLanguage.hindi:
        return 'बोलने की गति (Speed)';
      case AppLanguage.english:
        return 'Speaking Speed';
    }
  }

  String get speedSlow {
    switch (language) {
      case AppLanguage.marathi:
        return 'हळू व स्पष्ट';
      case AppLanguage.hindi:
        return 'धीमी व स्पष्ट';
      case AppLanguage.english:
        return 'Slow';
    }
  }

  String get speedNormal {
    switch (language) {
      case AppLanguage.marathi:
        return 'मध्यम';
      case AppLanguage.hindi:
        return 'सामान्य';
      case AppLanguage.english:
        return 'Normal';
    }
  }

  String get speedFast {
    switch (language) {
      case AppLanguage.marathi:
        return 'जलद';
      case AppLanguage.hindi:
        return 'तेज़';
      case AppLanguage.english:
        return 'Fast';
    }
  }

  String get testVoiceButton {
    switch (language) {
      case AppLanguage.marathi:
        return 'आवाज तपासा (Test Voice)';
      case AppLanguage.hindi:
        return 'आवाज़ टेस्ट करें';
      case AppLanguage.english:
        return 'Test Voice Output';
    }
  }

  String get resetSimulatorButton {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेटर रीसेट करा (Reset)';
      case AppLanguage.hindi:
        return 'सिमुलेटर रीसेट करें';
      case AppLanguage.english:
        return 'Reset Simulation to Default';
    }
  }

  // ── 12. Profile Modal ───────────────────────────────────────────
  String get farmerProfileTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'स्मार्ट शेतकरी प्रोफाइल';
      case AppLanguage.hindi:
        return 'स्मार्ट किसान प्रोफ़ाइल';
      case AppLanguage.english:
        return 'Smart Farmer Profile';
    }
  }

  String get pumpControllerLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'पंप नियंत्रक #१ (शेती विहीर)';
      case AppLanguage.hindi:
        return 'पंप कंट्रोलर #1 (खेत कुआं)';
      case AppLanguage.english:
        return 'Pump Controller #1 (Farm Well)';
    }
  }

  String get onlineStatus {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व्हर सक्रिय';
      case AppLanguage.hindi:
        return 'सर्वर सक्रिय';
      case AppLanguage.english:
        return 'Connected';
    }
  }

  String get offlineStatus {
    switch (language) {
      case AppLanguage.marathi:
        return 'लोकल मोड';
      case AppLanguage.hindi:
        return 'लोकल मोड';
      case AppLanguage.english:
        return 'Offline';
    }
  }

  String get close {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद करा';
      case AppLanguage.hindi:
        return 'बंद करें';
      case AppLanguage.english:
        return 'Close';
    }
  }

  // ── 13. Multi-Session & Scenario Testing Sandbox ────────────────
  String get sessionIdTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'डिव्हाइस सत्र आयडी (X-Session-ID)';
      case AppLanguage.hindi:
        return 'डिवाइस सत्र आईडी (X-Session-ID)';
      case AppLanguage.english:
        return 'Device Session ID (X-Session-ID)';
    }
  }

  String get sessionIdSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'प्रत्येक फोनचे सिम्युलेशन स्वतंत्र ठेवते (Multi-Phone Isolation)';
      case AppLanguage.hindi:
        return 'हर फोन का सिमुलेशन पूरी तरह अलग रखता है';
      case AppLanguage.english:
        return 'Isolates this phone completely from others on the backend';
    }
  }

  String get regenerateSessionButton {
    switch (language) {
      case AppLanguage.marathi:
        return 'नवीन सत्र आयडी तयार करा (New ID)';
      case AppLanguage.hindi:
        return 'नया सत्र आईडी बनाएं (New ID)';
      case AppLanguage.english:
        return 'Regenerate Session ID';
    }
  }

  String get scenarioSandboxTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेशन परिदृश्य चाचणी (V01 ते V15)';
      case AppLanguage.hindi:
        return 'सिमुलेशन परिदृश्य परीक्षण (V01 से V15)';
      case AppLanguage.english:
        return 'Scenario Testing Sandbox (V01–V15)';
    }
  }

  String get scenarioSandboxSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'कोणतीही फेज व व्होल्टेज स्थिती एका टॅपमध्ये लागू करा';
      case AppLanguage.hindi:
        return 'किसी भी फेज और वोल्टेज स्थिति को एक टैप में लागू करें';
      case AppLanguage.english:
        return 'Inject any 3-phase or motor fault scenario with 1 tap';
    }
  }

  String get currentScenarioLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सध्याचे परिदृश्य';
      case AppLanguage.hindi:
        return 'वर्तमान परिदृश्य';
      case AppLanguage.english:
        return 'Current Scenario';
    }
  }

  String get phaseSupplyTitle {
    switch (language) {
      case AppLanguage.marathi:
        return '३-फेज वीज पुरवठा (3-Phase Supply)';
      case AppLanguage.hindi:
        return '३-फेज बिजली आपूर्ति (3-Phase Supply)';
      case AppLanguage.english:
        return '3-Phase Electrical Supply';
    }
  }

  String get voltageImbalanceLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'व्होल्टेज असंतुलन (NEMA Imbalance)';
      case AppLanguage.hindi:
        return 'वोल्टेज असंतुलन (NEMA Imbalance)';
      case AppLanguage.english:
        return 'Voltage Imbalance (NEMA)';
    }
  }

  String get simulationBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'सिम्युलेशन';
      case AppLanguage.hindi:
        return 'सिमुलेशन';
      case AppLanguage.english:
        return 'SIMULATION';
    }
  }

  // ── 14. UNICON AGRO 5-Tab Navigation & Screens ───────────────────
  String get navHome {
    switch (language) {
      case AppLanguage.marathi:
        return 'होम';
      case AppLanguage.hindi:
        return 'होम';
      case AppLanguage.english:
        return 'Home';
    }
  }

  String get navMotors {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर्स';
      case AppLanguage.hindi:
        return 'मोटर्स';
      case AppLanguage.english:
        return 'Motors';
    }
  }

  String get navSchedules {
    switch (language) {
      case AppLanguage.marathi:
        return 'वेळापत्रक';
      case AppLanguage.hindi:
        return 'शेड्यूल';
      case AppLanguage.english:
        return 'Schedules';
    }
  }

  String get navAnalytics {
    switch (language) {
      case AppLanguage.marathi:
        return 'विश्लेषण';
      case AppLanguage.hindi:
        return 'विश्लेषण';
      case AppLanguage.english:
        return 'Analytics';
    }
  }

  String get navProfile {
    switch (language) {
      case AppLanguage.marathi:
        return 'प्रोफाइल';
      case AppLanguage.hindi:
        return 'प्रोफ़ाइल';
      case AppLanguage.english:
        return 'Profile';
    }
  }

  String get farmDashboardEyebrow {
    switch (language) {
      case AppLanguage.marathi:
        return 'फार्म डॅशबोर्ड';
      case AppLanguage.hindi:
        return 'फ़ार्म डैशबोर्ड';
      case AppLanguage.english:
        return 'FARM DASHBOARD';
    }
  }

  String get farmTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'पूर्व शेत फार्म';
      case AppLanguage.hindi:
        return 'ईस्ट फ़ील्ड फ़ार्म';
      case AppLanguage.english:
        return 'East Field Farm';
    }
  }

  String get startBtn {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरू';
      case AppLanguage.hindi:
        return 'चालू';
      case AppLanguage.english:
        return 'Start';
    }
  }

  String get stopBtn {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद';
      case AppLanguage.hindi:
        return 'बंद';
      case AppLanguage.english:
        return 'Stop';
    }
  }

  String get timedRunBtn {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो-स्टार्ट';
      case AppLanguage.hindi:
        return 'ऑटो-स्टार्ट';
      case AppLanguage.english:
        return 'Auto-Start';
    }
  }

  String get resetFaultBtn {
    switch (language) {
      case AppLanguage.marathi:
        return 'रीसेट';
      case AppLanguage.hindi:
        return 'रीसेट';
      case AppLanguage.english:
        return 'Reset';
    }
  }

  String get createScheduleTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'नवीन वेळापत्रक तयार करा';
      case AppLanguage.hindi:
        return 'नया शेड्यूल बनाएं';
      case AppLanguage.english:
        return 'Create Schedule';
    }
  }

  String get saveScheduleBtn {
    switch (language) {
      case AppLanguage.marathi:
        return 'वेळापत्रक सेव्ह आणि सक्रिय करा';
      case AppLanguage.hindi:
        return 'शेड्यूल सेव और सक्रिय करें';
      case AppLanguage.english:
        return 'SAVE & ACTIVATE SCHEDULE';
    }
  }

  String get motorProtectionTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर सुरक्षा';
      case AppLanguage.hindi:
        return 'मोटर सुरक्षा';
      case AppLanguage.english:
        return 'Motor Protection';
    }
  }

  // ── 15. Home Telemetry & Status Labels (Full Bilingual Polish) ──
  String get borewellSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'बोरवेल सेक्टर ४ • ३-फेज';
      case AppLanguage.hindi:
        return 'बोरवेल सेक्टर ४ • ३-फेज';
      case AppLanguage.english:
        return 'Borewell Sector 4 • 3-Phase';
    }
  }

  String get liveApiLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'लाईव्ह API';
      case AppLanguage.hindi:
        return 'लाइव API';
      case AppLanguage.english:
        return 'Live API';
    }
  }

  String get localSimLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'लोकल सिम';
      case AppLanguage.hindi:
        return 'लोकल सिम';
      case AppLanguage.english:
        return 'Local Sim';
    }
  }

  String get standbyLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'स्टँडबाय';
      case AppLanguage.hindi:
        return 'स्टैंडबाय';
      case AppLanguage.english:
        return 'Standby';
    }
  }

  String get oneRunningLabel {
    switch (language) {
      case AppLanguage.marathi:
        return '१ सुरू आहे';
      case AppLanguage.hindi:
        return '१ चालू है';
      case AppLanguage.english:
        return '1 Running';
    }
  }

  String get nextLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'पुढील';
      case AppLanguage.hindi:
        return 'अगला';
      case AppLanguage.english:
        return 'Next';
    }
  }

  String get cycleLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सायकल';
      case AppLanguage.hindi:
        return 'चक्र';
      case AppLanguage.english:
        return 'Cycle';
    }
  }

  String get phaseWord {
    switch (language) {
      case AppLanguage.marathi:
        return 'फेज';
      case AppLanguage.hindi:
        return 'फेज';
      case AppLanguage.english:
        return 'Phase';
    }
  }

  String get powerCutShort {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज खंडित';
      case AppLanguage.hindi:
        return 'बिजली बंद';
      case AppLanguage.english:
        return 'POWER CUT';
    }
  }

  String get powerOnLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज चालू';
      case AppLanguage.hindi:
        return 'बिजली चालू';
      case AppLanguage.english:
        return 'POWER ON';
    }
  }

  String get voltageLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'व्होल्टेज';
      case AppLanguage.hindi:
        return 'वोल्टेज';
      case AppLanguage.english:
        return 'Voltage';
    }
  }

  String get avgPerPhaseLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सरासरी/फेज';
      case AppLanguage.hindi:
        return 'औसत/फेज';
      case AppLanguage.english:
        return 'Avg/Phase';
    }
  }

  String get cutOffLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज बंद';
      case AppLanguage.hindi:
        return 'कट ऑफ';
      case AppLanguage.english:
        return 'Cut Off';
    }
  }

  String get currentLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'करंट';
      case AppLanguage.hindi:
        return 'करंट';
      case AppLanguage.english:
        return 'Current';
    }
  }

  String loadPctLabel(int pct) {
    switch (language) {
      case AppLanguage.marathi:
        return 'लोड $pct%';
      case AppLanguage.hindi:
        return 'लोड $pct%';
      case AppLanguage.english:
        return 'Load $pct%';
    }
  }

  String get freqLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'फ्रिक्वेन्सी';
      case AppLanguage.hindi:
        return 'फ़्रीक्वेंसी';
      case AppLanguage.english:
        return 'Freq';
    }
  }

  String get tempLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'तापमान';
      case AppLanguage.hindi:
        return 'तापमान';
      case AppLanguage.english:
        return 'Temp';
    }
  }

  String get normalLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सामान्य';
      case AppLanguage.hindi:
        return 'सामान्य';
      case AppLanguage.english:
        return 'Normal';
    }
  }

  String faultCountLabel(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count दोष';
      case AppLanguage.hindi:
        return '$count दोष';
      case AppLanguage.english:
        return '$count Fault';
    }
  }

  // ── 16. Profile Screen Labels ───────────────────────────────────
  String get profileActiveBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'सक्रिय';
      case AppLanguage.hindi:
        return 'सक्रिय';
      case AppLanguage.english:
        return 'Active';
    }
  }

  String get profileLocalBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'लोकल';
      case AppLanguage.hindi:
        return 'लोकल';
      case AppLanguage.english:
        return 'Local';
    }
  }

  String get farmLocationLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'शेताचे ठिकाण';
      case AppLanguage.hindi:
        return 'खेत का स्थान';
      case AppLanguage.english:
        return 'FARM LOCATION';
    }
  }

  String get sessionIdShortLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेशन आयडी';
      case AppLanguage.hindi:
        return 'सेशन आईडी';
      case AppLanguage.english:
        return 'SESSION ID';
    }
  }

  String get protectionHubSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'ड्राय-रन, ओव्हरलोड, व्होल्टेज व फेज सुरक्षा तपासा';
      case AppLanguage.hindi:
        return 'ड्राई-रन, ओवरलोड, वोल्टेज और फेज सुरक्षा देखें';
      case AppLanguage.english:
        return 'Monitor dry-run, overload, voltage & phase faults';
    }
  }

  String get guardsBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरक्षा';
      case AppLanguage.hindi:
        return 'सुरक्षा';
      case AppLanguage.english:
        return 'Guards';
    }
  }

  String get preferencesSectionTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'प्राधान्ये आणि आवाज';
      case AppLanguage.hindi:
        return 'प्राथमिकताएं और आवाज़';
      case AppLanguage.english:
        return 'PREFERENCES & VOICE';
    }
  }

  String get appLanguageLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'अॅपची भाषा';
      case AppLanguage.hindi:
        return 'ऐप की भाषा';
      case AppLanguage.english:
        return 'App Language';
    }
  }

  String get backendConnectedLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व्हर जोडलेला आहे (ऑनलाईन)';
      case AppLanguage.hindi:
        return 'सर्वर जुड़ा हुआ है (ऑनलाइन)';
      case AppLanguage.english:
        return 'Go Backend Connected (200 OK)';
    }
  }

  String get backendOfflineLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑफलाईन (लोकल सिम्युलेटर मोड)';
      case AppLanguage.hindi:
        return 'ऑफ़लाइन (लोकल सिम्युलेटर मोड)';
      case AppLanguage.english:
        return 'Offline (Local Simulator Mode)';
    }
  }

  String get logoutBtnLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'लॉग आउट करा';
      case AppLanguage.hindi:
        return 'लॉग आउट करें';
      case AppLanguage.english:
        return 'Log Out of UNICON AGRO CONTROLS';
    }
  }

  // ── 17. Analytics Screen Labels ─────────────────────────────────
  String get analyticsRunningShort {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरू';
      case AppLanguage.hindi:
        return 'चालू';
      case AppLanguage.english:
        return 'RUNNING';
    }
  }

  String get analyticsOffShort {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद';
      case AppLanguage.hindi:
        return 'बंद';
      case AppLanguage.english:
        return 'OFF';
    }
  }

  String get analyticsBorewellLine {
    switch (language) {
      case AppLanguage.marathi:
        return 'पूर्व शेत बोरवेल • सेक्टर ४';
      case AppLanguage.hindi:
        return 'ईस्ट फ़ील्ड बोरवेल • सेक्टर ४';
      case AppLanguage.english:
        return 'East Field Borewell • Sector 4';
    }
  }

  String get liveBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'लाईव्ह';
      case AppLanguage.hindi:
        return 'लाइव';
      case AppLanguage.english:
        return 'Live';
    }
  }

  String get autoModeActiveLine {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो मोड: सक्रिय';
      case AppLanguage.hindi:
        return 'ऑटो मोड: सक्रिय';
      case AppLanguage.english:
        return 'Auto Mode: Active';
    }
  }

  String get autoModeOffLine {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑटो मोड: बंद';
      case AppLanguage.hindi:
        return 'ऑटो मोड: बंद';
      case AppLanguage.english:
        return 'Auto Mode: Off';
    }
  }

  String cycleTimerLine(int seconds) {
    switch (language) {
      case AppLanguage.marathi:
        return 'सायकल टाइमर: $seconds से';
      case AppLanguage.hindi:
        return 'सायकल टाइमर: $seconds से';
      case AppLanguage.english:
        return 'Cycle timer: ${seconds}s';
    }
  }

  String get rangeToday {
    switch (language) {
      case AppLanguage.marathi:
        return 'आज';
      case AppLanguage.hindi:
        return 'आज';
      case AppLanguage.english:
        return 'Today';
    }
  }

  String get range7Days {
    switch (language) {
      case AppLanguage.marathi:
        return 'मागील ७ दिवस';
      case AppLanguage.hindi:
        return 'पिछले ७ दिन';
      case AppLanguage.english:
        return 'Last 7 Days';
    }
  }

  String get range30Days {
    switch (language) {
      case AppLanguage.marathi:
        return 'मागील ३० दिवस';
      case AppLanguage.hindi:
        return 'पिछले ३० दिन';
      case AppLanguage.english:
        return 'Last 30 Days';
    }
  }

  String get commandsLoggedLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'नोंदवलेल्या आज्ञा';
      case AppLanguage.hindi:
        return 'दर्ज आदेश';
      case AppLanguage.english:
        return 'Commands Logged';
    }
  }

  String startsRecordedLabel(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count वेळा सुरू';
      case AppLanguage.hindi:
        return '$count बार चालू';
      case AppLanguage.english:
        return '$count starts recorded';
    }
  }

  String get safetyTripsLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरक्षा ट्रिप्स';
      case AppLanguage.hindi:
        return 'सुरक्षा ट्रिप्स';
      case AppLanguage.english:
        return 'Safety Trips';
    }
  }

  String get outageActiveLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज खंडित आहे';
      case AppLanguage.hindi:
        return 'बिजली बंद है';
      case AppLanguage.english:
        return 'Outage active';
    }
  }

  String get autoProtectedLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'आपोआप सुरक्षित';
      case AppLanguage.hindi:
        return 'स्वतः सुरक्षित';
      case AppLanguage.english:
        return 'Auto-protected';
    }
  }

  String get liveCurrentLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सध्याचा करंट';
      case AppLanguage.hindi:
        return 'वर्तमान करंट';
      case AppLanguage.english:
        return 'Live Current';
    }
  }

  String freqShortLine(double hz) {
    switch (language) {
      case AppLanguage.marathi:
        return 'फ्रिक्वेन्सी: ${hz.toStringAsFixed(1)} Hz';
      case AppLanguage.hindi:
        return 'फ़्रीक्वेंसी: ${hz.toStringAsFixed(1)} Hz';
      case AppLanguage.english:
        return 'Freq: ${hz.toStringAsFixed(1)} Hz';
    }
  }

  String get phasesHealthyLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'चांगले फेज';
      case AppLanguage.hindi:
        return 'सही फेज';
      case AppLanguage.english:
        return 'Phases Healthy';
    }
  }

  String imbalanceLine(double pct) {
    switch (language) {
      case AppLanguage.marathi:
        return 'असंतुलन ${pct.toStringAsFixed(1)}%';
      case AppLanguage.hindi:
        return 'असंतुलन ${pct.toStringAsFixed(1)}%';
      case AppLanguage.english:
        return 'Imbalance ${pct.toStringAsFixed(1)}%';
    }
  }

  String get threePhasePowerHealthTitle {
    switch (language) {
      case AppLanguage.marathi:
        return '३-फेज वीज स्थिती';
      case AppLanguage.hindi:
        return '३-फेज बिजली स्थिति';
      case AppLanguage.english:
        return '3-Phase Power Health';
    }
  }

  String get threePhasePowerHealthSub {
    switch (language) {
      case AppLanguage.marathi:
        return 'इनकमिंग ग्रिड व्होल्टेज व संतुलन';
      case AppLanguage.hindi:
        return 'इनकमिंग ग्रिड वोल्टेज और संतुलन';
      case AppLanguage.english:
        return 'Incoming grid voltages & balance';
    }
  }

  String get balancedBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'संतुलित';
      case AppLanguage.hindi:
        return 'संतुलित';
      case AppLanguage.english:
        return 'Balanced';
    }
  }

  String get checkBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'तपासा';
      case AppLanguage.hindi:
        return 'जांचें';
      case AppLanguage.english:
        return 'Check';
    }
  }

  String phaseTitle(String phase) {
    switch (language) {
      case AppLanguage.marathi:
        return 'फेज $phase';
      case AppLanguage.hindi:
        return 'फेज $phase';
      case AppLanguage.english:
        return 'PHASE $phase';
    }
  }

  String phaseStatusLocalized(String rawStatus) {
    final s = rawStatus.toUpperCase();
    switch (language) {
      case AppLanguage.marathi:
        if (s == 'MISSING') return 'गहाळ';
        if (s == 'LOW') return 'कमी';
        if (s == 'HIGH') return 'जास्त';
        return 'सामान्य';
      case AppLanguage.hindi:
        if (s == 'MISSING') return 'ग़ायब';
        if (s == 'LOW') return 'कम';
        if (s == 'HIGH') return 'ज़्यादा';
        return 'सामान्य';
      case AppLanguage.english:
        return s;
    }
  }

  String get powerCutBannerAnalytics {
    switch (language) {
      case AppLanguage.marathi:
        return 'वीज खंडित — तिन्ही फेजवर 0V आहे';
      case AppLanguage.hindi:
        return 'बिजली बंद — तीनों फेज पर 0V है';
      case AppLanguage.english:
        return 'Power cut detected — 0V across all 3 phases';
    }
  }

  String nemaUnbalanceBanner(double pct) {
    switch (language) {
      case AppLanguage.marathi:
        return 'NEMA व्होल्टेज असंतुलन: ${pct.toStringAsFixed(1)}% (सुरक्षित मर्यादा ≤ 5%)';
      case AppLanguage.hindi:
        return 'NEMA वोल्टेज असंतुलन: ${pct.toStringAsFixed(1)}% (सुरक्षित सीमा ≤ 5%)';
      case AppLanguage.english:
        return 'NEMA voltage unbalance: ${pct.toStringAsFixed(1)}% (safe limit ≤ 5%)';
    }
  }

  String get weeklyActivityTitle {
    switch (language) {
      case AppLanguage.marathi:
        return '७ दिवसांच्या घडामोडी';
      case AppLanguage.hindi:
        return '७ दिनों की गतिविधियाँ';
      case AppLanguage.english:
        return '7-Day Activity Events';
    }
  }

  String get weeklyActivitySub {
    switch (language) {
      case AppLanguage.marathi:
        return 'दररोजच्या आज्ञा आणि सुरक्षा नोंदी';
      case AppLanguage.hindi:
        return 'प्रतिदिन आदेश और सुरक्षा घटनाएँ';
      case AppLanguage.english:
        return 'Commands & safety events per day';
    }
  }

  String totalCountBadge(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return 'एकूण $count';
      case AppLanguage.hindi:
        return 'कुल $count';
      case AppLanguage.english:
        return '$count total';
    }
  }

  String localizeWeekday(String label) {
    final key = label.trim().toLowerCase();
    switch (language) {
      case AppLanguage.marathi:
        switch (key) {
          case 'mon':
            return 'सोम';
          case 'tue':
            return 'मंगळ';
          case 'wed':
            return 'बुध';
          case 'thu':
            return 'गुरु';
          case 'fri':
            return 'शुक्र';
          case 'sat':
            return 'शनि';
          case 'sun':
            return 'रवि';
          case 'today':
            return 'आज';
          default:
            return label;
        }
      case AppLanguage.hindi:
        switch (key) {
          case 'mon':
            return 'सोम';
          case 'tue':
            return 'मंगल';
          case 'wed':
            return 'बुध';
          case 'thu':
            return 'गुरु';
          case 'fri':
            return 'शुक्र';
          case 'sat':
            return 'शनि';
          case 'sun':
            return 'रवि';
          case 'today':
            return 'आज';
          default:
            return label;
        }
      case AppLanguage.english:
        return label;
    }
  }

  String get autoProtectionGuardsTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'स्वयंचलित सुरक्षा रक्षक';
      case AppLanguage.hindi:
        return 'स्वचालित सुरक्षा गार्ड्स';
      case AppLanguage.english:
        return 'Auto Protection Guards';
    }
  }

  String get allSafeLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व सुरक्षित';
      case AppLanguage.hindi:
        return 'सब सुरक्षित';
      case AppLanguage.english:
        return 'All Safe';
    }
  }

  String get attentionLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'लक्ष द्या';
      case AppLanguage.hindi:
        return 'ध्यान दें';
      case AppLanguage.english:
        return 'Attention';
    }
  }

  String get overtempGuardLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'अति-तापमान सुरक्षा';
      case AppLanguage.hindi:
        return 'अति-तापमान सुरक्षा';
      case AppLanguage.english:
        return 'Overtemperature Guard';
    }
  }

  String get overloadGuardLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'ओव्हरलोड सुरक्षा';
      case AppLanguage.hindi:
        return 'ओवरलोड सुरक्षा';
      case AppLanguage.english:
        return 'Overload Protection';
    }
  }

  String get voltageGuardLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'व्होल्टेज मर्यादा सुरक्षा';
      case AppLanguage.hindi:
        return 'वोल्टेज सीमा सुरक्षा';
      case AppLanguage.english:
        return 'Voltage Range Guard';
    }
  }

  String get phaseFailureGuardLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'फेज फेल्युअर (SPP)';
      case AppLanguage.hindi:
        return 'फेज फेल्योर (SPP)';
      case AppLanguage.english:
        return 'Phase Failure (SPP)';
    }
  }

  String get okBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'ठीक';
      case AppLanguage.hindi:
        return 'ठीक';
      case AppLanguage.english:
        return 'OK';
    }
  }

  String get alertBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'इशारा';
      case AppLanguage.hindi:
        return 'अलर्ट';
      case AppLanguage.english:
        return 'ALERT';
    }
  }

  // ── 18. Home Lower Section (Quick Management & Recent Activity) ──
  String get viewPumpDetailsLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'पंप तपशील व तपासणी पहा';
      case AppLanguage.hindi:
        return 'पंप विवरण और जांच देखें';
      case AppLanguage.english:
        return 'View Pump Details & Diagnostics';
    }
  }

  String get quickManagementTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'जलद व्यवस्थापन';
      case AppLanguage.hindi:
        return 'त्वरित प्रबंधन';
      case AppLanguage.english:
        return 'QUICK MANAGEMENT';
    }
  }

  String get oneTapControlsLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'एक-टॅप नियंत्रणे';
      case AppLanguage.hindi:
        return 'एक-टैप नियंत्रण';
      case AppLanguage.english:
        return 'One-Tap Controls';
    }
  }

  String get allMotorsEyebrow {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व मोटर्स';
      case AppLanguage.hindi:
        return 'सभी मोटर्स';
      case AppLanguage.english:
        return 'All Motors';
    }
  }

  String get oneLiveUnitLabel {
    switch (language) {
      case AppLanguage.marathi:
        return '१ लाईव्ह युनिट';
      case AppLanguage.hindi:
        return '१ लाइव यूनिट';
      case AppLanguage.english:
        return '1 Live Unit';
    }
  }

  String activeCountLabel(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count सक्रिय';
      case AppLanguage.hindi:
        return '$count सक्रिय';
      case AppLanguage.english:
        return '$count Active';
    }
  }

  String get tapToConfigureLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेट करण्यासाठी टॅप करा';
      case AppLanguage.hindi:
        return 'सेट करने के लिए टैप करें';
      case AppLanguage.english:
        return 'Tap to configure';
    }
  }

  String get protectionEyebrow {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरक्षा';
      case AppLanguage.hindi:
        return 'सुरक्षा';
      case AppLanguage.english:
        return 'Protection';
    }
  }

  String alertCountTitle(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count इशारा';
      case AppLanguage.hindi:
        return '$count अलर्ट';
      case AppLanguage.english:
        return '$count Alert';
    }
  }

  String activeFaultsLabel(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count सक्रिय दोष';
      case AppLanguage.hindi:
        return '$count सक्रिय दोष';
      case AppLanguage.english:
        return '$count Active Faults';
    }
  }

  String eventsLoggedLabel(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return '$count नोंदी झाल्या';
      case AppLanguage.hindi:
        return '$count घटनाएं दर्ज';
      case AppLanguage.english:
        return '$count Events Logged';
    }
  }

  String get recentActivityTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'अलीकडील घडामोडी';
      case AppLanguage.hindi:
        return 'हाल की गतिविधियाँ';
      case AppLanguage.english:
        return 'Recent Activity';
    }
  }

  String get viewAllLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व पहा';
      case AppLanguage.hindi:
        return 'सभी देखें';
      case AppLanguage.english:
        return 'View All';
    }
  }

  String get noEventsHintText {
    switch (language) {
      case AppLanguage.marathi:
        return 'अद्याप कोणतीही नोंद नाही. सुरू/बंद बटण किंवा माईक वापरा.';
      case AppLanguage.hindi:
        return 'अभी कोई गतिविधि नहीं है। चालू/बंद या माइक बटन का उपयोग करें।';
      case AppLanguage.english:
        return 'No events recorded yet. Use Start/Stop or the floating mic button.';
    }
  }

  // ── 19. Motors Screen Labels ────────────────────────────────────
  String get myMotorsTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'माझ्या मोटर्स';
      case AppLanguage.hindi:
        return 'मेरी मोटर्स';
      case AppLanguage.english:
        return 'My Motors';
    }
  }

  String get oneLiveDeviceBadge {
    switch (language) {
      case AppLanguage.marathi:
        return '१ लाईव्ह उपकरण';
      case AppLanguage.hindi:
        return '१ लाइव डिवाइस';
      case AppLanguage.english:
        return '1 Live Device';
    }
  }

  String get motorsSubtitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'लाईव्ह IoT स्थिती व रिमोट स्टार्टर पॅनेल';
      case AppLanguage.hindi:
        return 'लाइव IoT स्थिति और रिमोट स्टार्टर पैनल';
      case AppLanguage.english:
        return 'Live IoT Telemetry & Remote Starter Panel';
    }
  }

  String get fleetOverviewTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'एकूण मोटर स्थिती';
      case AppLanguage.hindi:
        return 'सभी मोटर स्थिति';
      case AppLanguage.english:
        return 'FLEET STATUS OVERVIEW';
    }
  }

  String get onlineBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'ऑनलाईन';
      case AppLanguage.hindi:
        return 'ऑनलाइन';
      case AppLanguage.english:
        return 'ONLINE';
    }
  }

  String get alertActiveBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'इशारा सक्रिय';
      case AppLanguage.hindi:
        return 'अलर्ट सक्रिय';
      case AppLanguage.english:
        return 'ALERT ACTIVE';
    }
  }

  String get activeLoadStatLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सध्याचा लोड';
      case AppLanguage.hindi:
        return 'वर्तमान लोड';
      case AppLanguage.english:
        return 'ACTIVE LOAD';
    }
  }

  String get faultsStatLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'दोष';
      case AppLanguage.hindi:
        return 'दोष';
      case AppLanguage.english:
        return 'FAULTS';
    }
  }

  String perPhaseVolt(int v) {
    switch (language) {
      case AppLanguage.marathi:
        return '$v V/फेज';
      case AppLanguage.hindi:
        return '$v V/फेज';
      case AppLanguage.english:
        return '$v V/phase';
    }
  }

  String get searchMotorsHint {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर्स शोधा...';
      case AppLanguage.hindi:
        return 'मोटर्स खोजें...';
      case AppLanguage.english:
        return 'Search motors...';
    }
  }

  String get filterLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'फिल्टर';
      case AppLanguage.hindi:
        return 'फ़िल्टर';
      case AppLanguage.english:
        return 'Filter';
    }
  }

  String get filterAllLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व';
      case AppLanguage.hindi:
        return 'सभी';
      case AppLanguage.english:
        return 'All';
    }
  }

  String get filterRunningLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरू';
      case AppLanguage.hindi:
        return 'चालू';
      case AppLanguage.english:
        return 'Running';
    }
  }

  String get filterStoppedLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद';
      case AppLanguage.hindi:
        return 'बंद';
      case AppLanguage.english:
        return 'Stopped';
    }
  }

  String get filterFaultLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'दोष';
      case AppLanguage.hindi:
        return 'दोष';
      case AppLanguage.english:
        return 'Fault';
    }
  }

  String get faultCutBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'दोष / वीज बंद';
      case AppLanguage.hindi:
        return 'दोष / बिजली बंद';
      case AppLanguage.english:
        return 'FAULT / CUT';
    }
  }

  String get eastFieldBorewellLine {
    switch (language) {
      case AppLanguage.marathi:
        return 'पूर्व शेत फार्म · बोरवेल सेक्टर ४';
      case AppLanguage.hindi:
        return 'ईस्ट फ़ील्ड फ़ार्म · बोरवेल सेक्टर ४';
      case AppLanguage.english:
        return 'East Field Farm · Borewell Sector 4';
    }
  }

  String get diagnosticsBtnLabel {
    switch (language) {
      case AppLanguage.marathi:
        return 'तपासणी';
      case AppLanguage.hindi:
        return 'जांच';
      case AppLanguage.english:
        return 'Diagnostics';
    }
  }

  String get noMotorsMatchFilter {
    switch (language) {
      case AppLanguage.marathi:
        return 'या फिल्टरमध्ये मोटर सापडली नाही.';
      case AppLanguage.hindi:
        return 'इस फ़िल्टर से कोई मोटर मेल नहीं खाती।';
      case AppLanguage.english:
        return 'No motors match this filter.';
    }
  }

  String get motorProtectionHubTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'मोटर सुरक्षा केंद्र';
      case AppLanguage.hindi:
        return 'मोटर सुरक्षा केंद्र';
      case AppLanguage.english:
        return 'Motor Protection Hub';
    }
  }

  String get motorProtectionHubSub {
    switch (language) {
      case AppLanguage.marathi:
        return 'लाईव्ह ड्राय-रन, ओव्हरलोड, व्होल्टेज व फेज सुरक्षा स्थिती';
      case AppLanguage.hindi:
        return 'लाइव ड्राई-रन, ओवरलोड, वोल्टेज और फेज सुरक्षा स्थिति';
      case AppLanguage.english:
        return 'Live dry-run, overload, voltage & phase guard status';
    }
  }

  // ── 20. Schedules Screen Labels ─────────────────────────────────
  String get automatedTimerEyebrow {
    switch (language) {
      case AppLanguage.marathi:
        return 'स्वयंचलित टाइमर';
      case AppLanguage.hindi:
        return 'स्वचालित टाइमर';
      case AppLanguage.english:
        return 'AUTOMATED TIMER';
    }
  }

  String get scheduleTargetSub {
    switch (language) {
      case AppLanguage.marathi:
        return 'पूर्व शेत फार्म • ३-फेज लाईव्ह बॅकएंड';
      case AppLanguage.hindi:
        return 'ईस्ट फ़ील्ड फ़ार्म • ३-फेज लाइव बैकएंड';
      case AppLanguage.english:
        return 'East Field Farm • 3-Phase Live Backend';
    }
  }

  String get selectedBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'निवडलेले';
      case AppLanguage.hindi:
        return 'चयनित';
      case AppLanguage.english:
        return 'Selected';
    }
  }

  String get scheduleNameHint {
    switch (language) {
      case AppLanguage.marathi:
        return 'वेळापत्रकाचे नाव';
      case AppLanguage.hindi:
        return 'शेड्यूल का नाम';
      case AppLanguage.english:
        return 'Schedule name';
    }
  }

  String get setClockTimeTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'वेळ सेट करा';
      case AppLanguage.hindi:
        return 'समय सेट करें';
      case AppLanguage.english:
        return 'SET CLOCK TIME';
    }
  }

  String get setClockTimeSub {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरू व बंद वेळ सेट करण्यासाठी घड्याळावर टॅप किंवा ड्रॅग करा';
      case AppLanguage.hindi:
        return 'शुरू और बंद समय सेट करने के लिए घड़ी पर टैप या ड्रैग करें';
      case AppLanguage.english:
        return 'Tap or drag clock dial to set start & stop';
    }
  }

  String durationLabel(int hours) {
    switch (language) {
      case AppLanguage.marathi:
        return 'कालावधी: $hours तास';
      case AppLanguage.hindi:
        return 'अवधि: $hours घंटे';
      case AppLanguage.english:
        return 'Duration: ${hours}h 0m';
    }
  }

  String get startTimeTab {
    switch (language) {
      case AppLanguage.marathi:
        return '१. सुरू वेळ';
      case AppLanguage.hindi:
        return '१. शुरू समय';
      case AppLanguage.english:
        return '1. START TIME';
    }
  }

  String get stopTimeTab {
    switch (language) {
      case AppLanguage.marathi:
        return '२. बंद वेळ';
      case AppLanguage.hindi:
        return '२. बंद समय';
      case AppLanguage.english:
        return '2. STOP TIME';
    }
  }

  String get clockTipStart {
    switch (language) {
      case AppLanguage.marathi:
        return 'सुरू वेळ सेट करण्यासाठी घड्याळावर टॅप/ड्रॅग करा';
      case AppLanguage.hindi:
        return 'शुरू समय के लिए घड़ी पर टैप/ड्रैग करें';
      case AppLanguage.english:
        return 'Tap/drag on the clock to set START TIME';
    }
  }

  String get clockTipStop {
    switch (language) {
      case AppLanguage.marathi:
        return 'बंद वेळ सेट करण्यासाठी घड्याळावर टॅप/ड्रॅग करा';
      case AppLanguage.hindi:
        return 'बंद समय के लिए घड़ी पर टैप/ड्रैग करें';
      case AppLanguage.english:
        return 'Tap/drag on the clock to set STOP TIME';
    }
  }

  String get repeatDaysTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'पुन्हा चालणारे दिवस';
      case AppLanguage.hindi:
        return 'दोहराने के दिन';
      case AppLanguage.english:
        return 'Repeat Days';
    }
  }

  String get allDaysBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'सर्व दिवस';
      case AppLanguage.hindi:
        return 'सभी दिन';
      case AppLanguage.english:
        return 'All Days';
    }
  }

  String get clearDaysBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'दिवस काढा';
      case AppLanguage.hindi:
        return 'साफ़ करें';
      case AppLanguage.english:
        return 'Clear Days';
    }
  }

  String get activateImmediatelyTitle {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेव्ह करताच लगेच सुरू करा';
      case AppLanguage.hindi:
        return 'सेव करते ही तुरंत सक्रिय करें';
      case AppLanguage.english:
        return 'Activate Immediately on Save';
    }
  }

  String get activateImmediatelySub {
    switch (language) {
      case AppLanguage.marathi:
        return 'बॅकएंडशी जोडते आणि ऑटो-स्टार्ट सुरू करते';
      case AppLanguage.hindi:
        return 'बैकएंड से जुड़ता है और ऑटो-स्टार्ट चालू करता है';
      case AppLanguage.english:
        return 'Syncs with Go backend & enables Auto-Start';
    }
  }

  String savedSchedulesTitle(int count) {
    switch (language) {
      case AppLanguage.marathi:
        return 'सेव्ह केलेली वेळापत्रके ($count)';
      case AppLanguage.hindi:
        return 'सहेजे गए शेड्यूल ($count)';
      case AppLanguage.english:
        return 'Saved Schedules ($count)';
    }
  }

  String get localSyncBadge {
    switch (language) {
      case AppLanguage.marathi:
        return 'लोकल सिंक';
      case AppLanguage.hindi:
        return 'लोकल सिंक';
      case AppLanguage.english:
        return 'Local Sync';
    }
  }

  String get noSchedulesSaved {
    switch (language) {
      case AppLanguage.marathi:
        return 'अद्याप कोणतेही वेळापत्रक सेव्ह नाही.';
      case AppLanguage.hindi:
        return 'अभी कोई शेड्यूल सहेजा नहीं गया है।';
      case AppLanguage.english:
        return 'No schedules saved yet.';
    }
  }
}

