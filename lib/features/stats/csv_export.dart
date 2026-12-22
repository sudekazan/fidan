import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/database/app_database.dart';

/// Seansları CSV'ye çevirir (Pro). Başlıklar İngilizce: elektronik tablo
/// programları için sabit sütun adları.
String sessionsCsv(List<Session> sessions, Map<String, Tag> tags) {
  String cell(Object? v) {
    final s = v?.toString() ?? '';
    return s.contains(RegExp('[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  final iso = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
  final rows = [
    [
      'started_at',
      'ended_at',
      'mode',
      'status',
      'focus_minutes',
      'tag',
      'tree',
      'coins',
    ],
    for (final s in sessions)
      [
        iso.format(s.startedAt),
        s.endedAt == null ? '' : iso.format(s.endedAt!),
        s.mode.name,
        s.status.name,
        (s.actualSeconds / 60).toStringAsFixed(1),
        tags[s.tagId]?.name ?? '',
        s.speciesId,
        s.coinsEarned,
      ],
  ];
  return '${rows.map((r) => r.map(cell).join(',')).join('\n')}\n';
}

Future<void> shareCsv(BuildContext context, String csv) async {
  final box = context.findRenderObject() as RenderBox?;
  final name = 'fidan-${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv';
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(csv)),
          mimeType: 'text/csv',
        ),
      ],
      fileNameOverrides: [name],
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
