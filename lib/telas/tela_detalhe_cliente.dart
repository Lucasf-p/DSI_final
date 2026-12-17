import 'package:flutter/material.dart';

import '../controladores/controlador_detalhe_cliente.dart';
import '../modelos/cliente.dart';
import '../modelos/fatura.dart';
import '../repositorios/repositorio_clientes.dart';
import '../widgets/formatadores.dart';
import 'tela_formulario_cliente.dart';
import 'tela_formulario_fatura.dart';

class TelaDetalheCliente extends StatefulWidget {
  const TelaDetalheCliente(
      {super.key, required this.repositorio, required this.idCliente});

  final RepositorioClientes repositorio;
  final String idCliente;

  @override
  State<TelaDetalheCliente> createState() => _TelaDetalheClienteState();
}

class _TelaDetalheClienteState extends State<TelaDetalheCliente> {
  late final ControladorDetalheCliente _controlador =
      ControladorDetalheCliente(widget.repositorio, widget.idCliente);

  @override
  void initState() {
    super.initState();
    _controlador.carregar();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _editarCliente(Cliente cliente) async {
    final resultado = await Navigator.of(context).push<Cliente>(
      MaterialPageRoute(
          builder: (_) => TelaFormularioCliente(cliente: cliente)),
    );
    if (resultado == null) return;
    try {
      await _controlador.atualizarCliente(resultado);
      _mostrarMensagem('Cliente atualizado');
    } catch (e) {
      _mostrarMensagem('Erro ao atualizar o cliente');
    }
  }

  Future<void> _abrirFormularioFatura(Cliente cliente, {Fatura? fatura}) async {
    final resultado = await Navigator.of(context).push<Fatura>(
      MaterialPageRoute(
        builder: (_) =>
            TelaFormularioFatura(nomeCliente: cliente.nome, fatura: fatura),
      ),
    );
    if (resultado == null) return;
    try {
      await _controlador.salvarFatura(resultado, idAnterior: fatura?.id);
      _mostrarMensagem(
          fatura == null ? 'Fatura cadastrada' : 'Fatura atualizada');
    } on FaturaDuplicada catch (e) {
      _mostrarMensagem(e.toString());
    } catch (e) {
      _mostrarMensagem('Erro ao salvar a fatura');
    }
  }

  Future<void> _confirmarExclusaoFatura(Fatura fatura) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir fatura'),
        content: Text('Deseja excluir a fatura de ${fatura.competencia}?'),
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
      await _controlador.excluirFatura(fatura.id);
      _mostrarMensagem('Fatura excluída');
    } catch (e) {
      _mostrarMensagem('Erro ao excluir a fatura');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controlador,
      builder: (context, _) {
        final cliente = _controlador.cliente;
        return Scaffold(
          appBar: AppBar(
            title: Text(cliente?.nome ?? 'Cliente'),
            actions: [
              if (cliente != null)
                IconButton(
                  key: const Key('botao_editar_cliente'),
                  tooltip: 'Editar cliente',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editarCliente(cliente),
                ),
            ],
          ),
          floatingActionButton: cliente == null
              ? null
              : FloatingActionButton.extended(
                  key: const Key('botao_nova_fatura'),
                  onPressed: () => _abrirFormularioFatura(cliente),
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Nova fatura'),
                ),
          body: _construirCorpo(cliente),
        );
      },
    );
  }

  Widget _construirCorpo(Cliente? cliente) {
    if (cliente == null) {
      if (_controlador.erro != null) {
        return Center(child: Text(_controlador.erro!));
      }
      return const Center(child: CircularProgressIndicator());
    }
    final faturas = cliente.faturasOrdenadas;
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        _CartaoCliente(cliente: cliente),
        _CartaoResumo(cliente: cliente),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Faturas (${faturas.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (faturas.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Nenhuma fatura cadastrada')),
          ),
        for (final fatura in faturas) ...[
          _ItemFatura(
            fatura: fatura,
            aoEditar: () => _abrirFormularioFatura(cliente, fatura: fatura),
            aoExcluir: () => _confirmarExclusaoFatura(fatura),
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}

class _CartaoCliente extends StatelessWidget {
  const _CartaoCliente({required this.cliente});

  final Cliente cliente;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodyMedium;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cliente.nome, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
                '${cliente.idade} anos · ${cliente.sexo.rotulo} · ${cliente.estadoCivil.rotulo}',
                style: estilo),
            Text('Escolaridade: ${cliente.escolaridade.rotulo}', style: estilo),
            Text('Limite de crédito: ${formatarMoeda(cliente.limiteCredito)}',
                style: estilo),
          ],
        ),
      ),
    );
  }
}

class _CartaoResumo extends StatelessWidget {
  const _CartaoResumo({required this.cliente});

  final Cliente cliente;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _Indicador(
                rotulo: 'Total faturado',
                valor: formatarMoeda(cliente.totalFaturado)),
            _Indicador(
                rotulo: 'Total pago', valor: formatarMoeda(cliente.totalPago)),
            _Indicador(
                rotulo: 'Saldo devedor',
                valor: formatarMoeda(cliente.saldoDevedor)),
            _Indicador(
                rotulo: 'Meses em atraso', valor: '${cliente.mesesEmAtraso}'),
            _Indicador(
              rotulo: 'Uso do limite (última fatura)',
              valor:
                  '${(cliente.usoDoLimite * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
            ),
          ],
        ),
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(rotulo, style: tema.labelMedium),
        Text(valor, style: tema.titleMedium),
      ],
    );
  }
}

class _ItemFatura extends StatelessWidget {
  const _ItemFatura(
      {required this.fatura, required this.aoEditar, required this.aoExcluir});

  final Fatura fatura;
  final VoidCallback aoEditar;
  final VoidCallback aoExcluir;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final emAtraso = fatura.status.emAtraso;
    return ListTile(
      leading: Icon(
        emAtraso ? Icons.warning_amber : Icons.check_circle_outline,
        color: emAtraso ? cores.error : cores.primary,
      ),
      title: Text(fatura.competencia),
      subtitle: Text(
        'Fatura ${formatarMoeda(fatura.valorFatura)} · Pago ${formatarMoeda(fatura.valorPago)}\n${fatura.status.rotulo}',
      ),
      isThreeLine: true,
      onTap: aoEditar,
      trailing: PopupMenuButton<String>(
        onSelected: (opcao) {
          if (opcao == 'editar') aoEditar();
          if (opcao == 'excluir') aoExcluir();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'editar', child: Text('Editar')),
          PopupMenuItem(value: 'excluir', child: Text('Excluir')),
        ],
      ),
    );
  }
}
