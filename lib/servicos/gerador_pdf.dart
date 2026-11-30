import '../modelos/folha_precos.dart';
import '../modelos/item_lancado.dart';
import 'motor_precos.dart';

class GeradorPdf {
  static const String cabecalhoOficial =
      'REPUBLICA DE ANGOLA | GOVERNO PROVINCIAL DA LUNDA-NORTE | GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONOMICO INTEGRADO';
  static const String tituloFolha = 'FOLHA DE CALCULO DE PRECOS';
  static const String rodapeEntidade =
      'MONO INFINITO - COMERCIO & PRESTACAO DE SERVICOS, (SU), LDA | NIF: 5002755890 | mono.infinito23info@gmail.com';

  static String _fmt(double v) => v.toStringAsFixed(2);

  static String montarResumoFormatado(FolhaPrecos folha) {
    final resumo = MotorPrecos.resumirItens(folha.itens);
    final b = StringBuffer();

    b.writeln(cabecalhoOficial);
    b.writeln(tituloFolha);
    b.writeln('------------------------------------------------------------');
    b.writeln('EMPRESA: ${folha.empresa.isEmpty ? "-" : folha.empresa}');
    b.writeln('NIF: ${folha.nif.isEmpty ? "-" : folha.nif}');
    b.writeln('REF. FOLHA: ${folha.referencia.isEmpty ? "-" : folha.referencia}');
    b.writeln('------------------------------------------------------------');

    for (final ItemLancado item in folha.itens) {
      b.writeln(
        'FACT: ${item.numeroFactura} | MERC: ${item.mercadoria} | '
        'QTD: ${_fmt(item.qtd)} | KGS: ${_fmt(item.kgs)} | UNID: ${_fmt(item.unid)} | '
        'COMPRA: ${_fmt(item.compraAjustada)} | DT: ${_fmt(item.encargosDt)} | '
        'GERAIS/PCA: ${_fmt(item.gerais)} | MARGEM: ${_fmt(item.valorMargem)} | '
        'PVG: ${_fmt(item.pvg)} | PVR: ${_fmt(item.pvr)}',
      );
    }

    b.writeln('------------------------------------------------------------');
    b.writeln(
      'TOTAIS -> ITENS: ${resumo.quantidadeItens} | '
      'COMPRA: ${_fmt(resumo.totalCompra)} | '
      'DT: ${_fmt(resumo.totalDt)} | '
      'GERAIS/PCA: ${_fmt(resumo.totalGerais)} | '
      'MARGEM: ${_fmt(resumo.totalMargem)} | '
      'PVG: ${_fmt(resumo.totalPvg)}',
    );
    b.writeln('------------------------------------------------------------');
    b.writeln('ELABORADO POR: ${folha.elaboradoPor}');
    b.writeln('CONFERENTE: ${folha.conferente}');
    b.writeln('APROVADO COORDENADOR DA COMISSAO: ${folha.aprovadoPor}');
    b.writeln(rodapeEntidade);

    return b.toString();
  }

  static String sugerirNomeArquivo(FolhaPrecos folha) {
    final base = folha.referencia.trim().isEmpty
        ? 'folha_precos_${folha.id}'
        : folha.referencia.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]+'), '_');
    return '$base.pdf';
  }
}
