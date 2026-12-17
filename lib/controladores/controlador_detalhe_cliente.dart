import 'package:flutter/foundation.dart';

import '../modelos/cliente.dart';
import '../modelos/fatura.dart';
import '../repositorios/repositorio_clientes.dart';

class ControladorDetalheCliente extends ChangeNotifier {
  ControladorDetalheCliente(this._repositorio, this.idCliente);

  final RepositorioClientes _repositorio;
  final String idCliente;

  Cliente? _cliente;
  bool _carregando = false;
  String? _erro;

  Cliente? get cliente => _cliente;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _cliente = await _repositorio.buscarPorId(idCliente);
      if (_cliente == null) _erro = 'Cliente não encontrado.';
    } catch (e) {
      _erro = 'Não foi possível carregar o cliente.';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> atualizarCliente(Cliente dados) async {
    await _repositorio.atualizar(dados.copiarCom(id: idCliente));
    await carregar();
  }

  Future<void> salvarFatura(Fatura fatura, {String? idAnterior}) async {
    final atual = _cliente;
    if (atual == null) throw StateError('Cliente não carregado');
    final mudouCompetencia = idAnterior == null || idAnterior != fatura.id;
    if (mudouCompetencia && atual.possuiFatura(fatura.id)) {
      throw FaturaDuplicada(fatura.competencia);
    }
    await _repositorio.salvarFatura(idCliente, fatura, idAnterior: idAnterior);
    await carregar();
  }

  Future<void> excluirFatura(String idFatura) async {
    await _repositorio.excluirFatura(idCliente, idFatura);
    await carregar();
  }
}

class FaturaDuplicada implements Exception {
  const FaturaDuplicada(this.competencia);

  final String competencia;

  @override
  String toString() => 'Já existe uma fatura para $competencia';
}
