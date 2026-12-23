int? horaAMinutos(String texto) {
  final partes = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$')
      .firstMatch(texto.trim());
  if (partes == null) return null;
  return int.parse(partes.group(1)!) * 60 + int.parse(partes.group(2)!);
}
