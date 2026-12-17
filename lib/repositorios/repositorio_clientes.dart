import '../modelos/cliente.dart';

abstract class RepositorioClientes {
  Future<List<Cliente>> listar();

  Future<Cliente?> buscarPorId(String id);

  Future<Cliente> criar(Cliente cliente);

  Future<void> atualizar(Cliente cliente);

  Future<void> excluir(String id);
}
