import 'package:flutter/foundation.dart';

import '../modelos/cliente.dart';
import '../repositorios/repositorio_clientes.dart';

class ControladorClientes extends ChangeNotifier {
  ControladorClientes(this._repositorio);

  final RepositorioClientes _repositorio;

  List<Cliente> _clientes = [];
  bool _carregando = false;
  String? _erro;
  String _filtro = '';

  RepositorioClientes get repositorio => _repositorio;
  bool get carregando => _carregando;
  String? get erro => _erro;
  String get filtro => _filtro;

  List<Cliente> get clientes {
    if (_filtro.isEmpty) return List.unmodifiable(_clientes);
    final termo = _filtro.toLowerCase();
    return _clientes
        .where((c) => c.nome.toLowerCase().contains(termo))
        .toList();
  }

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _clientes = await _repositorio.listar();
    } catch (e) {
      _erro = 'Não foi possível carregar os clientes.';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void filtrar(String termo) {
    _filtro = termo.trim();
    notifyListeners();
  }

  Future<void> salvar(Cliente cliente) async {
    if (cliente.id == null) {
      await _repositorio.criar(cliente);
    } else {
      await _repositorio.atualizar(cliente);
    }
    await carregar();
  }

  Future<void> excluir(String id) async {
    await _repositorio.excluir(id);
    await carregar();
  }
}
