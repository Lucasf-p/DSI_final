import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dsi_final/controladores/controlador_detalhe_cliente.dart';
import 'package:dsi_final/main.dart';
import 'package:dsi_final/modelos/cliente.dart';
import 'package:dsi_final/modelos/enums.dart';
import 'package:dsi_final/modelos/fatura.dart';
import 'package:dsi_final/repositorios/repositorio_clientes_memoria.dart';

const faturaSetembro = Fatura(
  ano: 2005,
  mes: 9,
  valorFatura: 1000,
  valorPago: 400,
  status: StatusPagamento.atraso1,
);

void main() {
  group('Modelos', () {
    test('Cliente converte para mapa e volta', () {
      const cliente = Cliente(
        id: 'abc',
        nome: 'Teste',
        sexo: Sexo.masculino,
        idade: 30,
        escolaridade: Escolaridade.ensinoMedio,
        estadoCivil: EstadoCivil.outros,
        limiteCredito: 1500.5,
      );
      final copia = Cliente.deMapa('abc', cliente.paraMapa());
      expect(copia.nome, 'Teste');
      expect(copia.sexo, Sexo.masculino);
      expect(copia.escolaridade, Escolaridade.ensinoMedio);
      expect(copia.limiteCredito, 1500.5);
      expect(cliente.paraMapa().containsKey('faturas'), isFalse);
    });

    test('Fatura é identificada pela competência', () {
      expect(faturaSetembro.id, '2005-09');
      expect(faturaSetembro.saldoDevedor, 600);
      expect(Fatura.deMapa(faturaSetembro.paraMapa()).status,
          StatusPagamento.atraso1);
    });

    test('Cliente calcula totais a partir das faturas', () {
      final cliente = clientesExemplo[1];
      expect(cliente.faturas.length, 3);
      expect(cliente.totalFaturado, 134300);
      expect(cliente.totalPago, 1500);
      expect(cliente.mesesEmAtraso, 3);
      expect(cliente.faturasOrdenadas.first.id, '2005-09');
    });
  });

  group('Repositório em memória', () {
    test('CRUD de clientes', () async {
      final repositorio = RepositorioClientesMemoria();
      final criado = await repositorio.criar(clientesExemplo.first);
      expect(criado.id, isNotNull);
      expect((await repositorio.listar()).length, 1);

      await repositorio.atualizar(criado.copiarCom(nome: 'Ana Alterada'));
      expect((await repositorio.buscarPorId(criado.id!))!.nome, 'Ana Alterada');

      await repositorio.excluir(criado.id!);
      expect(await repositorio.listar(), isEmpty);
    });

    test('CRUD de faturas dentro do cliente', () async {
      final repositorio =
          RepositorioClientesMemoria(iniciais: [clientesExemplo.first]);
      final id = (await repositorio.listar()).first.id!;
      expect((await repositorio.buscarPorId(id))!.faturas.length, 2);

      await repositorio.salvarFatura(id, faturaSetembro.copiarCom(mes: 10));
      expect((await repositorio.buscarPorId(id))!.faturas.length, 3);

      await repositorio.salvarFatura(id, faturaSetembro.copiarCom(mes: 11),
          idAnterior: '2005-10');
      final cliente = (await repositorio.buscarPorId(id))!;
      expect(cliente.possuiFatura('2005-10'), isFalse);
      expect(cliente.possuiFatura('2005-11'), isTrue);

      await repositorio.excluirFatura(id, '2005-11');
      expect((await repositorio.buscarPorId(id))!.faturas.length, 2);
    });

    test('excluir cliente exclui as faturas', () async {
      final repositorio =
          RepositorioClientesMemoria(iniciais: [clientesExemplo.first]);
      final id = (await repositorio.listar()).first.id!;
      await repositorio.excluir(id);
      final recriado = await repositorio.criar(clientesExemplo.first);
      expect(await repositorio.buscarPorId(id), isNull);
      expect((await repositorio.buscarPorId(recriado.id!))!.faturas, isEmpty);
    });

    test('fatura não pode ser criada para cliente inexistente', () async {
      final repositorio = RepositorioClientesMemoria();
      expect(() => repositorio.salvarFatura('x', faturaSetembro),
          throwsStateError);
    });
  });

  group('Controlador de detalhe', () {
    test('impede duas faturas na mesma competência', () async {
      final repositorio =
          RepositorioClientesMemoria(iniciais: [clientesExemplo.first]);
      final id = (await repositorio.listar()).first.id!;
      final controlador = ControladorDetalheCliente(repositorio, id);
      await controlador.carregar();

      expect(() => controlador.salvarFatura(faturaSetembro),
          throwsA(isA<FaturaDuplicada>()));

      await controlador.salvarFatura(faturaSetembro, idAnterior: '2005-09');
      expect(controlador.cliente!.faturas.length, 2);
      expect(controlador.cliente!.faturasOrdenadas.first.valorFatura, 1000);
    });
  });

  group('Telas', () {
    testWidgets('lista, cadastra e exclui cliente', (tester) async {
      await tester.pumpWidget(AppCredito(
          repositorio: RepositorioClientesMemoria(iniciais: clientesExemplo)));
      await tester.pumpAndSettle();

      expect(find.text('Ana Souza'), findsOneWidget);
      expect(find.text('Bruno Lima'), findsOneWidget);

      await tester.tap(find.byKey(const Key('botao_novo_cliente')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('campo_nome')), 'Daniel Rocha');
      await tester.enterText(find.byKey(const Key('campo_idade')), '41');
      await tester.enterText(find.byKey(const Key('campo_limite')), '80000');
      await tester.tap(find.byKey(const Key('botao_salvar')));
      await tester.pumpAndSettle();

      expect(find.text('Daniel Rocha'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('campo_busca')), 'daniel');
      await tester.pumpAndSettle();
      expect(find.text('Ana Souza'), findsNothing);

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(find.text('Daniel Rocha'), findsNothing);
      expect(find.text('Nenhum cliente encontrado'), findsOneWidget);
    });

    testWidgets('valida campos obrigatórios', (tester) async {
      await tester
          .pumpWidget(AppCredito(repositorio: RepositorioClientesMemoria()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_novo_cliente')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_salvar')));
      await tester.pumpAndSettle();

      expect(
          find.text('Informe o nome com pelo menos 3 letras'), findsOneWidget);
      expect(find.text('Informe a idade'), findsOneWidget);
      expect(find.text('Informe o limite de crédito'), findsOneWidget);
    });

    testWidgets('detalhe mostra faturas e permite cadastrar e excluir',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(AppCredito(
          repositorio: RepositorioClientesMemoria(iniciais: clientesExemplo)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ana Souza'));
      await tester.pumpAndSettle();
      expect(find.text('Faturas (2)'), findsOneWidget);
      expect(find.text('09/2005'), findsOneWidget);

      await tester.tap(find.byKey(const Key('botao_nova_fatura')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campo_ano')), '2005');
      await tester.enterText(
          find.byKey(const Key('campo_valor_fatura')), '2500,50');
      await tester.enterText(
          find.byKey(const Key('campo_valor_pago')), '2500,50');
      await tester.tap(find.byKey(const Key('campo_mes')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Outubro').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_salvar_fatura')));
      await tester.pumpAndSettle();

      expect(find.text('Faturas (3)'), findsOneWidget);
      expect(find.text('10/2005'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(find.text('Faturas (2)'), findsOneWidget);
      expect(find.text('10/2005'), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.textContaining('2 fatura(s)'), findsOneWidget);
    });

    testWidgets('não permite fatura duplicada na mesma competência',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(AppCredito(
          repositorio: RepositorioClientesMemoria(iniciais: clientesExemplo)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ana Souza'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('botao_nova_fatura')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campo_ano')), '2005');
      await tester.enterText(
          find.byKey(const Key('campo_valor_fatura')), '100');
      await tester.enterText(find.byKey(const Key('campo_valor_pago')), '100');
      await tester.tap(find.byKey(const Key('campo_mes')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Setembro').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_salvar_fatura')));
      await tester.pumpAndSettle();

      expect(find.text('Já existe uma fatura para 09/2005'), findsOneWidget);
      expect(find.text('Faturas (2)'), findsOneWidget);
    });
  });
}
