import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../study/study_providers.dart';
import 'doubt_repository.dart';

/// Ask a doubt: the student writes a question; an AI explanation is added
/// by the daily content run. Human experts: "coming soon" (owner decision).
class DoubtsScreen extends ConsumerStatefulWidget {
  const DoubtsScreen({super.key, this.topic});
  final String? topic;

  @override
  ConsumerState<DoubtsScreen> createState() => _DoubtsScreenState();
}

class _DoubtsScreenState extends ConsumerState<DoubtsScreen> {
  final _text = TextEditingController();
  late final _topic = TextEditingController(text: widget.topic ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    _topic.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = Doubt.clean(_text.text);
    final uid = ref.read(authStateProvider).value?.uid;
    if (text == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.doubtTooShort)));
      return;
    }
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final topic = _topic.text.trim();
      await ref
          .read(doubtRepositoryProvider)
          .ask(
            uid,
            text: text,
            examId: ref.read(activeGoalProvider),
            topic: topic.isEmpty
                ? null
                : topic.substring(0, topic.length.clamp(0, 200)),
          );
      _text.clear();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.doubtSendFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final doubts = ref.watch(doubtsProvider).value ?? const <Doubt>[];
    final uid = ref.watch(authStateProvider).value?.uid;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.doubtTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('doubt.text'),
            controller: _text,
            minLines: 3,
            maxLines: 6,
            maxLength: Doubt.maxLength,
            decoration: InputDecoration(
              hintText: l10n.doubtHint,
              border: const OutlineInputBorder(),
            ),
          ),
          TextField(
            key: const Key('doubt.topic'),
            controller: _topic,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: l10n.doubtTopicHint,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          Text(l10n.doubtPrivacy, style: text.bodySmall),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('doubt.send'),
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.send_rounded),
            label: Text(l10n.doubtSend),
          ),
          const SizedBox(height: 16),
          if (doubts.isEmpty)
            Text(l10n.doubtNone, key: const Key('doubt.none'))
          else
            for (final d in doubts)
              Card(
                key: Key('doubt.item.${d.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              d.text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.doubtDelete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: uid == null
                                ? null
                                : () => ref
                                      .read(doubtRepositoryProvider)
                                      .delete(uid, d.id),
                          ),
                        ],
                      ),
                      if (d.topic != null)
                        Text(d.topic!, style: text.bodySmall),
                      const SizedBox(height: 6),
                      if (d.answer == null)
                        Text(
                          l10n.doubtWaiting,
                          style: text.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      else ...[
                        Text(
                          l10n.doubtAnswered,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        SelectableText(
                          d.answer!,
                          key: Key('doubt.answer.${d.id}'),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.doubtAiNote, style: text.bodySmall),
                      ],
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 16),
          Card(
            color: Brand.goldSoft,
            child: ListTile(
              key: const Key('doubt.expert'),
              textColor: Brand.onGold,
              iconColor: Brand.onGold,
              leading: const Icon(Icons.school_rounded),
              title: Text(l10n.doubtExpertTitle),
              subtitle: Text(l10n.doubtExpertSoon),
            ),
          ),
        ],
      ),
    );
  }
}
