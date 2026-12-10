const _meses = [
  'jan.',
  'fev.',
  'mar.',
  'abr.',
  'maio',
  'jun.',
  'jul.',
  'ago.',
  'set.',
  'out.',
  'nov.',
  'dez.',
];

/// 2026-08-05 -> "05 ago. 2026".
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  return '$dia ${_meses[data.month - 1]} ${data.year}';
}

/// 12400 -> "12.400".
String formatarMilhar(int valor) {
  final digitos = valor.abs().toString();
  final buffer = StringBuffer(valor < 0 ? '-' : '');
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digitos[i]);
  }
  return buffer.toString();
}

/// Tempo desde [data]: "Agora", "Há 3 min", "Há 1 h", "Há 2 dias".
String formatarTempoRelativo(DateTime data, {DateTime? agora}) {
  final diferenca = (agora ?? DateTime.now()).difference(data);
  if (diferenca.inMinutes < 1) return 'Agora';
  if (diferenca.inHours < 1) return 'Há ${diferenca.inMinutes} min';
  if (diferenca.inDays < 1) return 'Há ${diferenca.inHours} h';
  final dias = diferenca.inDays;
  return 'Há $dias ${dias == 1 ? 'dia' : 'dias'}';
}

/// Minúsculas e sem acentos, para buscas: "Versão" -> "versao".
String normalizarTexto(String texto) {
  const com = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const sem = 'aaaaaeeeeiiiiooooouuuuc';
  var resultado = texto.toLowerCase();
  for (var i = 0; i < com.length; i++) {
    resultado = resultado.replaceAll(com[i], sem[i]);
  }
  return resultado;
}

/// 14:05.
String formatarHora(DateTime data) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(data.hour)}:${dois(data.minute)}';
}
