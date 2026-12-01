import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:roleta_viciada_windows/data/results_exporter.dart';
import 'package:roleta_viciada_windows/domain/session.dart';

void main() {
  final session = RouletteSession(
    id: 'test',
    name: 'Sessão; "teste"',
    created: DateTime(2026, 12, 1),
    history: [
      DrawRecord(
        id: '1',
        player: '=Ana',
        target: 'Bruno',
        date: DateTime(2026, 12, 1),
      ),
      DrawRecord(
        id: '2',
        player: 'Cancelado',
        target: 'Carla',
        date: DateTime(2026, 12, 1),
        cancelled: true,
      ),
    ],
  );
  test(
    'exporta UTF-8 com BOM, escape de CSV e somente resultados válidos',
    () async {
      final exporter = ResultsExporter(
        chooseDestination: (bytes) async {
          expect(bytes.take(3), [0xef, 0xbb, 0xbf]);
          final csv = utf8.decode(bytes);
          expect(csv, contains('"Sessão; ""teste"""'));
          expect(csv, contains('"\'=Ana"'));
          expect(csv, contains('Bruno'));
          expect(csv, isNot(contains('Cancelado')));
          // O Android pode retornar uma URI de documento, sem caminho de arquivo.
          return Uri.parse('content://documents/resultados.csv');
        },
      );
      expect(await exporter.save(session), isTrue);
    },
  );
  test('cancelar o seletor não informa exportação concluída', () async {
    final exporter = ResultsExporter(chooseDestination: (_) async => null);
    expect(await exporter.save(session), isFalse);
  });
}
