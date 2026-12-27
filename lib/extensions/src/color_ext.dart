import 'package:flutter/material.dart';

/// Near black, for letters on a colour that white can't be read on.
const Color _darkLetters = Color(0xFF16181D);

extension ColorExt on Color {
  /// How far the two are from each other for the eye, from 1 to 21, as WCAG
  /// counts it. Letters need 4.5, large letters and icons 3.
  double contrastWith(Color other) {
    final (a, b) = (computeLuminance(), other.computeLuminance());
    return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
  }

  /// For the letters on it. White as long as that can be read, and not whichever
  /// of the two reads better: an app that is white on red stays white on red.
  Color get readableLetters =>
      contrastWith(Colors.white) >= 3 ? Colors.white : _darkLetters;

  /// This colour as far from [surface] as letters in it need to be: a yellow is
  /// not to be read on white, nor a dark blue in the dark. One that can be read
  /// is given back as it is.
  Color readableOn(Color surface) {
    final hsl = HSLColor.fromColor(this);
    final step = surface.computeLuminance() > 0.18 ? -0.02 : 0.02;
    var readable = this;
    var lightness = hsl.lightness;
    while (readable.contrastWith(surface) < 4.5 &&
        (step < 0 ? lightness > 0 : lightness < 1)) {
      lightness = (lightness + step).clamp(0.0, 1.0);
      readable = hsl.withLightness(lightness).toColor();
    }
    return readable;
  }
}
