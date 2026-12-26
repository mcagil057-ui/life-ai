enum AiResponseStyle { concise, balanced, detailed }

class AppSettings {
  const AppSettings(
      {this.profileName = '', this.aiResponseStyle = AiResponseStyle.balanced});

  final String profileName;
  final AiResponseStyle aiResponseStyle;

  AppSettings copyWith(
          {String? profileName, AiResponseStyle? aiResponseStyle}) =>
      AppSettings(
        profileName: profileName ?? this.profileName,
        aiResponseStyle: aiResponseStyle ?? this.aiResponseStyle,
      );

  Map<String, Object?> toJson() => {
        'profileName': profileName,
        'aiResponseStyle': aiResponseStyle.name,
      };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
        profileName: json['profileName'] as String? ?? '',
        aiResponseStyle: AiResponseStyle.values.firstWhere(
          (item) => item.name == json['aiResponseStyle'],
          orElse: () => AiResponseStyle.balanced,
        ),
      );
}
