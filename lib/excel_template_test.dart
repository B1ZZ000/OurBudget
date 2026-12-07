import 'dart:io';
import 'package:excel_plus/excel_plus.dart';

void main() {
  const inputPath = r'C:\Users\ladas\Downloads\Бюджет_тест.xlsx';

  const outputPath = r'C:\Users\ladas\Downloads\Бюджет_тест_сохранён.xlsx';

  stdout.writeln('Читаем шаблон...');

  final inputBytes = File(inputPath).readAsBytesSync();
  final workbook = Excel.decodeBytes(inputBytes);

  stdout.writeln('Листы: ${workbook.tables.keys.join(', ')}');

  stdout.writeln('Сохраняем копию...');

  final outputBytes = workbook.save();

  if (outputBytes == null) {
    throw Exception('Не удалось сохранить Excel');
  }

  File(outputPath).writeAsBytesSync(outputBytes);

  stdout.writeln('Готово!');
  stdout.writeln('Размер исходника: ${inputBytes.length} байт');
  stdout.writeln('Размер результата: ${outputBytes.length} байт');
  stdout.writeln('Файл: $outputPath');
}
