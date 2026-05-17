import 'package:image/image.dart' as img;

class ColorMatrices {
  static final none = <double>[
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  static final gray = <double>[
    0.33,
    0.34,
    0.33,
    0,
    0,
    0.33,
    0.34,
    0.33,
    0,
    0,
    0.33,
    0.34,
    0.33,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  static final sepia = <double>[
    0.393,
    0.769,
    0.189,
    0,
    0,
    0.349,
    0.686,
    0.168,
    0,
    0,
    0.272,
    0.534,
    0.131,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  static final invert = <double>[
    -1,
    0,
    0,
    0,
    255,
    0,
    -1,
    0,
    0,
    255,
    0,
    0,
    -1,
    0,
    255,
    0,
    0,
    0,
    1,
    0,
  ];

  static final bright = <double>[
    1.1,
    0,
    0,
    0,
    15,
    0,
    1.1,
    0,
    0,
    15,
    0,
    0,
    1.1,
    0,
    15,
    0,
    0,
    0,
    1,
    0,
  ];

  static final dark = <double>[
    0.9,
    0,
    0,
    0,
    -10,
    0,
    0.9,
    0,
    0,
    -10,
    0,
    0,
    0.9,
    0,
    -10,
    0,
    0,
    0,
    1,
    0,
  ];

  static final saturate = <double>[
    1.3,
    0,
    0,
    0,
    0,
    0,
    1.3,
    0,
    0,
    0,
    0,
    0,
    1.3,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

class FilterProcessor {
  // -----------------------------
  // BEAUTY FILTER (SKIN SMOOTH + WHITEN + GLOW)
  // -----------------------------
  static img.Image applyBeauty(img.Image src, double intensity) {
    if (intensity <= 0) return src;

    // Blur for smoothing
    final blurRadius = (intensity * 6).round();
    final blurred = img.gaussianBlur(src, radius: blurRadius);

    final w = src.width;
    final h = src.height;

    final out = img.Image(width: w, height: h);

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final o = src.getPixel(x, y);
        final b = blurred.getPixel(x, y);

        // Soft smoothing blend
        int r = (o.r * (1 - intensity) + b.r * intensity).round();
        int g = (o.g * (1 - intensity) + b.g * intensity).round();
        int b2 = (o.b * (1 - intensity) + b.b * intensity).round();

        // Whitening effect
        r = (r + intensity * 25).clamp(0, 255).toInt();
        g = (g + intensity * 25).clamp(0, 255).toInt();
        b2 = (b2 + intensity * 25).clamp(0, 255).toInt();

        // Glow (highlight boost)
        if (o.r > 180 && o.g > 180 && o.b > 180) {
          r = (r + intensity * 15).clamp(0, 255).toInt();
          g = (g + intensity * 15).clamp(0, 255).toInt();
          b2 = (b2 + intensity * 15).clamp(0, 255).toInt();
        }

        out.setPixelRgba(x, y, r, g, b2, o.a);
      }
    }

    return out;
  }

  // --------------------------------------
  // MAIN PROCESS FUNCTION
  // --------------------------------------
  static img.Image process(img.Image src, String filterName, double beauty) {
    img.Image out = src;

    // Apply beauty first
    out = applyBeauty(out, beauty);

    // Then apply color filter
    switch (filterName) {
      case 'GRAY':
        return applyColorMatrix(out, ColorMatrices.gray);
      case 'SEPIA':
        return applyColorMatrix(out, ColorMatrices.sepia);
      case 'INVERT':
        return applyColorMatrix(out, ColorMatrices.invert);
      case 'BRIGHT':
        return applyColorMatrix(out, ColorMatrices.bright);
      case 'DARK':
        return applyColorMatrix(out, ColorMatrices.dark);
      case 'SATURATE':
        return applyColorMatrix(out, ColorMatrices.saturate);
    }

    return out;
  }

  static img.Image applyColorMatrix(img.Image src, List<double> m) {
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final p = src.getPixel(x, y);
        final r = p.r, g = p.g, b = p.b, a = p.a;

        final nr = (m[0] * r + m[1] * g + m[2] * b + m[3] * a + m[4])
            .round()
            .clamp(0, 255);
        final ng = (m[5] * r + m[6] * g + m[7] * b + m[8] * a + m[9])
            .round()
            .clamp(0, 255);
        final nb = (m[10] * r + m[11] * g + m[12] * b + m[13] * a + m[14])
            .round()
            .clamp(0, 255);
        final na = (m[15] * r + m[16] * g + m[17] * b + m[18] * a + m[19])
            .round()
            .clamp(0, 255);

        out.setPixelRgba(x, y, nr, ng, nb, na);
      }
    }
    return out;
  }
}
