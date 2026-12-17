import '../modelos/cliente.dart';
import 'repositorio_clientes.dart';

class RepositorioClientesMemoria implements RepositorioClientes {
  RepositorioClientesMemoria({List<Cliente> iniciais = const []}) {
    for (final cliente in iniciais) {
      final id = _gerarId();
      _clientes[id] = cliente.copiarCom(id: id);
    }
  }

  final Map<String, Cliente> _clientes = {};
  int _proximoId = 1;

  String _gerarId() => (_proximoId++).toString();

  @override
  Future<List<Cliente>> listar() async {
    final lista = _clientes.values.toList();
    lista.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    return lista;
  }

  @override
  Future<Cliente?> buscarPorId(String id) async => _clientes[id];

  @override
  Future<Cliente> criar(Cliente cliente) async {
    final novo = cliente.copiarCom(id: _gerarId());
    _clientes[novo.id!] = novo;
    return novo;
  }

  @override
  Future<void> atualizar(Cliente cliente) async {
    final id = cliente.id;
    if (id == null || !_clientes.containsKey(id)) {
      throw StateError('Cliente não encontrado');
    }
    _clientes[id] = cliente;
  }

  @override
  Future<void> excluir(String id) async {
    _clientes.remove(id);
  }
}
