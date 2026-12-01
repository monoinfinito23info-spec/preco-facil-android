import '../modelos/item_lancado.dart';

class ResultadoCalculoPreco {
  final double compraAjustada;
  final double encargos;
  final double custosGerais;
  final double pca;
  final double valorMargem;
  final double pvg;
  final double pvr;

  const ResultadoCalculoPreco({
    required this.compraAjustada,
    required this.encargos,
    required this.custosGerais,
    required this.pca,
    required this.valorMargem,
    required this.pvg,
    required this.pvr,
  });
}

class ResumoFolhaCalculo {
  final int quantidadeItens;
  final double totalCompra;
  final double totalDt;
  final double totalGerais;
  final double totalMargem;
  final double totalPvg;

  const ResumoFolhaCalculo({
    required this.quantidadeItens,
    required this.totalCompra,
    required this.totalDt,
    required this.totalGerais,
    required this.totalMargem,
    required this.totalPvg,
  });
}

class MotorPrecos {
  static const double encargoFixoPct = 20.0;
  static const double margemPadraoPct = 20.0;

  static ItemLancado criarItemLancado({
    required String id,
    required String numeroFactura,
    required String mercadoria,
    required double qtd,
    required double kgs,
    required double unid,
    required double precoCompra,
    double cambio = 1.0,
    double freteAdicional = 0.0,
    double dtPct = encargoFixoPct,
    double margemPct = margemPadraoPct,
  }) {
    return ItemLancado(
      id: id,
      numeroFactura: numeroFactura.trim(),
      mercadoria: mercadoria.trim(),
      qtd: qtd < 0 ? 0.0 : qtd,
      kgs: kgs < 0 ? 0.0 : kgs,
      unid: unid < 0 ? 0.0 : unid,
      precoCompra: precoCompra < 0 ? 0.0 : precoCompra,
      cambio: cambio <= 0 ? 1.0 : cambio,
      freteAdicional: freteAdicional < 0 ? 0.0 : freteAdicional,
      dtPct: dtPct < 0 ? 0.0 : dtPct,
      margemPct: margemPct < 0 ? 0.0 : margemPct,
    );
  }

  static ResumoFolhaCalculo resumirItens(List<ItemLancado> itens) {
    double compra = 0.0;
    double dt = 0.0;
    double gerais = 0.0;
    double margem = 0.0;
    double pvg = 0.0;

    for (final item in itens) {
      compra += item.compraAjustada;
      dt += item.encargosDt;
      gerais += item.gerais;
      margem += item.valorMargem;
      pvg += item.pvg;
    }

    return ResumoFolhaCalculo(
      quantidadeItens: itens.length,
      totalCompra: compra,
      totalDt: dt,
      totalGerais: gerais,
      totalMargem: margem,
      totalPvg: pvg,
    );
  }

  static ResultadoCalculoPreco calcular({
    required double compra,
    required double unidades,
    required double quantidade,
    double fatorCambio = 1.0,
    double freteAdicional = 0.0,
    double encargoPct = encargoFixoPct,
    double margemPct = margemPadraoPct,
  }) {
    final item = criarItemLancado(
      id: 'calc',
      numeroFactura: '',
      mercadoria: '',
      qtd: quantidade,
      kgs: 0.0,
      unid: unidades,
      precoCompra: compra,
      cambio: fatorCambio,
      freteAdicional: freteAdicional,
      dtPct: encargoPct,
      margemPct: margemPct,
    );

    return ResultadoCalculoPreco(
      compraAjustada: item.compraAjustada,
      encargos: item.encargosDt,
      custosGerais: item.gerais,
      pca: item.gerais,
      valorMargem: item.valorMargem,
      pvg: item.pvg,
      pvr: item.pvr,
    );
  }
}
