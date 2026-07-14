import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  print('Generating Noa app icon...');
  final iconData = generateIcon(1024);
  File('assets/icon/noa_icon.png').writeAsBytesSync(iconData);
  print('Generated assets/icon/noa_icon.png (1024x1024)');

  print('Generating Noa splash logo...');
  final splashData = generateIcon(512);
  File('assets/splash/noa_splash.png').writeAsBytesSync(splashData);
  print('Generated assets/splash/noa_splash.png (512x512)');
}

Uint8List generateIcon(int size) {
  final pixels = Uint8List(size * size * 4);
  final cx = size / 2;
  final cy = size / 2;

  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final idx = (y * size + x) * 4;

      // Diagonal gradient: #6366F1 → #8B5CF6 → #A78BFA
      final t = ((x + y) / (size * 2)).clamp(0.0, 1.0);
      int r, g, b;
      if (t < 0.5) {
        final s = t * 2;
        r = (99 + (139 - 99) * s).round();
        g = (102 + (92 - 102) * s).round();
        b = (241 + (246 - 241) * s).round();
      } else {
        final s = (t - 0.5) * 2;
        r = (139 + (167 - 139) * s).round();
        g = (92 + (139 - 92) * s).round();
        b = (246 + (250 - 246) * s).round();
      }

      // Subtle radial highlight in upper-left for depth
      final dx = x - size * 0.35;
      final dy = y - size * 0.35;
      final radialDist = sqrt(dx * dx + dy * dy) / size;
      if (radialDist < 0.4) {
        final highlight = ((0.4 - radialDist) / 0.4) * 0.12;
        r = (r + (255 - r) * highlight).round().clamp(0, 255);
        g = (g + (255 - g) * highlight).round().clamp(0, 255);
        b = (b + (255 - b) * highlight).round().clamp(0, 255);
      }

      pixels[idx] = r;
      pixels[idx + 1] = g;
      pixels[idx + 2] = b;
      pixels[idx + 3] = 255;
    }
  }

  // Draw the N with anti-aliased edges
  _drawSmoothN(pixels, size);

  return _encodePng(pixels, size, size);
}

void _drawSmoothN(Uint8List pixels, int size) {
  // N dimensions relative to icon size
  final s = size.toDouble();
  final thickness = s * 0.14;
  final left = s * 0.28;
  final right = s * 0.72;
  final top = s * 0.24;
  final bottom = s * 0.76;

  // For anti-aliasing, sample multiple points per pixel
  for (int py = 0; py < size; py++) {
    for (int px = 0; px < size; px++) {
      // Check if this pixel is part of the N
      double coverage = 0;
      const samples = 4;
      for (int sy = 0; sy < samples; sy++) {
        for (int sx = 0; sx < samples; sx++) {
          final x = px + (sx + 0.5) / samples;
          final y = py + (sy + 0.5) / samples;
          if (_isInsideN(x, y, left, right, top, bottom, thickness)) {
            coverage += 1.0 / (samples * samples);
          }
        }
      }

      if (coverage > 0) {
        final idx = (py * size + px) * 4;
        // Blend white letter over existing background
        final alpha = coverage;
        pixels[idx] = (pixels[idx] + (255 - pixels[idx]) * alpha).round().clamp(0, 255);
        pixels[idx + 1] = (pixels[idx + 1] + (255 - pixels[idx + 1]) * alpha).round().clamp(0, 255);
        pixels[idx + 2] = (pixels[idx + 2] + (255 - pixels[idx + 2]) * alpha).round().clamp(0, 255);
      }
    }
  }
}

bool _isInsideN(double x, double y, double left, double right, double top, double bottom, double thickness) {
  // Left vertical bar
  if (x >= left && x <= left + thickness && y >= top && y <= bottom) return true;

  // Right vertical bar
  if (x >= right - thickness && x <= right && y >= top && y <= bottom) return true;

  // Diagonal stroke from top-left to bottom-right
  final nWidth = right - left;
  final nHeight = bottom - top;
  final t = (y - top) / nHeight;
  if (t >= 0 && t <= 1) {
    final diagCenter = left + t * (nWidth - thickness) + thickness / 2;
    final halfThick = thickness * 0.65; // Slightly wider for the diagonal
    if (x >= diagCenter - halfThick && x <= diagCenter + halfThick) return true;
  }

  return false;
}

// ─── PNG Encoder ───

Uint8List _encodePng(Uint8List rgba, int width, int height) {
  final raw = BytesBuilder();
  for (int y = 0; y < height; y++) {
    raw.addByte(0);
    raw.add(rgba.sublist(y * width * 4, (y + 1) * width * 4));
  }
  final compressed = zlib.encode(raw.toBytes());

  final png = BytesBuilder();
  png.add([137, 80, 78, 71, 13, 10, 26, 10]);

  final ihdr = BytesBuilder();
  ihdr.add(_uint32(width));
  ihdr.add(_uint32(height));
  ihdr.addByte(8);
  ihdr.addByte(6);
  ihdr.addByte(0);
  ihdr.addByte(0);
  ihdr.addByte(0);
  _addChunk(png, 'IHDR', ihdr.toBytes());
  _addChunk(png, 'IDAT', Uint8List.fromList(compressed));
  _addChunk(png, 'IEND', Uint8List(0));

  return png.toBytes();
}

List<int> _uint32(int value) => [
      (value >> 24) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
    ];

void _addChunk(BytesBuilder builder, String type, Uint8List data) {
  builder.add(_uint32(data.length));
  final typeBytes = type.codeUnits;
  builder.add(typeBytes);
  builder.add(data);
  final crcData = BytesBuilder();
  crcData.add(typeBytes);
  crcData.add(data);
  builder.add(_uint32(_crc32(crcData.toBytes())));
}

int _crc32(Uint8List data) {
  int crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (int i = 0; i < 8; i++) {
      crc = (crc & 1 == 1) ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
