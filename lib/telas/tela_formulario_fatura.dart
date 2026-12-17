import 'package:flutter/material.dart';

import '../modelos/enums.dart';
import '../modelos/fatura.dart';
import '../widgets/formatadores.dart';

const nomesMeses = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

class TelaFormularioFatura extends StatefulWidget {
  const TelaFormularioFatura(
      {super.key, required this.nomeCliente, this.fatura});

  final String nomeCliente;
  final Fatura? fatura;

  @override
  State<TelaFormularioFatura> createState() => _TelaFormularioFaturaState();
}

class _TelaFormularioFaturaState extends State<TelaFormularioFatura> {
  final _chaveFormulario = GlobalKey<FormState>();
  late final TextEditingController _ano;
  late final TextEditingController _valorFatura;
  late final TextEditingController _valorPago;
  late int _mes;
  late StatusPagamento _status;

  bool get _editando => widget.fatura != null;

  String _textoValor(double? valor) =>
      valor == null ? '' : valor.toStringAsFixed(2).replaceAll('.', ',');

  @override
  void initState() {
    super.initState();
    final fatura = widget.fatura;
    final hoje = DateTime.now();
    _ano = TextEditingController(text: (fatura?.ano ?? hoje.year).toString());
    _valorFatura =
        TextEditingController(text: _textoValor(fatura?.valorFatura));
    _valorPago = TextEditingController(text: _textoValor(fatura?.valorPago));
    _mes = fatura?.mes ?? hoje.month;
    _status = fatura?.status ?? StatusPagamento.pagoIntegral;
  }

  @override
  void dispose() {
    _ano.dispose();
    _valorFatura.dispose();
    _valorPago.dispose();
    super.dispose();
  }

  String? _validarAno(String? valor) {
    final ano = int.tryParse(valor?.trim() ?? '');
    if (ano == null) return 'Informe o ano';
    if (ano < 2000 || ano > 2100) return 'O ano deve estar entre 2000 e 2100';
    return null;
  }

  String? _validarValorFatura(String? valor) {
    if (lerValor(valor ?? '') == null) return 'Informe o valor da fatura';
    return null;
  }

  String? _validarValorPago(String? valor) {
    final pago = lerValor(valor ?? '');
    if (pago == null) return 'Informe o valor pago';
    if (pago < 0) return 'O valor pago não pode ser negativo';
    return null;
  }

  void _salvar() {
    if (!_chaveFormulario.currentState!.validate()) return;
    final fatura = Fatura(
      ano: int.parse(_ano.text.trim()),
      mes: _mes,
      valorFatura: lerValor(_valorFatura.text)!,
      valorPago: lerValor(_valorPago.text)!,
      status: _status,
    );
    Navigator.of(context).pop(fatura);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar fatura' : 'Nova fatura'),
      ),
      body: Form(
        key: _chaveFormulario,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Cliente: ${widget.nomeCliente}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<int>(
                    key: const Key('campo_mes'),
                    initialValue: _mes,
                    decoration: const InputDecoration(
                        labelText: 'Mês', border: OutlineInputBorder()),
                    items: [
                      for (var m = 1; m <= 12; m++)
                        DropdownMenuItem(
                            value: m, child: Text(nomesMeses[m - 1])),
                    ],
                    onChanged: (valor) => setState(() => _mes = valor!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    key: const Key('campo_ano'),
                    controller: _ano,
                    decoration: const InputDecoration(
                        labelText: 'Ano', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: _validarAno,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('campo_valor_fatura'),
              controller: _valorFatura,
              decoration: const InputDecoration(
                labelText: 'Valor da fatura',
                prefixText: 'NT\$ ',
                helperText:
                    'Pode ser negativo quando o cliente tem saldo a favor',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              validator: _validarValorFatura,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('campo_valor_pago'),
              controller: _valorPago,
              decoration: const InputDecoration(
                labelText: 'Valor pago',
                prefixText: 'NT\$ ',
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: _validarValorPago,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StatusPagamento>(
              key: const Key('campo_status'),
              initialValue: _status,
              decoration: const InputDecoration(
                  labelText: 'Status de pagamento',
                  border: OutlineInputBorder()),
              items: [
                for (final s in StatusPagamento.values)
                  DropdownMenuItem(value: s, child: Text(s.rotulo)),
              ],
              onChanged: (valor) => setState(() => _status = valor!),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('botao_salvar_fatura'),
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
