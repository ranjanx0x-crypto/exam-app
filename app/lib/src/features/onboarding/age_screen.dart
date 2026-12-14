import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';

/// One-time birth-date step after first sign-in.
class AgeScreen extends ConsumerStatefulWidget {
  const AgeScreen({super.key, this.today});

  /// Injectable clock for tests.
  final DateTime? today;

  @override
  ConsumerState<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends ConsumerState<AgeScreen> {
  DateTime? _date;
  bool _busy = false;
  String? _error;

  DateTime get _today => widget.today ?? DateTime.now();

  Future<void> _pick() async {
    final today = _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(today.year - 16, 1, 1),
      firstDate: DateTime(today.year - 100),
      lastDate: DateTime(today.year - 5, today.month, today.day),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    if (_date == null || uid == null) {
      setState(() => _error = l10n.ageInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .saveBirthDate(uid, _date!, today: _today);
      // Router redirect moves on once the profile stream updates.
    } catch (_) {
      if (mounted) setState(() => _error = l10n.saveFailedRetry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ageTitle),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.ageBody),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const Key('age.pick'),
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.cake_outlined),
            label: Text(
              _date == null
                  ? l10n.agePick
                  : DateFormat.yMMMMd(locale).format(_date!),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('age.continue'),
            onPressed: _busy || _date == null ? null : _save,
            child: Text(l10n.continueLabel),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              key: const Key('age.error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
