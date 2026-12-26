import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Lets a parent drag and pinch a square onto the face in [photoBase64].
///
/// Returns the chosen [FaceFrame], or null when the parent closes the dialog,
/// which leaves the photo with the automatic frame. Three plain tips sit above
/// the photo, because a good photo does more for the likeness than any later
/// step. Nothing is sent anywhere; only three numbers come back.
Future<FaceFrame?> showFaceFramer(
  BuildContext context,
  String photoBase64, {
  FaceFrame? initial,
}) {
  return showDialog<FaceFrame>(
    context: context,
    builder: (context) =>
        FaceFramer(photoBase64: photoBase64, initial: initial),
  );
}

/// The framing dialog's content; shown through [showFaceFramer].
class FaceFramer extends StatefulWidget {
  /// Creates a framer for one stored photo.
  const FaceFramer({required this.photoBase64, this.initial, super.key});

  /// The photo to frame, base64 as stored on the profile.
  final String photoBase64;

  /// The frame to start from, or null to start from the automatic one.
  final FaceFrame? initial;

  @override
  State<FaceFramer> createState() => _FaceFramerState();
}

class _FaceFramerState extends State<FaceFramer> {
  final TransformationController _transform = TransformationController();
  ui.Size? _photo;

  /// Side of the square; fits the narrowest dialog (375 px wide phones).
  static const double _side = 240;

  @override
  void initState() {
    super.initState();
    unawaited(_measure());
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _measure() async {
    try {
      final codec = await ui.instantiateImageCodec(
        base64Decode(widget.photoBase64),
      );
      final image = (await codec.getNextFrame()).image;
      final size = ui.Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      codec.dispose();
      if (!mounted) return;
      setState(() => _photo = size);
      _place(size);
    } on Object {
      if (mounted) Navigator.of(context).pop();
    }
  }

  /// The photo drawn so its shorter side exactly fills the square.
  ui.Size _shown(ui.Size photo) {
    final scale =
        _side / (photo.width < photo.height ? photo.width : photo.height);
    return ui.Size(photo.width * scale, photo.height * scale);
  }

  void _place(ui.Size photo) {
    final frame =
        widget.initial ??
        FaceFrame.automatic(photo.width.round(), photo.height.round());
    final shown = _shown(photo);
    final scale = 1 / frame.size;
    _transform.value = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, -frame.x * shown.width * scale)
      ..setEntry(1, 3, -frame.y * shown.height * scale);
  }

  FaceFrame _read(ui.Size photo) {
    final shown = _shown(photo);
    final scale = _transform.value.getMaxScaleOnAxis();
    final left = -_transform.value.entry(0, 3) / scale;
    final top = -_transform.value.entry(1, 3) / scale;
    double fraction(double value) => value.isFinite ? value.clamp(0.0, 1.0) : 0;
    return FaceFrame(
      x: fraction(left / shown.width),
      y: fraction(top / shown.height),
      size: (1 / scale).clamp(FaceFrame.minimumSize, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final photo = _photo;
    return AlertDialog(
      title: Text(text.faceFramerTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final tip in <String>[
            text.faceTipOnePerson,
            text.faceTipFacing,
            text.faceTipNoCovering,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(AppIcons.star, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(text.faceFramerHint),
          const SizedBox(height: 12),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox.square(
                key: const ValueKey<String>('face-framer-square'),
                dimension: _side,
                child: photo == null
                    ? const Center(child: CircularProgressIndicator())
                    : InteractiveViewer(
                        transformationController: _transform,
                        constrained: false,
                        minScale: 1,
                        maxScale: 1 / FaceFrame.minimumSize,
                        child: Image.memory(
                          base64Decode(widget.photoBase64),
                          width: _shown(photo).width,
                          height: _shown(photo).height,
                          fit: BoxFit.fill,
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey<String>('face-framer-use'),
          onPressed: photo == null
              ? null
              : () => Navigator.of(context).pop(_read(photo)),
          child: Text(text.faceFramerUse),
        ),
      ],
    );
  }
}
