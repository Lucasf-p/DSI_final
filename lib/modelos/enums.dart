enum Sexo {
  masculino(1, 'Masculino'),
  feminino(2, 'Feminino');

  const Sexo(this.codigo, this.rotulo);

  final int codigo;
  final String rotulo;

  static Sexo porCodigo(int codigo) =>
      Sexo.values.firstWhere((s) => s.codigo == codigo);
}

enum Escolaridade {
  posGraduacao(1, 'Pós-graduação'),
  universidade(2, 'Universidade'),
  ensinoMedio(3, 'Ensino médio'),
  outros(4, 'Outros');

  const Escolaridade(this.codigo, this.rotulo);

  final int codigo;
  final String rotulo;

  static Escolaridade porCodigo(int codigo) =>
      Escolaridade.values.firstWhere((e) => e.codigo == codigo);
}

enum EstadoCivil {
  casado(1, 'Casado'),
  solteiro(2, 'Solteiro'),
  outros(3, 'Outros');

  const EstadoCivil(this.codigo, this.rotulo);

  final int codigo;
  final String rotulo;

  static EstadoCivil porCodigo(int codigo) =>
      EstadoCivil.values.firstWhere((e) => e.codigo == codigo);
}

enum StatusPagamento {
  semConsumo(-2, 'Sem consumo'),
  pagoIntegral(-1, 'Pago integralmente'),
  rotativo(0, 'Crédito rotativo'),
  atraso1(1, '1 mês de atraso'),
  atraso2(2, '2 meses de atraso'),
  atraso3(3, '3 meses de atraso'),
  atraso4(4, '4 meses de atraso'),
  atraso5(5, '5 meses de atraso'),
  atraso6(6, '6 meses de atraso'),
  atraso7(7, '7 meses de atraso'),
  atraso8(8, '8 meses de atraso'),
  atraso9(9, '9 meses ou mais de atraso');

  const StatusPagamento(this.codigo, this.rotulo);

  final int codigo;
  final String rotulo;

  bool get emAtraso => codigo > 0;

  static StatusPagamento porCodigo(int codigo) =>
      StatusPagamento.values.firstWhere((s) => s.codigo == codigo);
}
