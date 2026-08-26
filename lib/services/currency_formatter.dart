import 'package:flutter/services.dart';

/// TextInputFormatter untuk memformat input angka secara otomatis dengan titik ribuan (e.g. 1.500.000)
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Ambil hanya digit angka
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Format dengan pemisah titik (.) tiap 3 digit dari belakang
    final formatted = cleanText.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Helper untuk memformat string angka biasa menjadi format titik ribuan (contoh: "1500000" -> "1.500.000")
String formatCurrencyWithDots(dynamic value) {
  if (value == null) return '';
  String cleanText = value.toString().replaceAll(RegExp(r'[^0-9]'), '');
  if (cleanText.isEmpty) return '';
  return cleanText.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}

/// Helper untuk membersihkan titik/Rp dari string nominal sebelum di-parse ke double
double? parseFormattedCurrency(String formattedInput) {
  final trimmed = formattedInput.trim();
  if (trimmed.isEmpty) return null;

  // Hapus prefix/simbol Rp dan spasi
  String sanitized = trimmed
      .replaceAll('Rp', '')
      .replaceAll('rp', '')
      .replaceAll(' ', '')
      .trim();

  if (sanitized.isEmpty) return null;

  // Tangani format Indonesia (koma sebagai desimal, misal: "1.500.000,50")
  if (sanitized.contains(',')) {
    final parts = sanitized.split(',');
    // Hapus titik ribuan di bagian angka bulat
    final integerPart = parts[0].replaceAll('.', '');
    final decimalPart = parts.length > 1 ? parts[1].replaceAll(RegExp(r'[^0-9]'), '') : '';
    
    if (integerPart.isEmpty && decimalPart.isEmpty) return null;
    
    final combined = decimalPart.isNotEmpty ? '$integerPart.$decimalPart' : integerPart;
    return double.tryParse(combined);
  }

  // Tangani format titik ribuan tanpa koma desimal (misal: "1.500.000")
  String cleanText = sanitized.replaceAll('.', '').replaceAll(RegExp(r'[^0-9]'), '');
  if (cleanText.isEmpty) return null;
  return double.tryParse(cleanText);
}
