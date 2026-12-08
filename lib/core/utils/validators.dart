class Validators {
  Validators._();

  // ============ GENÉRICOS ============
  static String? required(String? value, {String field = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio';
    }
    return null;
  }

  // ============ NOMBRE / APELLIDO ============
  static String? nombre(String? value, {String field = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio';
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return '$field debe tener al menos 2 caracteres';
    }
    if (trimmed.length > 100) {
      return '$field no puede exceder 100 caracteres';
    }
    final regex = RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s\-']+$");
    if (!regex.hasMatch(trimmed)) {
      return '$field solo puede contener letras, espacios y guiones';
    }
    return null;
  }

  // ============ CI ============
  static String? ci(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El CI es obligatorio';
    }
    final clean = value.trim();
    if (clean.length < 6 || clean.length > 10) {
      return 'El CI debe tener entre 6 y 10 dígitos';
    }
    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return 'El CI solo puede contener números';
    }
    return null;
  }

  // ============ EMAIL ============
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    final trimmed = value.trim();
    if (trimmed.length > 150) {
      return 'Correo demasiado largo';
    }
    final regex = RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\-\.]+$');
    if (!regex.hasMatch(trimmed)) {
      return 'Correo inválido (ej: usuario@umsa.bo)';
    }
    return null;
  }

  /// Correo institucional obligatorio terminado en @umsa.bo
  static String? umsaEmail(String? value) {
    final base = email(value);
    if (base != null) return base;
    final trimmed = value!.trim().toLowerCase();
    if (!trimmed.endsWith('@umsa.bo')) {
      return 'El correo debe terminar obligatoriamente en @umsa.bo';
    }
    return null;
  }

  // ============ PASSWORD ============
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (value.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    if (value.length > 50) {
      return 'Máximo 50 caracteres';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Confirma la contraseña';
    }
    if (value != original) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  // ============ TELÉFONO ============
  static String? telefono(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final regex = RegExp(r'^\+?\d{7,15}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Teléfono inválido (7-15 dígitos)';
    }
    return null;
  }

  // ============ PLACA ============
  /// Solo letras MAYÚSCULAS y números. 5-10 caracteres.
  static String? placa(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La placa es obligatoria';
    }
    final clean = value.trim();
    if (clean.length < 5 || clean.length > 10) {
      return 'Placa inválida (5-10 caracteres)';
    }
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(clean)) {
      return 'Solo se permiten números y letras mayúsculas';
    }
    return null;
  }

  // ============ NÚMEROS ============
  static String? numPersonas(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Requerido';
    }
    final n = int.tryParse(value.trim());
    if (n == null) return 'Debe ser un número';
    if (n < 1) return 'Debe ser mayor a 0';
    if (n > 50) return 'Máximo 50 personas';
    return null;
  }

  /// Licencia de conducir: SOLO números (5-15 dígitos).
  static String? licencia(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El número de licencia es obligatorio';
    }
    final clean = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return 'La licencia solo puede contener números';
    }
    if (clean.length < 5 || clean.length > 15) {
      return 'La licencia debe tener entre 5 y 15 dígitos';
    }
    return null;
  }

  // ============ MOTIVO / DESCRIPCIÓN ============
  static String? descripcion(
    String? value, {
    String field = 'Este campo',
    int min = 5,
    int max = 500,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio';
    }
    final trimmed = value.trim();
    if (trimmed.length < min) {
      return '$field debe tener al menos $min caracteres';
    }
    if (trimmed.length > max) {
      return '$field no puede exceder $max caracteres';
    }
    return null;
  }
}
