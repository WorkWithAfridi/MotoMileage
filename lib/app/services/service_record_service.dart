import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../design_system/theme/studio_palettes.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/app_translations.dart';
import '../models/app_settings.dart';
import '../models/bike.dart';
import '../models/maintenance_entry.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';

/// Builds the service history of one bike as an A4 PDF.
///
/// Each page is drawn by Flutter and embedded as an image. That way Bengali,
/// Hindi, Chinese and Russian text is shaped and uses the phone's own fonts,
/// which a PDF text layer could not do offline. The text is not selectable.
class ServiceRecordService {
  static const _width = 595.0;
  static const _height = 842.0;
  static const _margin = 44.0;
  static const _scale = 2.5;

  Future<Uint8List> build({
    required Bike bike,
    required List<MaintenanceEntry> entries,
    required double? odometer,
    required AppSettings settings,
    required DateTime now,
  }) async {
    final pages = <_PagePixels>[];
    final units = Units.of(bike);
    final palette = StudioPalettes.light;
    final rows = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    var next = 0;

    TextPainter text(
      String value,
      double size, {
      FontWeight weight = FontWeight.w400,
      bool muted = false,
      double width = _width - 2 * _margin,
      TextAlign align = TextAlign.start,
    }) => TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: align,
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: AppTypography.bodyFamily,
          fontSize: size,
          height: 1.35,
          fontWeight: weight,
          color: muted ? palette.secondaryText : palette.primaryText,
        ),
      ),
    )..layout(minWidth: align == TextAlign.start ? 0 : width, maxWidth: width);

    do {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(_scale);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, _width, _height),
        Paint()..color = const Color(0xFFFFFFFF),
      );
      final rule = Paint()
        ..color = palette.outline
        ..strokeWidth = 1;
      var y = _margin;
      void line(
        String value,
        double size, {
        FontWeight? weight,
        bool muted = false,
      }) {
        final painter = text(
          value,
          size,
          weight: weight ?? FontWeight.w400,
          muted: muted,
        );
        painter.paint(canvas, Offset(_margin, y));
        y += painter.height;
      }

      if (pages.isEmpty) {
        line('Service record'.tx, 12, muted: true);
        line(bike.name, 30, weight: FontWeight.w800);
        line(
          [
            '${bike.manufacturer} ${bike.model}'.trim(),
            if (bike.year != null) '${bike.year}',
            if (odometer != null) units.distance(odometer),
          ].join(' · '),
          13,
        );
        line(
          'Made on @date from records kept by the owner'.txParams({
            'date': AppFormatters.date(now),
          }),
          10,
          muted: true,
        );
        y += 20;
      }
      if (rows.isEmpty) line('No services logged yet.'.tx, 12, muted: true);

      const textWidth = _width - 2 * _margin - 200;
      while (next < rows.length) {
        final entry = rows[next];
        final title = text(
          entry.title.tx,
          13,
          weight: FontWeight.w700,
          width: textWidth,
        );
        final detail = [
          entry.workshop,
          entry.parts,
          entry.notes,
        ].nonNulls.join(' · ');
        final details = detail.isEmpty
            ? null
            : text(detail, 10.5, muted: true, width: textWidth);
        // One very long note must not run off the page.
        final needed = (title.height + (details?.height ?? 0) + 20).clamp(
          0.0,
          _height - 2 * _margin - 160,
        );
        if (y + needed > _height - _margin - 24) break;
        canvas.drawLine(Offset(_margin, y), Offset(_width - _margin, y), rule);
        final top = y + 10;
        text(
          AppFormatters.date(entry.date),
          11,
          width: 100,
        ).paint(canvas, Offset(_margin, top + 1));
        canvas
          ..save()
          ..clipRect(Rect.fromLTWH(0, y, _width, needed));
        title.paint(canvas, Offset(_margin + 110, top));
        details?.paint(canvas, Offset(_margin + 110, top + title.height));
        canvas.restore();
        text(
          [
            units.distance(entry.odometer),
            if (entry.cost != null) AppFormatters.money(settings, entry.cost!),
          ].join('\n'),
          11,
          width: 90,
          align: TextAlign.end,
        ).paint(canvas, Offset(_width - _margin - 90, top + 1));
        y += needed < 46 ? 46 : needed;
        next++;
      }
      text(
        'Moto Mileage · ${pages.length + 1}',
        9,
        muted: true,
      ).paint(canvas, const Offset(_margin, _height - _margin));

      final image = await recorder.endRecording().toImage(
        (_width * _scale).round(),
        (_height * _scale).round(),
      );
      final data = await image.toByteData();
      pages.add(
        _PagePixels(
          image.width,
          image.height,
          _rgb(data!.buffer.asUint8List()),
        ),
      );
      image.dispose();
    } while (next < rows.length);

    return _pdf(pages);
  }

  static Uint8List _rgb(Uint8List rgba) {
    final result = Uint8List(rgba.length ~/ 4 * 3);
    for (var from = 0, to = 0; from < rgba.length; from += 4) {
      result[to++] = rgba[from];
      result[to++] = rgba[from + 1];
      result[to++] = rgba[from + 2];
    }
    return result;
  }

  /// The smallest valid PDF around one full-page image per page.
  static Uint8List _pdf(List<_PagePixels> pages) {
    final out = BytesBuilder();
    final offsets = <int>[];
    void write(String value) => out.add(latin1.encode(value));
    void object(String dictionary, [List<int>? stream]) {
      offsets.add(out.length);
      write('${offsets.length} 0 obj\n$dictionary\n');
      if (stream != null) {
        write('stream\n');
        out.add(stream);
        write('\nendstream\n');
      }
      write('endobj\n');
    }

    write('%PDF-1.4\n');
    out.add(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
    final kids = [
      for (var i = 0; i < pages.length; i++) '${3 + i * 3} 0 R',
    ].join(' ');
    object('<< /Type /Catalog /Pages 2 0 R >>');
    object('<< /Type /Pages /Kids [$kids] /Count ${pages.length} >>');
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      final id = 3 + i * 3;
      object(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $_width $_height] '
        '/Resources << /XObject << /Im ${id + 2} 0 R >> >> '
        '/Contents ${id + 1} 0 R >>',
      );
      final content = latin1.encode('q $_width 0 0 $_height 0 0 cm /Im Do Q');
      object('<< /Length ${content.length} >>', content);
      final pixels = zlib.encode(page.rgb);
      object(
        '<< /Type /XObject /Subtype /Image /Width ${page.width} '
        '/Height ${page.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 '
        '/Filter /FlateDecode /Length ${pixels.length} >>',
        pixels,
      );
    }
    final start = out.length;
    write('xref\n0 ${offsets.length + 1}\n0000000000 65535 f \n');
    for (final offset in offsets) {
      write('${offset.toString().padLeft(10, '0')} 00000 n \n');
    }
    write(
      'trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R >>\n'
      'startxref\n$start\n%%EOF\n',
    );
    return out.takeBytes();
  }
}

class _PagePixels {
  const _PagePixels(this.width, this.height, this.rgb);

  final int width;
  final int height;
  final Uint8List rgb;
}
