import 'package:firebase_database/firebase_database.dart';

import '../modelos/cliente.dart';
import '../modelos/fatura.dart';
import 'repositorio_clientes.dart';

class RepositorioClientesFirebase implements RepositorioClientes {
  RepositorioClientesFirebase({FirebaseDatabase? banco})
      : _banco = banco ?? FirebaseDatabase.instance;

  final FirebaseDatabase _banco;

  DatabaseReference get _clientes => _banco.ref('clientes');

  DatabaseReference get _faturas => _banco.ref('faturas');

  Map<String, dynamic> _converter(Object? valor) =>
      Map<String, dynamic>.from(valor as Map);

  List<Fatura> _lerFaturas(DataSnapshot snapshot) => [
        for (final filho in snapshot.children)
          if (filho.value is Map) Fatura.deMapa(_converter(filho.value)),
      ];

  @override
  Future<List<Cliente>> listar() async {
    final resultados = await Future.wait([_clientes.get(), _faturas.get()]);
    final snapshotClientes = resultados[0];
    final snapshotFaturas = resultados[1];
    final lista = [
      for (final filho in snapshotClientes.children)
        if (filho.value is Map)
          Cliente.deMapa(
            filho.key!,
            _converter(filho.value),
            faturas: _lerFaturas(snapshotFaturas.child(filho.key!)),
          ),
    ];
    lista.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    return lista;
  }

  @override
  Future<Cliente?> buscarPorId(String id) async {
    final resultados = await Future.wait(
        [_clientes.child(id).get(), _faturas.child(id).get()]);
    final snapshotCliente = resultados[0];
    if (!snapshotCliente.exists || snapshotCliente.value is! Map) return null;
    return Cliente.deMapa(id, _converter(snapshotCliente.value),
        faturas: _lerFaturas(resultados[1]));
  }

  @override
  Future<Cliente> criar(Cliente cliente) async {
    final referencia = _clientes.push();
    await referencia.set(cliente.paraMapa());
    return cliente.copiarCom(id: referencia.key, faturas: const []);
  }

  @override
  Future<void> atualizar(Cliente cliente) async {
    final id = cliente.id;
    if (id == null) throw StateError('Cliente sem id');
    await _clientes.child(id).set(cliente.paraMapa());
  }

  @override
  Future<void> excluir(String id) async {
    await _banco.ref().update({
      'clientes/$id': null,
      'faturas/$id': null,
    });
  }

  @override
  Future<void> salvarFatura(String idCliente, Fatura fatura,
      {String? idAnterior}) async {
    final alteracoes = <String, Object?>{
      'faturas/$idCliente/${fatura.id}': fatura.paraMapa(),
    };
    if (idAnterior != null && idAnterior != fatura.id) {
      alteracoes['faturas/$idCliente/$idAnterior'] = null;
    }
    await _banco.ref().update(alteracoes);
  }

  @override
  Future<void> excluirFatura(String idCliente, String idFatura) async {
    await _faturas.child(idCliente).child(idFatura).remove();
  }
}
