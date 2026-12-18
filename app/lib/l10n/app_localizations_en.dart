// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Aaroh';

  @override
  String get homeTagline => 'Question papers, offline.';

  @override
  String get switchLanguageTooltip => 'Switch language';

  @override
  String get switchToGujarati => 'ગુજરાતી';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorHint => 'Restart the app — the problem was logged.';
}
