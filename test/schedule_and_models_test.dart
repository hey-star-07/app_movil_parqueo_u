import 'package:flutter_test/flutter_test.dart';
import 'package:parqueo_umsa/core/utils/input_formatters.dart';
import 'package:parqueo_umsa/core/utils/validators.dart';
import 'package:parqueo_umsa/features/denuncias/models/tipo_infraccion.dart';
import 'package:flutter/services.dart';

void main() {
  group('Validaciones y Formatters', () {
    test('email válido', () {
      expect(Validators.email('usuario@gmail.com'), isNull);
      expect(Validators.email('usuario@umsa.bo'), isNull);
      expect(Validators.email('sin-arroba'), isNotNull);
    });

    test('licencia válida', () {
      expect(Validators.licencia('1234567'), isNull);
      expect(Validators.licencia('LP-12345'), isNull);
      expect(Validators.licencia(''), isNotNull);
    });

    test('placa válida', () {
      expect(Validators.placa('1234ABC'), isNull);
      expect(Validators.placa('1234abc'), isNull);
      expect(Validators.placa('123'), isNotNull);
    });

    test('formatter de placa convierte a mayúsculas', () {
      final formatted = AppInputFormatters.placa.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '1234-abc!',
          selection: TextSelection.collapsed(offset: 9),
        ),
      );
      expect(formatted.text, '1234abc');
    });
  });

  test('TipoInfraccion.fromJson', () {
    final t = TipoInfraccion.fromJson({
      'TipoInfraccionID': 1,
      'Codigo': 'a',
      'Descripcion': 'Préstamo de roseta',
    });
    expect(t.tipoInfraccionId, 1);
    expect(t.codigo, 'a');
    expect(t.descripcion, 'Préstamo de roseta');
  });
}