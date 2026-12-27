import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import 'pdf_files.dart';

/// Opens [url] in the phone's browser; says so when that fails.
Future<void> openWebsite(BuildContext context, String url) async {
  final msg = AppLocalizations.of(context).pyqOpenFailed;
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(msg)));
}

void openPdf(BuildContext context, {required String url, String? title}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfScreen(url: url, title: title ?? ''),
      ),
    );

/// An official PDF (question paper, answer key, notification) in the app.
class PdfScreen extends ConsumerStatefulWidget {
  const PdfScreen({super.key, required this.url, required this.title});
  final String url;
  final String title;

  @override
  ConsumerState<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends ConsumerState<PdfScreen> {
  String? _path;
  bool _failed = false;
  double? _progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final path = await ref
          .read(pdfFilesProvider)
          .fetch(
            widget.url,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (mounted) setState(() => _path = path);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Widget _problem(AppLocalizations l10n) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.pdfFailed,
            key: const Key('pdf.failed'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              setState(() {
                _failed = false;
                _path = null;
                _progress = null;
              });
              _load();
            },
            child: Text(l10n.retry),
          ),
          TextButton(
            onPressed: () => openWebsite(context, widget.url),
            child: Text(l10n.openWebsite),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: switch (_path) {
        _ when _failed => _problem(l10n),
        final path? => PdfViewer.file(
          path,
          key: const Key('pdf.viewer'),
          params: PdfViewerParams(
            errorBannerBuilder: (_, _, _, _) => _problem(l10n),
          ),
        ),
        _ => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: _progress),
                const SizedBox(height: 12),
                Text(l10n.pdfLoading),
              ],
            ),
          ),
        ),
      },
    );
  }
}
