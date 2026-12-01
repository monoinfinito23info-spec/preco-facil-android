import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../modelos/folha_precos.dart';
import '../modelos/item_lancado.dart';
import 'motor_precos.dart';

class GeradorPdf {
  static const String tituloFolha = 'FOLHA DE CÁLCULO DE PREÇOS';

  static String _fmt(double v) => v.toStringAsFixed(2);

  static String _fmtPct(double value) {
    final casasDecimais = value == value.roundToDouble() ? 0 : 2;
    return '${value.toStringAsFixed(casasDecimais)}%';
  }

  static double _encargosGerais(ItemLancado item) {
    return item.freteAdicional < 0 ? 0.0 : item.freteAdicional;
  }

  static double _precoCompraBase(ItemLancado item) {
    return item.compraAjustada - _encargosGerais(item);
  }

  static pw.Widget _campoAssinatura(String titulo, String nome) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.SizedBox(height: 40),
          pw.Divider(thickness: 0.6),
          pw.Text(
            titulo,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold),
          ),
          if (nome.trim().isNotEmpty)
            pw.Text(
              nome.trim(),
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 7.5),
            ),
        ],
      ),
    );
  }

  static String montarResumoFormatado(FolhaPrecos folha) {
    final resumo = MotorPrecos.resumirItens(folha.itens);
    final totalEncargosGerais = folha.itens.fold<double>(
      0.0,
      (total, item) => total + _encargosGerais(item),
    );
    final b = StringBuffer();

    b.writeln('REPÚBLICA DE ANGOLA');
    b.writeln('GOVERNO PROVINCIAL DA LUNDA-NORTE');
    b.writeln('GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONÓMICO INTEGRADO');
    b.writeln(tituloFolha);
    b.writeln('EMPRESA: ${folha.empresa.isEmpty ? "-" : folha.empresa}');
    b.writeln('NIF: ${folha.nif.isEmpty ? "-" : folha.nif}');
    if (folha.referencia.trim().isNotEmpty) {
      b.writeln('REF. FOLHA: ${folha.referencia}');
    }
    b.writeln('------------------------------------------------------------');

    b.writeln(
      'NUMERO DE FACTURA | MERCADORIAS | QTD | KGS | UNID | PREÇO DE COMPRA | '
      'D.T (%) | ENCARGOS GERAIS | P.C.A | MARGEM DE LUCROS (%) | P.V.G | P.V.R',
    );
    for (final ItemLancado item in folha.itens) {
      b.writeln(
        '${item.numeroFactura} | ${item.mercadoria} | ${_fmt(item.qtd)} | '
        '${_fmt(item.kgs)} | ${_fmt(item.unid)} | ${_fmt(_precoCompraBase(item))} | '
        '${_fmtPct(item.dtPct)}: ${_fmt(item.encargosDt)} | '
        '${_fmt(_encargosGerais(item))} | ${_fmt(item.gerais)} | '
        '${_fmtPct(item.margemPct)}: ${_fmt(item.valorMargem)} | '
        '${_fmt(item.pvg)} | ${_fmt(item.pvr)}',
      );
    }

    b.writeln('------------------------------------------------------------');
    b.writeln(
      'TOTAIS -> ITENS: ${resumo.quantidadeItens} | '
      'PREÇO DE COMPRA: ${_fmt(resumo.totalCompra - totalEncargosGerais)} | '
      'ENCARGOS GERAIS: ${_fmt(totalEncargosGerais)} | '
      'DT: ${_fmt(resumo.totalDt)} | '
      'P.C.A: ${_fmt(resumo.totalGerais)} | '
      'MARGEM: ${_fmt(resumo.totalMargem)} | '
      'P.V.G: ${_fmt(resumo.totalPvg)}',
    );
    b.writeln('------------------------------------------------------------');
    b.writeln('ELABORADO POR: ${folha.elaboradoPor}');
    b.writeln('CONFERENTE: ${folha.conferente}');
    b.writeln('APROVADO COORDENADOR DA COMISSÃO: ${folha.aprovadoPor}');

    return b.toString();
  }

  static Future<Uint8List> gerarPdfBytes(FolhaPrecos folha) async {
    final doc = pw.Document();
    final ByteData emblemaData = await rootBundle.load('assets/emblema.jpeg');
    final pw.MemoryImage emblemaImg = pw.MemoryImage(emblemaData.buffer.asUint8List());
    final resumo = MotorPrecos.resumirItens(folha.itens);
    final totalEncargosGerais = folha.itens.fold<double>(
      0.0,
      (total, item) => total + _encargosGerais(item),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(18),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(
                  width: 52,
                  child: pw.Image(
                    emblemaImg,
                    width: 38,
                    height: 38,
                    fit: pw.BoxFit.contain,
                  ),
                ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'REPÚBLICA DE ANGOLA',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'GOVERNO PROVINCIAL DA LUNDA-NORTE',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONÓMICO INTEGRADO',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 52),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Center(
              child: pw.Text(
                tituloFolha,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 7),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
                color: PdfColors.grey100,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text(
                          'EMPRESA: ${folha.empresa.isEmpty ? "-" : folha.empresa}',
                          style: const pw.TextStyle(fontSize: 8.5),
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Text(
                          'NIF: ${folha.nif.isEmpty ? "-" : folha.nif}',
                          style: const pw.TextStyle(fontSize: 8.5),
                        ),
                      ),
                    ],
                  ),
                  if (folha.referencia.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'REF. FOLHA: ${folha.referencia}',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Divider(thickness: 0.8),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(thickness: 0.6),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text('Pag. ${context.pageNumber}/${context.pagesCount}', style: const pw.TextStyle(fontSize: 7.5)),
              ],
            ),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(
              color: PdfColors.grey500,
              width: 0.4,
            ),
            headerStyle: const pw.TextStyle(
              fontSize: 5.8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            cellStyle: const pw.TextStyle(fontSize: 6.5),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey800,
            ),
            headerPadding: const pw.EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 2, vertical: 3),
            headerAlignment: pw.Alignment.center,
            cellAlignment: pw.Alignment.center,
            cellAlignments: const {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
            },
            columnWidths: {
              0: const pw.FlexColumnWidth(1.3),
              1: const pw.FlexColumnWidth(2.2),
              2: const pw.FlexColumnWidth(0.55),
              3: const pw.FlexColumnWidth(0.55),
              4: const pw.FlexColumnWidth(0.55),
              5: const pw.FlexColumnWidth(1.2),
              6: const pw.FlexColumnWidth(0.85),
              7: const pw.FlexColumnWidth(1.2),
              8: const pw.FlexColumnWidth(0.8),
              9: const pw.FlexColumnWidth(1.5),
              10: const pw.FlexColumnWidth(0.7),
              11: const pw.FlexColumnWidth(0.7),
            },
            headers: const [
              'NUMERO DE FACTURA',
              'MERCADORIAS',
              'QTD',
              'KGS',
              'UNID',
              'PREÇO DE COMPRA',
              'D.T (%)',
              'ENCARGOS GERAIS',
              'P.C.A',
              'MARGEM DE LUCROS (%)',
              'P.V.G',
              'P.V.R',
            ],
            data: folha.itens
                .map(
                  (item) => <String>[
                    item.numeroFactura,
                    item.mercadoria,
                    _fmt(item.qtd),
                    _fmt(item.kgs),
                    _fmt(item.unid),
                    _fmt(_precoCompraBase(item)),
                    '${_fmtPct(item.dtPct)}\n${_fmt(item.encargosDt)}',
                    _fmt(_encargosGerais(item)),
                    _fmt(item.gerais),
                    '${_fmtPct(item.margemPct)}\n${_fmt(item.valorMargem)}',
                    _fmt(item.pvg),
                    _fmt(item.pvr),
                  ],
                )
                .toList(),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'TOTAIS -> ITENS: ${resumo.quantidadeItens} | '
            'PREÇO DE COMPRA: ${_fmt(resumo.totalCompra - totalEncargosGerais)} | '
            'ENCARGOS GERAIS: ${_fmt(totalEncargosGerais)} | '
            'D.T: ${_fmt(resumo.totalDt)} | P.C.A: ${_fmt(resumo.totalGerais)} | '
            'MARGEM: ${_fmt(resumo.totalMargem)} | P.V.G: ${_fmt(resumo.totalPvg)}',
            style: const pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _campoAssinatura('ELABORADO POR', folha.elaboradoPor),
              pw.SizedBox(width: 16),
              _campoAssinatura('CONFERENTE', folha.conferente),
              pw.SizedBox(width: 16),
              _campoAssinatura(
                'APROVADO COORDENADOR DA COMISSÃO',
                folha.aprovadoPor,
              ),
            ],
          ),
        ],
      ),
    );

    return doc.save();
  }

  static String sugerirNomeArquivo(FolhaPrecos folha) {
    final base = folha.referencia.trim().isEmpty
        ? 'folha_precos_${folha.id}'
        : folha.referencia.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]+'), '_');
    return '$base.pdf';
  }
}
