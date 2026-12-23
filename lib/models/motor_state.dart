enum MotorStatus {
  off,
  running,
  warning,
}

enum AppLanguage {
  marathi('मराठी', 'mr'),
  english('English', 'en'),
  hindi('हिंदी', 'hi');

  final String displayName;
  final String code;
  const AppLanguage(this.displayName, this.code);
}

class MotorStateData {
  final bool isMotorOn;
  final bool isPowerAvailable;
  final bool isAutoStartEnabled;
  final double voltage;
  final bool waterDetected;
  final AppLanguage language;
  final String feedbackMessage;
  final bool isListening;

  const MotorStateData({
    this.isMotorOn = false,
    this.isPowerAvailable = true,
    this.isAutoStartEnabled = false,
    this.voltage = 415.0,
    this.waterDetected = false,
    this.language = AppLanguage.marathi,
    this.feedbackMessage = 'Tap to speak',
    this.isListening = false,
  });

  MotorStateData copyWith({
    bool? isMotorOn,
    bool? isPowerAvailable,
    bool? isAutoStartEnabled,
    double? voltage,
    bool? waterDetected,
    AppLanguage? language,
    String? feedbackMessage,
    bool? isListening,
  }) {
    return MotorStateData(
      isMotorOn: isMotorOn ?? this.isMotorOn,
      isPowerAvailable: isPowerAvailable ?? this.isPowerAvailable,
      isAutoStartEnabled: isAutoStartEnabled ?? this.isAutoStartEnabled,
      voltage: voltage ?? this.voltage,
      waterDetected: waterDetected ?? this.waterDetected,
      language: language ?? this.language,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      isListening: isListening ?? this.isListening,
    );
  }
}
