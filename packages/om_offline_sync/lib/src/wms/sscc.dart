import 'dart:math';

import 'package:uuid/uuid.dart';

/// SSCC-18 (Serial Shipping Container Code, GS1 AI 00).
///
/// Layout used by the app (contract §4, packing): extension digit `0` +
/// 7-digit company prefix + 9-digit serial reference + GS1 check digit
/// (mod 10). Generated on the device, so packing works offline; the server
/// verifies the check digit and uniqueness within the organization.
abstract final class Sscc {
  static const length = 18;
  static const companyPrefixLength = 7;
  static const serialLength = 9;
  static const maxSerial = 999999999;

  /// GS1 mod-10 check digit of the first 17 digits: from the right, digits
  /// are weighted 3, 1, 3, 1, ...
  static int checkDigit(String first17) {
    assert(RegExp(r'^\d{17}$').hasMatch(first17), 'needs exactly 17 digits');
    var sum = 0;
    for (var i = 0; i < first17.length; i++) {
      final digit = first17.codeUnitAt(first17.length - 1 - i) - 48;
      sum += digit * (i.isEven ? 3 : 1);
    }
    return (10 - sum % 10) % 10;
  }

  /// `true` for 18 digits with a correct check digit.
  static bool isValid(String? code) {
    if (code == null || !RegExp(r'^\d{18}$').hasMatch(code)) return false;
    return checkDigit(code.substring(0, 17)) == code.codeUnitAt(17) - 48;
  }

  /// Builds an SSCC from [companyPrefix] (exactly 7 digits) and a [serial]
  /// number (0 – 999 999 999).
  static String generate({
    required String companyPrefix,
    required int serial,
    String extensionDigit = '0',
  }) {
    if (!RegExp(r'^\d{7}$').hasMatch(companyPrefix)) {
      throw ArgumentError.value(
        companyPrefix,
        'companyPrefix',
        'must be exactly $companyPrefixLength digits',
      );
    }
    if (!RegExp(r'^\d$').hasMatch(extensionDigit)) {
      throw ArgumentError.value(extensionDigit, 'extensionDigit', 'one digit');
    }
    if (serial < 0 || serial > maxSerial) {
      throw RangeError.range(serial, 0, maxSerial, 'serial');
    }
    final body =
        '$extensionDigit$companyPrefix${serial.toString().padLeft(serialLength, '0')}';
    return '$body${checkDigit(body)}';
  }

  /// Human-readable grouping: `(00) 0 5901234 123456789 7`.
  static String format(String sscc) {
    if (sscc.length != length) return sscc;
    return '(00) ${sscc.substring(0, 1)} ${sscc.substring(1, 8)} '
        '${sscc.substring(8, 17)} ${sscc.substring(17)}';
  }

  /// Normalizes a scanned value: drops spaces and the `(00)` / `00`
  /// application identifier of GS1-128 labels (a scanned label is
  /// `00` + 18 digits).
  static String normalize(String scanned) {
    var s = scanned.replaceAll(RegExp(r'[\s()\-]'), '');
    if (s.length == 20 && s.startsWith('00')) s = s.substring(2);
    return s;
  }
}

/// Generates new SSCC numbers on the device: a random 9-digit serial
/// reference under the configured company prefix. A collision (1 in 10^9) is
/// caught by the uniqueness check of the server.
class SsccGenerator {
  SsccGenerator({required this.companyPrefix, Random? random})
    : _random = random ?? Random.secure();

  final String companyPrefix;
  final Random _random;

  /// A new SSCC that is not in [taken].
  String next({Set<String> taken = const {}}) {
    for (var attempt = 0; attempt < 100; attempt++) {
      final code = Sscc.generate(
        companyPrefix: companyPrefix,
        serial: _random.nextInt(Sscc.maxSerial + 1),
      );
      if (!taken.contains(code)) return code;
    }
    throw StateError('could not generate a unique SSCC');
  }
}

/// A random UUID v4 (client-generated ids, e.g. `packageId`).
String newUuid() => const Uuid().v4();
