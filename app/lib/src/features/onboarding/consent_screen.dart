import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../auth/data/user_profile_repository.dart';

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

/// Parent/guardian declaration for users under 18.
///
/// Records a self-declared consent with status `pending_verification`.
/// Verifying the parent (email link via Cloud Function) is a release blocker
/// tracked in docs/FEATURES.md; the screen says so plainly.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _relation = 'parent';
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!_form.currentState!.validate() || !_agreed) return;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .saveParentConsent(
            uid,
            ParentConsent(
              parentName: _name.text.trim(),
              relationship: _relation,
              parentEmail: _emailCtrl.text.trim(),
            ),
          );
    } catch (_) {
      if (mounted) setState(() => _error = l10n.saveFailedRetry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.consentTitle),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.consentBody),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('consent.name'),
              controller: _name,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.consentParentName),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
            ),
            DropdownButtonFormField<String>(
              key: const Key('consent.relation'),
              initialValue: _relation,
              decoration: InputDecoration(labelText: l10n.consentRelation),
              items: [
                DropdownMenuItem(
                  value: 'parent',
                  child: Text(l10n.relationParent),
                ),
                DropdownMenuItem(
                  value: 'guardian',
                  child: Text(l10n.relationGuardian),
                ),
              ],
              onChanged: (v) => setState(() => _relation = v ?? 'parent'),
            ),
            TextFormField(
              key: const Key('consent.email'),
              controller: _emailCtrl,
              maxLength: 254,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l10n.consentParentEmail),
              validator: (v) => (v == null || !_email.hasMatch(v.trim()))
                  ? l10n.emailInvalid
                  : null,
            ),
            CheckboxListTile(
              key: const Key('consent.agree'),
              value: _agreed,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.consentDeclaration),
              onChanged: (v) => setState(() => _agreed = v ?? false),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('consent.submit'),
              onPressed: _busy || !_agreed ? null : _submit,
              child: Text(l10n.consentSubmit),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.consentPendingNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                key: const Key('consent.error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
