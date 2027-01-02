import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Downloads official PDFs to the phone's cache so they open in the app
/// (and again without internet).
abstract interface class PdfFiles {
  /// Local path of [url]; reports 0..1 (null while the size is unknown).
  Future<String> fetch(String url, {void Function(double?)? onProgress});
}

/// The link did not return a PDF (moved, blocked, or a web page).
class NotAPdf implements Exception {
  const NotAPdf();
}

/// The exam boards' own sites.
bool isOfficialPdfUrl(String url) {
  final u = Uri.tryParse(url);
  return u != null &&
      u.scheme == 'https' &&
      RegExp(r'(^|\.)(gov\.in|nic\.in|ac\.in)$').hasMatch(u.host);
}

/// A copy of a real paper kept as a public Google Drive file. The paper list
/// says that such a file is not from the board's site.
bool isPaperCopyUrl(String url) => RegExp(
  r'^https://drive\.google\.com/uc\?export=download&id=[A-Za-z0-9_-]{20,60}$',
).hasMatch(url);

/// A previous paper retyped by Chakiri Sathi, kept in the app's own repository.
bool isRetypedPaperUrl(String url) => RegExp(
  r'^https://raw\.githubusercontent\.com/ranjanx0x-crypto/exam-app/main/content/papers-pdf/[a-z0-9-]{3,100}\.pdf$',
).hasMatch(url);

String _unescape(String s) => s
    .replaceAll('&#39;', "'")
    .replaceAll('&quot;', '"')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// Form fields that press the PDF button of the notice containing [needle]:
/// the link around that text, else the first button after it.
Map<String, String>? boardPdfForm(String html, String needle) {
  final at = html.indexOf(needle);
  if (at < 0) return null;
  final open = html.lastIndexOf('<a ', at);
  final inside = open >= 0 && !html.substring(open, at).contains('</a>');
  final target = RegExp(r"__doPostBack\((?:'|&#39;)([^'&]+)(?:'|&#39;)")
      .firstMatch(html.substring(inside ? open : at))
      ?.group(1);
  if (target == null) return null;
  final fields = <String, String>{};
  for (final m in RegExp('<input[^>]*type="hidden"[^>]*>').allMatches(html)) {
    final name = RegExp('name="([^"]*)"').firstMatch(m[0]!)?.group(1);
    final value = RegExp('value="([^"]*)"').firstMatch(m[0]!)?.group(1);
    if (name != null) fields[_unescape(name)] = _unescape(value ?? '');
  }
  return {...fields, '__EVENTTARGET': target, '__EVENTARGUMENT': ''};
}

class CachedPdfFiles implements PdfFiles {
  const CachedPdfFiles();

  /// Some boards (OSSSC, OUSSSC, OSSC) have no address for a notice: a page
  /// button sends the file. Such links are written `page#pdf=<notice text>`.
  static Future<http.Request> _request(http.Client client, Uri url) async {
    const agent = {'User-Agent': 'Mozilla/5.0 (Linux; Android) ChakiriSathi'};
    if (!url.fragment.startsWith('pdf=')) {
      return http.Request('GET', url)..headers.addAll(agent);
    }
    final needle = Uri.decodeComponent(url.fragment.substring(4));
    final page = url.removeFragment();
    final res = await client
        .get(page, headers: agent)
        .timeout(const Duration(seconds: 30));
    final form = boardPdfForm(utf8.decode(res.bodyBytes), needle);
    if (res.statusCode != 200 || form == null) throw const NotAPdf();
    final cookies = [
      for (final c in res.headersSplitValues['set-cookie'] ?? const <String>[])
        c.split(';').first,
    ];
    return http.Request('POST', page)
      ..headers.addAll({
        ...agent,
        'Referer': '$page',
        if (cookies.isNotEmpty) 'Cookie': cookies.join('; '),
      })
      ..bodyFields = form;
  }

  static String _name(String url) {
    // FNV-1a: stable across app runs, unlike String.hashCode.
    var h = 0x811c9dc5;
    for (final c in url.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return '${h.toRadixString(16)}-${url.length}.pdf';
  }

  @override
  Future<String> fetch(String url, {void Function(double?)? onProgress}) async {
    if (!isOfficialPdfUrl(url) &&
        !isPaperCopyUrl(url) &&
        !isRetypedPaperUrl(url)) {
      throw const NotAPdf();
    }
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/papers');
    await dir.create(recursive: true);
    final file = File('${dir.path}/${_name(url)}');
    if (await file.exists()) return file.path;

    final part = File('${file.path}.part');
    final client = http.Client();
    try {
      final request = await _request(client, Uri.parse(url));
      final res = await client
          .send(request)
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw const NotAPdf();
      final total = res.contentLength;
      final sink = part.openWrite();
      var got = 0;
      try {
        await for (final bytes in res.stream.timeout(
          const Duration(seconds: 30),
        )) {
          sink.add(bytes);
          got += bytes.length;
          onProgress?.call(total == null || total == 0 ? null : got / total);
        }
      } finally {
        await sink.close();
      }
      final head = await part.openRead(0, 1024).expand((b) => b).toList();
      if (!String.fromCharCodes(head).contains('%PDF')) throw const NotAPdf();
      await part.rename(file.path);
      return file.path;
    } catch (_) {
      if (await part.exists()) await part.delete();
      rethrow;
    } finally {
      client.close();
    }
  }
}

final pdfFilesProvider = Provider<PdfFiles>((ref) => const CachedPdfFiles());
