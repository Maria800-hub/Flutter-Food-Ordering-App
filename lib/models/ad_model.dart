class AdConfig {
  final bool isEnabled;
  final int showAfterSeconds; // Show after X seconds
  final int showEveryMinutes; // Show every X minutes
  final int durationSeconds; // How long to show
  final String? customMessage; // Optional custom message
  final List<String> targetedScreens; // Which screens show ad

  AdConfig({
    this.isEnabled = true,
    this.showAfterSeconds = 10,
    this.showEveryMinutes = 5,
    this.durationSeconds = 5,
    this.customMessage,
    this.targetedScreens = const [],
  });

  factory AdConfig.fromMap(Map<String, dynamic> map) {
    return AdConfig(
      isEnabled: map['isEnabled'] ?? true,
      showAfterSeconds: map['showAfterSeconds'] ?? 10,
      showEveryMinutes: map['showEveryMinutes'] ?? 5,
      durationSeconds: map['durationSeconds'] ?? 5,
      customMessage: map['customMessage'],
      targetedScreens: List<String>.from(map['targetedScreens'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isEnabled': isEnabled,
      'showAfterSeconds': showAfterSeconds,
      'showEveryMinutes': showEveryMinutes,
      'durationSeconds': durationSeconds,
      'customMessage': customMessage,
      'targetedScreens': targetedScreens,
    };
  }
}
