import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:base32/base32.dart';

class TotpHelper {
  static const int _interval = 30;

  static String generateTOTP(String secret) {
    final counter = _timeCounter();
    final key = base32.decode(secret);

    final hmac = Hmac(sha1, key);
    final hash = hmac.convert(_intToBytes(counter)).bytes;

    final code = _truncate(hash);
    final otp = code % 1000000;

    return otp.toString().padLeft(6, '0');
  }

  static int _timeCounter() {
    final seconds = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    return seconds ~/ _interval;
  }

  static Uint8List _intToBytes(int value) {
    final bytes = Uint8List(8);
    for (int i = 7; i >= 0; i--) {
      bytes[i] = value & 0xff;
      value = value >> 8;
    }
    return bytes;
  }

  static int _truncate(List<int> hash) {
    final offset = hash.last & 0x0F;

    return ((hash[offset] & 0x7F) << 24) |
    ((hash[offset + 1] & 0xFF) << 16) |
    ((hash[offset + 2] & 0xFF) << 8) |
    (hash[offset + 3] & 0xFF);
  }
}