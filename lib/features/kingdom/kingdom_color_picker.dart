import 'package:flutter/material.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// Opens the local colour picker and answers the colour the parent confirmed.
///
/// Answers null when the dialog was dismissed, so nothing is saved by accident.
Future<Color?> showKingdomColorPicker(
  BuildContext context, {
  required Color initialColor,
}) {
  return showDialog<Color>(
    context: context,
    builder: (context) => _CustomColorPickerDialog(initialColor: initialColor),
  );
}

/// Local HSV picker that never sends a child's color choice off the device.
class _CustomColorPickerDialog extends StatefulWidget {
  /// Seeds the picker from the active child's currently persisted color.
  const _CustomColorPickerDialog({required this.initialColor});

  final Color initialColor;

  @override
  /// Creates an isolated edit buffer until the parent confirms the dialog.
  State<_CustomColorPickerDialog> createState() {
    return _CustomColorPickerDialogState();
  }
}

/// Mutable hue, intensity, and brightness buffer for one custom color choice.
class _CustomColorPickerDialogState extends State<_CustomColorPickerDialog> {
  late HSVColor _selectedColor;

  @override
  /// Converts the saved opaque color into editable HSV controls.
  void initState() {
    super.initState();
    _selectedColor = HSVColor.fromColor(widget.initialColor);
  }

  @override
  /// Returns a color only from the explicit confirmation action.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(text.customColorTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _colorPreview(),
            const SizedBox(height: 18),
            _hueControl(text),
            _intensityControl(text),
            _brightnessControl(text),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(text.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selectedColor.toColor()),
          child: Text(text.applyColor),
        ),
      ],
    );
  }

  /// Shows the exact opaque color that will be stored after confirmation.
  Widget _colorPreview() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: 84,
      decoration: BoxDecoration(
        color: _selectedColor.toColor(),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  /// Adjusts the full color wheel without changing intensity or brightness.
  Widget _hueControl(AppLocalizations text) {
    return _sliderLabel(
      text.hue,
      Slider(
        value: _selectedColor.hue,
        min: 0,
        max: 360,
        activeColor: _selectedColor.toColor(),
        onChanged: (hue) {
          setState(() => _selectedColor = _selectedColor.withHue(hue));
        },
      ),
    );
  }

  /// Adjusts color intensity while retaining the selected hue and brightness.
  Widget _intensityControl(AppLocalizations text) {
    return _sliderLabel(
      text.intensity,
      Slider(
        value: _selectedColor.saturation,
        activeColor: _selectedColor.toColor(),
        onChanged: (saturation) {
          setState(() {
            _selectedColor = _selectedColor.withSaturation(saturation);
          });
        },
      ),
    );
  }

  /// Restricts brightness above near-black so controls retain visible accents.
  Widget _brightnessControl(AppLocalizations text) {
    return _sliderLabel(
      text.brightness,
      Slider(
        value: _selectedColor.value.clamp(0.25, 1),
        min: 0.25,
        activeColor: _selectedColor.toColor(),
        onChanged: (brightness) {
          setState(() => _selectedColor = _selectedColor.withValue(brightness));
        },
      ),
    );
  }

  /// Keeps every control label visible above its platform-native slider.
  Widget _sliderLabel(String label, Widget slider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        slider,
      ],
    );
  }
}
