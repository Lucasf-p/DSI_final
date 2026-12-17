import 'package:flutter/material.dart';

import 'controladores/controlador_clientes.dart';
import 'modelos/cliente.dart';
import 'modelos/enums.dart';
import 'repositorios/repositorio_clientes.dart';
import 'repositorios/repositorio_clientes_memoria.dart';
import 'telas/tela_lista_clientes.dart';

void main() {
  final repositorio = RepositorioClientesMemoria(iniciais: clientesExemplo);
  runApp(AppCredito(repositorio: repositorio));
}

const clientesExemplo = [
  Cliente(
    nome: 'Ana Souza',
    sexo: Sexo.feminino,
    idade: 34,
    escolaridade: Escolaridade.posGraduacao,
    estadoCivil: EstadoCivil.casado,
    limiteCredito: 200000,
  ),
  Cliente(
    nome: 'Bruno Lima',
    sexo: Sexo.masculino,
    idade: 27,
    escolaridade: Escolaridade.universidade,
    estadoCivil: EstadoCivil.solteiro,
    limiteCredito: 50000,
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
  late final ControladorClientes _controlador = ControladorClientes(widget.repositorio);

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
