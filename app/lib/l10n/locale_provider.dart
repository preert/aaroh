import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected app locale; `null` follows the system setting.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  /// Switches between Gujarati and English (the two launch languages).
  void toggle() {
    state = state?.languageCode == 'gu'
        ? const Locale('en')
        : const Locale('gu');
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
