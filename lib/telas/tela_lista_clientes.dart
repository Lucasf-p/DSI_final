import 'package:flutter/material.dart';

import '../controladores/controlador_clientes.dart';
import '../modelos/cliente.dart';
import '../widgets/formatadores.dart';
import 'tela_detalhe_cliente.dart';
import 'tela_formulario_cliente.dart';

class TelaListaClientes extends StatefulWidget {
  const TelaListaClientes({super.key, required this.controlador});

  final ControladorClientes controlador;

  @override
  State<TelaListaClientes> createState() => _TelaListaClientesState();
}

class _TelaListaClientesState extends State<TelaListaClientes> {
  ControladorClientes get _controlador => widget.controlador;

  @override
  void initState() {
    super.initState();
    _controlador.carregar();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirFormulario({Cliente? cliente}) async {
    final resultado = await Navigator.of(context).push<Cliente>(
      MaterialPageRoute(
          builder: (_) => TelaFormularioCliente(cliente: cliente)),
    );
    if (resultado == null) return;
    try {
      await _controlador.salvar(resultado);
      _mostrarMensagem(
          cliente == null ? 'Cliente cadastrado' : 'Cliente atualizado');
    } catch (e) {
      _mostrarMensagem('Erro ao salvar o cliente');
    }
  }

  Future<void> _abrirDetalhe(Cliente cliente) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaDetalheCliente(
            repositorio: _controlador.repositorio, idCliente: cliente.id!),
      ),
    );
    await _controlador.carregar();
  }

  Future<void> _confirmarExclusao(Cliente cliente) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir cliente'),
        content: Text(
            'Deseja excluir ${cliente.nome}? As faturas do cliente também serão excluídas.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(contexto).pop(false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.of(contexto).pop(true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmado != true) return;
    try {
      await _controlador.excluir(cliente.id!);
      _mostrarMensagem('Cliente excluído');
    } catch (e) {
      _mostrarMensagem('Erro ao excluir o cliente');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('botao_novo_cliente'),
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.person_add),
        label: const Text('Novo cliente'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const Key('campo_busca'),
              decoration: const InputDecoration(
                hintText: 'Buscar por nome',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _controlador.filtrar,
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _controlador,
              builder: (context, _) => _construirConteudo(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirConteudo() {
    if (_controlador.carregando && _controlador.clientes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_controlador.erro != null) {
      return Center(child: Text(_controlador.erro!));
    }
    final clientes = _controlador.clientes;
    if (clientes.isEmpty) {
      return Center(
        child: Text(
          _controlador.filtro.isEmpty
              ? 'Nenhum cliente cadastrado'
              : 'Nenhum cliente encontrado',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: clientes.length,
      separatorBuilder: (context, indice) => const Divider(height: 1),
      itemBuilder: (context, indice) {
        final cliente = clientes[indice];
        return ListTile(
          leading: CircleAvatar(child: Text(cliente.nome[0].toUpperCase())),
          title: Text(cliente.nome),
          subtitle: Text(
            '${cliente.idade} anos · ${cliente.sexo.rotulo} · Limite ${formatarMoeda(cliente.limiteCredito)}'
            ' · ${cliente.faturas.length} fatura(s)',
          ),
          onTap: () => _abrirDetalhe(cliente),
          trailing: PopupMenuButton<String>(
            onSelected: (opcao) {
              if (opcao == 'editar') _abrirFormulario(cliente: cliente);
              if (opcao == 'excluir') _confirmarExclusao(cliente);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'editar', child: Text('Editar')),
              PopupMenuItem(value: 'excluir', child: Text('Excluir')),
            ],
          ),
        );
      },
    );
  }
}
