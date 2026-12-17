import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'controladores/controlador_clientes.dart';
import 'firebase_options.dart';
import 'modelos/cliente.dart';
import 'modelos/enums.dart';
import 'modelos/fatura.dart';
import 'repositorios/repositorio_clientes.dart';
import 'repositorios/repositorio_clientes_firebase.dart';
import 'telas/tela_lista_clientes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(AppCredito(repositorio: RepositorioClientesFirebase()));
}

const clientesExemplo = [
  Cliente(
    nome: 'Ana Souza',
    sexo: Sexo.feminino,
    idade: 34,
    escolaridade: Escolaridade.posGraduacao,
    estadoCivil: EstadoCivil.casado,
    limiteCredito: 200000,
    faturas: [
      Fatura(
          ano: 2005,
          mes: 8,
          valorFatura: 15000,
          valorPago: 15000,
          status: StatusPagamento.pagoIntegral),
      Fatura(
          ano: 2005,
          mes: 9,
          valorFatura: 18200,
          valorPago: 18200,
          status: StatusPagamento.pagoIntegral),
    ],
  ),
  Cliente(
    nome: 'Bruno Lima',
    sexo: Sexo.masculino,
    idade: 27,
    escolaridade: Escolaridade.universidade,
    estadoCivil: EstadoCivil.solteiro,
    limiteCredito: 50000,
    faturas: [
      Fatura(
          ano: 2005,
          mes: 7,
          valorFatura: 42000,
          valorPago: 1500,
          status: StatusPagamento.atraso1),
      Fatura(
          ano: 2005,
          mes: 8,
          valorFatura: 44500,
          valorPago: 0,
          status: StatusPagamento.atraso2),
      Fatura(
          ano: 2005,
          mes: 9,
          valorFatura: 47800,
          valorPago: 0,
          status: StatusPagamento.atraso3),
    ],
  ),
  Cliente(
    nome: 'Carla Mendes',
    sexo: Sexo.feminino,
    idade: 45,
    escolaridade: Escolaridade.ensinoMedio,
    estadoCivil: EstadoCivil.casado,
    limiteCredito: 120000,
  ),
];

class AppCredito extends StatefulWidget {
  const AppCredito({super.key, required this.repositorio});

  final RepositorioClientes repositorio;

  @override
  State<AppCredito> createState() => _AppCreditoState();
}

class _AppCreditoState extends State<AppCredito> {
  late final ControladorClientes _controlador =
      ControladorClientes(widget.repositorio);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clientes de Crédito',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: TelaListaClientes(controlador: _controlador),
    );
  }
}
