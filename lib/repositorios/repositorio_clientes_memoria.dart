import '../modelos/cliente.dart';
import '../modelos/fatura.dart';
import 'repositorio_clientes.dart';

class RepositorioClientesMemoria implements RepositorioClientes {
  RepositorioClientesMemoria({List<Cliente> iniciais = const []}) {
    for (final cliente in iniciais) {
      final id = _gerarId();
      _clientes[id] = cliente.copiarCom(id: id, faturas: const []);
      _faturas[id] = {for (final f in cliente.faturas) f.id: f};
    }
  }

  final Map<String, Cliente> _clientes = {};
  final Map<String, Map<String, Fatura>> _faturas = {};
  int _proximoId = 1;

  String _gerarId() => (_proximoId++).toString();

  Cliente _montar(Cliente cliente) =>
      cliente.copiarCom(faturas: (_faturas[cliente.id] ?? {}).values.toList());

  void _garantirCliente(String id) {
    if (!_clientes.containsKey(id)) throw StateError('Cliente não encontrado');
  }

  @override
  Future<List<Cliente>> listar() async {
    final lista = _clientes.values.map(_montar).toList();
    lista.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    return lista;
  }

  @override
  Future<Cliente?> buscarPorId(String id) async {
    final cliente = _clientes[id];
    return cliente == null ? null : _montar(cliente);
  }

  @override
  Future<Cliente> criar(Cliente cliente) async {
    final novo = cliente.copiarCom(id: _gerarId(), faturas: const []);
    _clientes[novo.id!] = novo;
    _faturas[novo.id!] = {};
    return novo;
  }

  @override
  Future<void> atualizar(Cliente cliente) async {
    final id = cliente.id;
    if (id == null) throw StateError('Cliente sem id');
    _garantirCliente(id);
    _clientes[id] = cliente.copiarCom(faturas: const []);
  }

  @override
  Future<void> excluir(String id) async {
    _clientes.remove(id);
    _faturas.remove(id);
  }

  @override
  Future<void> salvarFatura(String idCliente, Fatura fatura,
      {String? idAnterior}) async {
    _garantirCliente(idCliente);
    final faturas = _faturas.putIfAbsent(idCliente, () => {});
    if (idAnterior != null && idAnterior != fatura.id) {
      faturas.remove(idAnterior);
    }
    faturas[fatura.id] = fatura;
  }

  @override
  Future<void> excluirFatura(String idCliente, String idFatura) async {
    _faturas[idCliente]?.remove(idFatura);
  }
}
