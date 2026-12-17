import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dsi_final/main.dart';
import 'package:dsi_final/modelos/cliente.dart';
import 'package:dsi_final/modelos/enums.dart';
import 'package:dsi_final/modelos/fatura.dart';
import 'package:dsi_final/repositorios/repositorio_clientes_memoria.dart';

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
    });

    test('Fatura é identificada pela competência', () {
      const fatura = Fatura(
        ano: 2005,
        mes: 9,
        valorFatura: 1000,
        valorPago: 400,
        status: StatusPagamento.atraso1,
      );
      expect(fatura.id, '2005-09');
      expect(fatura.saldoDevedor, 600);
      expect(Fatura.deMapa(fatura.paraMapa()).status, StatusPagamento.atraso1);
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
  });

  group('Telas', () {
    testWidgets('lista, cadastra e exclui cliente', (tester) async {
      await tester.pumpWidget(AppCredito(repositorio: RepositorioClientesMemoria(iniciais: clientesExemplo)));
      await tester.pumpAndSettle();

      expect(find.text('Ana Souza'), findsOneWidget);
      expect(find.text('Bruno Lima'), findsOneWidget);

      await tester.tap(find.byKey(const Key('botao_novo_cliente')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campo_nome')), 'Daniel Rocha');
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
      await tester.pumpWidget(AppCredito(repositorio: RepositorioClientesMemoria()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_novo_cliente')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao_salvar')));
      await tester.pumpAndSettle();

      expect(find.text('Informe o nome com pelo menos 3 letras'), findsOneWidget);
      expect(find.text('Informe a idade'), findsOneWidget);
      expect(find.text('Informe o limite de crédito'), findsOneWidget);
    });
  });
}
