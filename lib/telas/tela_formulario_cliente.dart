import 'package:flutter/material.dart';

import '../modelos/cliente.dart';
import '../modelos/enums.dart';
import '../widgets/formatadores.dart';

class TelaFormularioCliente extends StatefulWidget {
  const TelaFormularioCliente({super.key, this.cliente});

  final Cliente? cliente;

  @override
  State<TelaFormularioCliente> createState() => _TelaFormularioClienteState();
}

class _TelaFormularioClienteState extends State<TelaFormularioCliente> {
  final _chaveFormulario = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _idade;
  late final TextEditingController _limite;
  late Sexo _sexo;
  late Escolaridade _escolaridade;
  late EstadoCivil _estadoCivil;

  bool get _editando => widget.cliente != null;

  @override
  void initState() {
    super.initState();
    final cliente = widget.cliente;
    _nome = TextEditingController(text: cliente?.nome ?? '');
    _idade = TextEditingController(text: cliente?.idade.toString() ?? '');
    _limite = TextEditingController(
      text: cliente == null
          ? ''
          : cliente.limiteCredito.toStringAsFixed(2).replaceAll('.', ','),
    );
    _sexo = cliente?.sexo ?? Sexo.feminino;
    _escolaridade = cliente?.escolaridade ?? Escolaridade.universidade;
    _estadoCivil = cliente?.estadoCivil ?? EstadoCivil.solteiro;
  }

  @override
  void dispose() {
    _nome.dispose();
    _idade.dispose();
    _limite.dispose();
    super.dispose();
  }

  String? _validarNome(String? valor) {
    if (valor == null || valor.trim().length < 3) {
      return 'Informe o nome com pelo menos 3 letras';
    }
    return null;
  }

  String? _validarIdade(String? valor) {
    final idade = int.tryParse(valor?.trim() ?? '');
    if (idade == null) return 'Informe a idade';
    if (idade < 18 || idade > 100) {
      return 'A idade deve estar entre 18 e 100 anos';
    }
    return null;
  }

  String? _validarLimite(String? valor) {
    final limite = lerValor(valor ?? '');
    if (limite == null) return 'Informe o limite de crédito';
    if (limite <= 0) return 'O limite deve ser maior que zero';
    return null;
  }

  void _salvar() {
    if (!_chaveFormulario.currentState!.validate()) return;
    final cliente = Cliente(
      id: widget.cliente?.id,
      nome: _nome.text.trim(),
      sexo: _sexo,
      idade: int.parse(_idade.text.trim()),
      escolaridade: _escolaridade,
      estadoCivil: _estadoCivil,
      limiteCredito: lerValor(_limite.text)!,
    );
    Navigator.of(context).pop(cliente);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar cliente' : 'Novo cliente'),
      ),
      body: Form(
        key: _chaveFormulario,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('campo_nome'),
              controller: _nome,
              decoration: const InputDecoration(
                  labelText: 'Nome', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.words,
              validator: _validarNome,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('campo_idade'),
              controller: _idade,
              decoration: const InputDecoration(
                  labelText: 'Idade', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              validator: _validarIdade,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('campo_limite'),
              controller: _limite,
              decoration: const InputDecoration(
                labelText: 'Limite de crédito',
                prefixText: 'NT\$ ',
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: _validarLimite,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Sexo>(
              initialValue: _sexo,
              decoration: const InputDecoration(
                  labelText: 'Sexo', border: OutlineInputBorder()),
              items: [
                for (final s in Sexo.values)
                  DropdownMenuItem(value: s, child: Text(s.rotulo)),
              ],
              onChanged: (valor) => setState(() => _sexo = valor!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Escolaridade>(
              initialValue: _escolaridade,
              decoration: const InputDecoration(
                  labelText: 'Escolaridade', border: OutlineInputBorder()),
              items: [
                for (final e in Escolaridade.values)
                  DropdownMenuItem(value: e, child: Text(e.rotulo)),
              ],
              onChanged: (valor) => setState(() => _escolaridade = valor!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EstadoCivil>(
              initialValue: _estadoCivil,
              decoration: const InputDecoration(
                  labelText: 'Estado civil', border: OutlineInputBorder()),
              items: [
                for (final e in EstadoCivil.values)
                  DropdownMenuItem(value: e, child: Text(e.rotulo)),
              ],
              onChanged: (valor) => setState(() => _estadoCivil = valor!),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('botao_salvar'),
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
