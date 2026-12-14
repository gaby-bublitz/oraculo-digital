final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// `true` se [valor] tem formato de e-mail (nome@dominio.ext).
bool emailValido(String valor) => _email.hasMatch(valor.trim());
