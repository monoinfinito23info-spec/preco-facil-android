import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../modelos/folha_precos.dart';
import '../modelos/item_lancado.dart';
import 'motor_precos.dart';

class GeradorPdf {
  static const String cabecalhoOficial =
      'REPUBLICA DE ANGOLA | GOVERNO PROVINCIAL DA LUNDA-NORTE | GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONOMICO INTEGRADO';
  static const String tituloFolha = 'FOLHA DE CALCULO DE PRECOS';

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

    return b.toString();
  }

  static Future<Uint8List> gerarPdfBytes(FolhaPrecos folha) async {
    final doc = pw.Document();
    final ByteData emblemaData = await rootBundle.load('assets/emblema.jpeg');
    final pw.MemoryImage emblemaImg = pw.MemoryImage(emblemaData.buffer.asUint8List());
    final resumo = MotorPrecos.resumirItens(folha.itens);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(18),
        header: (context) => pw.Column(
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Image(emblemaImg, width: 46, height: 46, fit: pw.BoxFit.contain),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'REPUBLICA DE ANGOLA',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'GOVERNO PROVINCIAL DA LUNDA-NORTE',
                        style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONOMICO INTEGRADO',
                        style: const pw.TextStyle(fontSize: 8.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                tituloFolha,
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('EMPRESA: ${folha.empresa.isEmpty ? "-" : folha.empresa}', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('NIF: ${folha.nif.isEmpty ? "-" : folha.nif}', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('REF. FOLHA: ${folha.referencia.isEmpty ? "-" : folha.referencia}', style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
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
            headerStyle: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 7.5),
            headers: const [
              'FACTURA',
              'MERCADORIAS',
              'QTD',
              'KGS',
              'UNID',
              'COMPRA',
              'D.T',
              'GERAIS',
              'P.C.A',
              'MARGEM',
              'VALOR',
              'P.V.G',
              'P.V.R',
            ],
            data: folha.itens
                .map(
                  (item) => [
                    item.numeroFactura,
                    item.mercadoria,
                    _fmt(item.qtd),
                    _fmt(item.kgs),
                    _fmt(item.unid),
                    _fmt(item.compraAjustada),
                    _fmt(item.encargosDt),
                    _fmt(item.gerais),
                    _fmt(item.pca),
                    _fmt(item.valorMargem),
                    _fmt(item.valorMargem),
                    _fmt(item.pvg),
                    _fmt(item.pvr),
                  ],
                )
                .toList(),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'TOTAIS -> ITENS: ${resumo.quantidadeItens} | COMPRA: ${_fmt(resumo.totalCompra)} | '
            'D.T: ${_fmt(resumo.totalDt)} | GERAIS/PCA: ${_fmt(resumo.totalGerais)} | '
            'MARGEM: ${_fmt(resumo.totalMargem)} | P.V.G: ${_fmt(resumo.totalPvg)}',
            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 22),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('ELABORADO POR: ${folha.elaboradoPor}', style: const pw.TextStyle(fontSize: 8.5)),
              pw.Text('CONFERENTE: ${folha.conferente}', style: const pw.TextStyle(fontSize: 8.5)),
              pw.Text('APROVADO COORDENADOR DA COMISSAO: ${folha.aprovadoPor}', style: const pw.TextStyle(fontSize: 8.5)),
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
