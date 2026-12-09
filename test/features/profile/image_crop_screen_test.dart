import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:backlog_project/core/l10n/l10n.dart';
import 'package:backlog_project/core/theme/theme.dart';
import 'package:backlog_project/features/profile/presentation/image_crop_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<Uint8List> _createSamplePngBytes() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 120, 80),
    Paint()..color = const Color(0xFF3F51B5),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(120, 80);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return byteData!.buffer.asUint8List();
}

void main() {
  testWidgets('ImageCropScreen allows zooming and outputs resized PNG bytes', (
    WidgetTester tester,
  ) async {
    late Uint8List sampleBytes;
    await tester.runAsync(() async {
      sampleBytes = await _createSamplePngBytes();
    });

    Uint8List? result;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppThemes.buildLight(),
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    result = await Navigator.of(context).push<Uint8List>(
                      MaterialPageRoute<Uint8List>(
                        builder: (BuildContext _) => ImageCropScreen(
                          imageBytes: sampleBytes,
                          title: 'Ajustar foto de perfil',
                          aspectRatio: 1.0,
                          outputWidth: 64,
                          outputHeight: 64,
                          isCircular: true,
                        ),
                      ),
                    );
                  },
                  child: const Text('Abrir'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Esperar a que termine ui.decodeImageFromList en la zona real.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('image-crop-zoom-in-button')),
      findsOneWidget,
    );

    // Acercar, rotar 90° y aplicar recorte.
    await tester.tap(
      find.byKey(const ValueKey<String>('image-crop-zoom-in-button')),
    );
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(
        find.byKey(const ValueKey<String>('image-crop-rotate-button')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(
        find.byKey(const ValueKey<String>('image-crop-apply-button')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.isNotEmpty, isTrue);
  });
}
