String formatarMoeda(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) buffer.write('.');
    buffer.write(inteiro[i]);
  }
  return '${negativo ? '-' : ''}NT\$ $buffer,${partes[1]}';
}

double? lerValor(String texto) {
  final limpo = texto.trim().replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(limpo);
}
