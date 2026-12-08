import 'package:flutter/services.dart';

class AppInputFormatters {
  AppInputFormatters._();

  /// Solo letras (incluye tildes, ñ, ü), espacios y guiones.
  static final soloLetras = FilteringTextInputFormatter.allow(
    RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s\-]'),
  );

  /// Solo dígitos.
  static final soloNumeros = FilteringTextInputFormatter.digitsOnly;

  /// Placa: solo números y letras MAYÚSCULAS (convierte minúsculas al instante).
  static final List<TextInputFormatter> placaList = [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
    _UpperCaseTextFormatter(),
  ];

  /// Compatibilidad: formatter único que convierte a mayúsculas y permite solo A-Z y 0-9.
  static final TextInputFormatter placa = _UpperCaseAlnumFormatter();

  /// Email: letras, números y símbolos comunes.
  static final email = FilteringTextInputFormatter.allow(
    RegExp(r'[a-zA-Z0-9@._\-+]'),
  );

  /// Licencia: SOLO números.
  static final licencia = FilteringTextInputFormatter.digitsOnly;

  /// Longitud máxima.
  static LengthLimitingTextInputFormatter maxLength(int length) =>
      LengthLimitingTextInputFormatter(length);
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class _UpperCaseAlnumFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned =
        newValue.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final offset = newValue.selection.baseOffset.clamp(0, cleaned.length);
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
