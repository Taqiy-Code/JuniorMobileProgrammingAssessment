import 'dart:convert';

class BarcodeValidationResult {
  final bool isValid;
  final String message;
  final String? barcodeType;
  final Map<String, dynamic>? parsedData;

  BarcodeValidationResult({
    required this.isValid,
    required this.message,
    this.barcodeType,
    this.parsedData,
  });

  factory BarcodeValidationResult.valid({
    required String message,
    required String barcodeType,
    Map<String, dynamic>? parsedData,
  }) {
    return BarcodeValidationResult(
      isValid: true,
      message: message,
      barcodeType: barcodeType,
      parsedData: parsedData,
    );
  }

  factory BarcodeValidationResult.invalid(String message) {
    return BarcodeValidationResult(
      isValid: false,
      message: message,
    );
  }
}

class BarcodeValidator {
  static const String typeTiketKunjungan = 'TIKET_KUNJUNGAN';
  static const String typeIdPasien = 'ID_PASIEN';
  static const String typeJsonPasien = 'DATA_PASIEN_JSON';

  static BarcodeValidationResult validate(String? rawCode) {
    if (rawCode == null || rawCode.trim().isEmpty) {
      return BarcodeValidationResult.invalid(
        'Barcode tidak boleh kosong atau tidak dapat dibaca.',
      );
    }

    final code = rawCode.trim();

    
    if (code.toUpperCase().startsWith('SEHATSELALU-VISIT-')) {
      final parts = code.split('-');
      if (parts.length >= 3) {
        final visitId = parts[2];
        final tanggal = parts.length >= 4 ? parts.sublist(3).join('-') : '';
        return BarcodeValidationResult.valid(
          message: 'Tiket Kunjungan Valid',
          barcodeType: typeTiketKunjungan,
          parsedData: {
            'visitId': visitId,
            'tanggal': tanggal,
            'raw': code,
          },
        );
      } else {
        return BarcodeValidationResult.invalid(
          'Format kode tiket kunjungan Sehat Selalu tidak lengkap.',
        );
      }
    }

    final patientPrefixRegex = RegExp(r'^SEHATSELALU-(PATIENT|PASIEN|USER)-(.+)$', caseSensitive: false);
    final patientMatch = patientPrefixRegex.firstMatch(code);
    if (patientMatch != null) {
      final userId = patientMatch.group(2);
      if (userId != null && userId.isNotEmpty) {
        return BarcodeValidationResult.valid(
          message: 'ID Pasien Sehat Selalu Valid',
          barcodeType: typeIdPasien,
          parsedData: {
            'userId': userId,
            'raw': code,
          },
        );
      }
    }

    // 3. Format JSON Pasien
    if (code.startsWith('{') && code.endsWith('}')) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(code);
        final hasNama = jsonMap.containsKey('nama_pengguna') ||
            jsonMap.containsKey('nama') ||
            jsonMap.containsKey('name');
        final hasEmail = jsonMap.containsKey('email');
        final hasId = jsonMap.containsKey('id') || jsonMap.containsKey('id_pengguna');

        if (hasNama || hasEmail || hasId) {
          return BarcodeValidationResult.valid(
            message: 'Data JSON Pasien Valid',
            barcodeType: typeJsonPasien,
            parsedData: jsonMap,
          );
        } else {
          return BarcodeValidationResult.invalid(
            'Struktur data JSON barcode tidak memiliki informasi identitas pasien yang sah.',
          );
        }
      } catch (_) {
        return BarcodeValidationResult.invalid(
          'Format JSON pada barcode tidak valid.',
        );
      }
    }

    // 4. Format UUID atau Integer ID
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    final numericRegex = RegExp(r'^\d+$');

    if (uuidRegex.hasMatch(code) || numericRegex.hasMatch(code)) {
      return BarcodeValidationResult.valid(
        message: 'ID Pasien Valid',
        barcodeType: typeIdPasien,
        parsedData: {
          'userId': code,
          'raw': code,
        },
      );
    }

    // 5. URL external or unrecognized format -> Invalid
    if (code.startsWith('http://') || code.startsWith('https://')) {
      return BarcodeValidationResult.invalid(
        'Barcode berupa tautan web eksternal dan bukan barcode resmi Sehat Selalu.',
      );
    }

    return BarcodeValidationResult.invalid(
      'Format barcode tidak dikenal.\nBarcode harus dari Sehat Selalu resmi.',
    );
  }
}
