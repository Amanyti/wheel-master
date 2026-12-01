import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import '../domain/session.dart';

class ResultsExporter {
  ResultsExporter({this.chooseDestination});
  final Future<Uri?> Function(Uint8List)? chooseDestination;

  Uint8List csv(RouletteSession session) {
    String field(String value) {
      if (RegExp(r'^[=+@\-\t\r]').hasMatch(value)) value = "'$value";
      return '"${value.replaceAll('"', '""')}"';
    }

    final rows = <List<String>>[
      ['Sessão', 'Jogador', 'Sorteado', 'Data'],
      ...session.active.map(
        (draw) => [
          session.name,
          draw.player,
          draw.target,
          draw.date.toIso8601String(),
        ],
      ),
    ];
    return Uint8List.fromList(
      utf8.encode(
        '\uFEFF${rows.map((row) => row.map(field).join(';')).join('\r\n')}',
      ),
    );
  }

  Future<bool> save(RouletteSession session) async {
    final bytes = csv(session);
    final chooser = chooseDestination;
    // O seletor grava os bytes, inclusive quando o Android retorna content://.
    final destination = chooser != null
        ? await chooser(bytes)
        : await FilePicker.saveFile(
            fileName: 'resultados.csv',
            bytes: bytes,
            mimeType: 'text/csv',
            dialogTitle: 'Exportar resultados',
          );
    return destination != null;
  }
}
