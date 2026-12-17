import '../modelos/cliente.dart';
import '../modelos/fatura.dart';

abstract class RepositorioClientes {
  Future<List<Cliente>> listar();

  Future<Cliente?> buscarPorId(String id);

  Future<Cliente> criar(Cliente cliente);

  Future<void> atualizar(Cliente cliente);

  Future<void> excluir(String id);

  Future<void> salvarFatura(String idCliente, Fatura fatura,
      {String? idAnterior});

  Future<void> excluirFatura(String idCliente, String idFatura);
}
