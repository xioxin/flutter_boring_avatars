import 'dart:math';
import 'dart:ui';

int boringAvatarHashCode(String name) {
  if (name.isEmpty) return 0;
  var hash = 0;
  for (final character in name.codeUnits) {
    hash = (((hash << 5) - hash) + character) & 0xFFFFFFFF;
  }
  return hash.toSigned(32).abs();
}

int getModulus(int num, int max) => num % max;

int getDigit(int number, int ntn) {
  var value = number;
  for (var i = 0; i < ntn; i++) {
    value ~/= 10;
  }
  return value % 10;
}

bool getBoolean(int number, int ntn) => getDigit(number, ntn) % 2 == 0;

double getAngle(double x, double y) => atan2(y, x) * 180 / pi;

double getUnit(int number, int range, [int index = 0]) {
  final value = (number % range).toDouble();
  if (index > 0 && (getDigit(number, index) % 2) == 0) {
    return -value;
  }
  return value;
}

Color getContrast(Color color) {
  final r = (color.r * 255.0).round().clamp(0, 255);
  final g = (color.g * 255.0).round().clamp(0, 255);
  final b = (color.b * 255.0).round().clamp(0, 255);
  final yiq = ((r * 299) + (g * 587) + (b * 114)) / 1000;
  return yiq >= 128 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
}

double lerpDouble(double a, double b, double t) {
  return (a + (b - a) * t);
}

double lerpRotate(double a, double b, double t) {
  a = a % 360;
  b = b % 360;
  if (a < 0) a = 360 + a;
  if (b < 0) b = 360 + b;
  if (a == b) return a;
  if (b - a > 180) {
    b = b - 360;
  }
  if (a - b > 180) {
    a = a - 360;
  }
  return (a + (b - a) * t);
}

double lerpRotate180(double a, double b, double t) {
  a = a % 180;
  b = b % 180;
  if (a < 0) a = 180 + a;
  if (b < 0) b = 180 + b;
  if (a == b) return a;
  if (b - a > 90) {
    b = b - 180;
  }
  if (a - b > 90) {
    a = a - 180;
  }
  return (a + (b - a) * t);
}
