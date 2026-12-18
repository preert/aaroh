import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/locale_provider.dart';

/// Landing screen. Replaced by the paper-list flow in Phase 3.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
            tooltip: l10n.switchLanguageTooltip,
            icon: const Icon(Icons.translate),
          ),
        ],
      ),
      body: Center(child: Text(l10n.homeTagline)),
    );
  }
}
