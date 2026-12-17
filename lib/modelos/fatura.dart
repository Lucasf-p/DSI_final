import 'enums.dart';

class Fatura {
  const Fatura({
    required this.ano,
    required this.mes,
    required this.valorFatura,
    required this.valorPago,
    required this.status,
  });

  final int ano;
  final int mes;
  final double valorFatura;
  final double valorPago;
  final StatusPagamento status;

  String get id => '$ano-${mes.toString().padLeft(2, '0')}';

  String get competencia => '${mes.toString().padLeft(2, '0')}/$ano';

  double get saldoDevedor => valorFatura - valorPago;

  Fatura copiarCom({
    int? ano,
    int? mes,
    double? valorFatura,
    double? valorPago,
    StatusPagamento? status,
  }) {
    return Fatura(
      ano: ano ?? this.ano,
      mes: mes ?? this.mes,
      valorFatura: valorFatura ?? this.valorFatura,
      valorPago: valorPago ?? this.valorPago,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> paraMapa() {
    return {
      'ano': ano,
      'mes': mes,
      'valorFatura': valorFatura,
      'valorPago': valorPago,
      'status': status.codigo,
    };
  }

  factory Fatura.deMapa(Map<String, dynamic> mapa) {
    return Fatura(
      ano: mapa['ano'] as int,
      mes: mapa['mes'] as int,
      valorFatura: (mapa['valorFatura'] as num).toDouble(),
      valorPago: (mapa['valorPago'] as num).toDouble(),
      status: StatusPagamento.porCodigo(mapa['status'] as int),
    );
  }
}
