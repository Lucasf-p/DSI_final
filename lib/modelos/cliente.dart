import 'enums.dart';
import 'fatura.dart';

class Cliente {
  const Cliente({
    this.id,
    required this.nome,
    required this.sexo,
    required this.idade,
    required this.escolaridade,
    required this.estadoCivil,
    required this.limiteCredito,
    this.faturas = const [],
  });

  final String? id;
  final String nome;
  final Sexo sexo;
  final int idade;
  final Escolaridade escolaridade;
  final EstadoCivil estadoCivil;
  final double limiteCredito;
  final List<Fatura> faturas;

  List<Fatura> get faturasOrdenadas {
    final lista = [...faturas];
    lista.sort((a, b) => b.id.compareTo(a.id));
    return lista;
  }

  double get totalFaturado =>
      faturas.fold(0, (soma, f) => soma + f.valorFatura);

  double get totalPago => faturas.fold(0, (soma, f) => soma + f.valorPago);

  double get saldoDevedor => totalFaturado - totalPago;

  int get mesesEmAtraso => faturas.where((f) => f.status.emAtraso).length;

  double get usoDoLimite {
    final ultimas = faturasOrdenadas;
    if (ultimas.isEmpty || limiteCredito == 0) return 0;
    return ultimas.first.valorFatura / limiteCredito;
  }

  bool possuiFatura(String idFatura) => faturas.any((f) => f.id == idFatura);

  Cliente copiarCom({
    String? id,
    String? nome,
    Sexo? sexo,
    int? idade,
    Escolaridade? escolaridade,
    EstadoCivil? estadoCivil,
    double? limiteCredito,
    List<Fatura>? faturas,
  }) {
    return Cliente(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      sexo: sexo ?? this.sexo,
      idade: idade ?? this.idade,
      escolaridade: escolaridade ?? this.escolaridade,
      estadoCivil: estadoCivil ?? this.estadoCivil,
      limiteCredito: limiteCredito ?? this.limiteCredito,
      faturas: faturas ?? this.faturas,
    );
  }

  Map<String, dynamic> paraMapa() {
    return {
      'nome': nome,
      'sexo': sexo.codigo,
      'idade': idade,
      'escolaridade': escolaridade.codigo,
      'estadoCivil': estadoCivil.codigo,
      'limiteCredito': limiteCredito,
    };
  }

  factory Cliente.deMapa(String id, Map<String, dynamic> mapa,
      {List<Fatura> faturas = const []}) {
    return Cliente(
      id: id,
      nome: mapa['nome'] as String,
      sexo: Sexo.porCodigo(mapa['sexo'] as int),
      idade: mapa['idade'] as int,
      escolaridade: Escolaridade.porCodigo(mapa['escolaridade'] as int),
      estadoCivil: EstadoCivil.porCodigo(mapa['estadoCivil'] as int),
      limiteCredito: (mapa['limiteCredito'] as num).toDouble(),
      faturas: faturas,
    );
  }
}
