import 'enums.dart';

class Cliente {
  const Cliente({
    this.id,
    required this.nome,
    required this.sexo,
    required this.idade,
    required this.escolaridade,
    required this.estadoCivil,
    required this.limiteCredito,
  });

  final String? id;
  final String nome;
  final Sexo sexo;
  final int idade;
  final Escolaridade escolaridade;
  final EstadoCivil estadoCivil;
  final double limiteCredito;

  Cliente copiarCom({
    String? id,
    String? nome,
    Sexo? sexo,
    int? idade,
    Escolaridade? escolaridade,
    EstadoCivil? estadoCivil,
    double? limiteCredito,
  }) {
    return Cliente(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      sexo: sexo ?? this.sexo,
      idade: idade ?? this.idade,
      escolaridade: escolaridade ?? this.escolaridade,
      estadoCivil: estadoCivil ?? this.estadoCivil,
      limiteCredito: limiteCredito ?? this.limiteCredito,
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

  factory Cliente.deMapa(String id, Map<String, dynamic> mapa) {
    return Cliente(
      id: id,
      nome: mapa['nome'] as String,
      sexo: Sexo.porCodigo(mapa['sexo'] as int),
      idade: mapa['idade'] as int,
      escolaridade: Escolaridade.porCodigo(mapa['escolaridade'] as int),
      estadoCivil: EstadoCivil.porCodigo(mapa['estadoCivil'] as int),
      limiteCredito: (mapa['limiteCredito'] as num).toDouble(),
    );
  }
}
