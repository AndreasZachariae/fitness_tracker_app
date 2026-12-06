import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';

/// Renders a widget into a PNG; see [renderToPng].
typedef PngRenderer = Future<Uint8List> Function(
  Widget child, {
  required Size size,
  required double pixelRatio,
  Brightness brightness,
});

/// Replaced in widget tests: real rendering needs real time there.
final pngRendererProvider = Provider<PngRenderer>((ref) => renderToPng);

/// Renders [child] without showing it (2.0.0): for the robot card that is
/// shared as a picture and for the home screen widgets. [size] in logical
/// pixels, the picture has [size] × [pixelRatio] pixels. Everything in
/// [child] must paint in the first frame (no images loaded later).
Future<Uint8List> renderToPng(
  Widget child, {
  required Size size,
  required double pixelRatio,
  Brightness brightness = Brightness.light,
}) async {
  final view = WidgetsBinding.instance.platformDispatcher.implicitView!;
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      physicalConstraints: BoxConstraints.tight(size * pixelRatio),
      devicePixelRatio: pixelRatio,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final build = BuildOwner(focusManager: FocusManager());
  final theme = brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        devicePixelRatio: pixelRatio,
        platformBrightness: brightness,
        disableAnimations: true,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: theme,
          child: DefaultTextStyle(
            style: theme.textTheme.bodyMedium!,
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
    ),
  ).attachToRenderTree(build);
  try {
    build
      ..buildScope(root)
      ..finalizeTree();
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    // Unmount the tree so that nothing keeps running.
    RenderObjectToWidgetAdapter<RenderBox>(container: boundary)
        .attachToRenderTree(build, root);
    build
      ..buildScope(root)
      ..finalizeTree();
    pipeline.rootNode = null;
    build.focusManager.dispose();
  }
}
