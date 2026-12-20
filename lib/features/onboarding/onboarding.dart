import 'package:shared_preferences/shared_preferences.dart';

/// Tanıtım yalnızca ilk açılışta gösterilir.
const onboardingDoneKey = 'onboarding.done';

bool onboardingDone(SharedPreferences prefs) =>
    prefs.getBool(onboardingDoneKey) ?? false;

Future<void> markOnboardingDone(SharedPreferences prefs) =>
    prefs.setBool(onboardingDoneKey, true);
