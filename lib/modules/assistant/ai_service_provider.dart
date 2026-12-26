import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/ai_service.dart';
import '../../core/services/mock_ai_service.dart';
import '../settings/app_settings.dart';
import '../settings/settings_provider.dart';

/// The demo implementation is selected in one place for easy replacement.
final aiServiceProvider = Provider<AiService>((ref) {
  final settings = ref.watch(appSettingsProvider).asData?.value;
  return MockAiService(
    style: settings?.aiResponseStyle ?? AiResponseStyle.balanced,
  );
});
