// lib/services/file_extractor_service.dart
import 'dart:typed_data';
import 'dart:convert';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

class FileExtractorService {
  /// استخراج النص من ملف PDF
  static Future<String?> extractTextFromPDF(Uint8List pdfBytes) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: pdfBytes);
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final String text = extractor.extractText();
      document.dispose();

      if (text.trim().isEmpty) return null;
      return text.trim();
    } catch (e) {
      print('❌ خطأ في استخراج النص من PDF: $e');
      return null;
    }
  }

  /// استخراج النص من ملف Word (.docx)
  static Future<String?> extractTextFromWord(Uint8List wordBytes) async {
    try {
      // فك ضغط ملف DOCX (هو ملف ZIP)
      final archive = ZipDecoder().decodeBytes(wordBytes);

      // البحث عن ملف document.xml
      final documentXml = archive.findFile('word/document.xml');
      if (documentXml == null) {
        print('⚠️ لم يتم العثور على document.xml في ملف Word');
        return null;
      }

      // قراءة محتوى XML
      final xmlContent = utf8.decode(documentXml.content as List<int>);
      final document = XmlDocument.parse(xmlContent);

      // استخراج النص من عناصر <w:t>
      final textNodes = document.findAllElements('w:t');
      final buffer = StringBuffer();

      for (var node in textNodes) {
        buffer.write(node.innerText);
        buffer.write(' ');
      }

      final text = buffer.toString().trim();
      if (text.isEmpty) return null;

      return text;
    } catch (e) {
      print('❌ خطأ في استخراج النص من Word: $e');
      return null;
    }
  }

  /// استخراج النص من ملف Excel (.xlsx)
  static Future<String?> extractTextFromExcel(Uint8List excelBytes) async {
    try {
      // فك ضغط ملف XLSX (هو ملف ZIP)
      final archive = ZipDecoder().decodeBytes(excelBytes);
      final buffer = StringBuffer();

      // قراءة shared strings (القيم النصية المشتركة)
      final sharedStrings = <String>[];
      final sharedStringsXml = archive.findFile('xl/sharedStrings.xml');
      if (sharedStringsXml != null) {
        final xmlContent = utf8.decode(sharedStringsXml.content as List<int>);
        final document = XmlDocument.parse(xmlContent);
        final textNodes = document.findAllElements('t');
        for (var node in textNodes) {
          sharedStrings.add(node.innerText);
        }
      }

      // قراءة الأوراق
      int sheetIndex = 1;
      while (true) {
        final sheetFile = archive.findFile(
          'xl/worksheets/sheet$sheetIndex.xml',
        );
        if (sheetFile == null) break;

        buffer.writeln('📊 ورقة $sheetIndex');
        buffer.writeln('=' * 50);

        final xmlContent = utf8.decode(sheetFile.content as List<int>);
        final document = XmlDocument.parse(xmlContent);

        // قراءة الخلايا
        final cells = document.findAllElements('c');
        int rowNum = 0;
        String currentRow = '';

        for (var cell in cells) {
          final cellRef = cell.getAttribute('r') ?? '';
          final rowMatch = RegExp(r'\d+').firstMatch(cellRef);
          if (rowMatch != null) {
            final newRow = int.parse(rowMatch.group(0)!);
            if (newRow != rowNum) {
              if (currentRow.isNotEmpty) {
                buffer.writeln('صف $rowNum: $currentRow');
              }
              rowNum = newRow;
              currentRow = '';
            }
          }

          final cellType = cell.getAttribute('t');
          final valueElement = cell.findElements('v').firstOrNull;

          if (valueElement != null) {
            String value = valueElement.innerText;

            // إذا كانت القيمة من shared strings
            if (cellType == 's') {
              final index = int.tryParse(value);
              if (index != null && index < sharedStrings.length) {
                value = sharedStrings[index];
              }
            }

            currentRow += '$value | ';
          }
        }

        if (currentRow.isNotEmpty) {
          buffer.writeln('صف $rowNum: $currentRow');
        }

        buffer.writeln();
        sheetIndex++;
      }

      final text = buffer.toString().trim();
      if (text.isEmpty) return null;

      return text;
    } catch (e) {
      print('❌ خطأ في استخراج النص من Excel: $e');
      return null;
    }
  }

  /// استخراج النص من الملفات النصية العادية
  static Future<String?> extractTextFromTextFile(Uint8List fileBytes) async {
    try {
      final text = utf8.decode(fileBytes);
      if (text.trim().isEmpty) return null;
      return text.trim();
    } catch (e) {
      print('❌ خطأ في قراءة الملف النصي: $e');
      return null;
    }
  }

  /// تحديد إمكانية استخراج النص من الملف حسب نوعه
  static bool canExtractText(String fileName) {
    final ext = fileName.toLowerCase();
    return ext.endsWith('.pdf') ||
        ext.endsWith('.txt') ||
        ext.endsWith('.docx') ||
        ext.endsWith('.xlsx');
  }

  /// الحد الأقصى لحجم النص المستخرج
  static const int maxTextLength = 15000;

  /// تقليص النص إذا كان طويلاً جداً
  static String truncateText(String text) {
    if (text.length <= maxTextLength) return text;

    final halfLength = (maxTextLength / 2).floor();
    final start = text.substring(0, halfLength);
    final end = text.substring(text.length - halfLength);

    return '$start\n\n... [تم اختصار الجزء الأوسط] ...\n\n$end';
  }
}
