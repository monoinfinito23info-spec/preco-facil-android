class ItemLancado {
  final String id;
  final String numeroFactura;
  final String mercadoria;
  final double qtd;
  final double kgs;
  final double unid;
  final double precoCompra;
  final double cambio;
  final double freteAdicional;
  final double dtPct;
  final double margemPct;

  const ItemLancado({
    required this.id,
    required this.numeroFactura,
    required this.mercadoria,
    required this.qtd,
    required this.kgs,
    required this.unid,
    required this.precoCompra,
    this.cambio = 1.0,
    this.freteAdicional = 0.0,
    this.dtPct = 20.0,
    this.margemPct = 25.0,
  });

  double get compraAjustada {
    final c = precoCompra < 0 ? 0.0 : precoCompra;
    final fx = cambio <= 0 ? 1.0 : cambio;
    final fr = freteAdicional < 0 ? 0.0 : freteAdicional;
    return (c * fx) + fr;
  }

  double get encargosDt {
    final dt = dtPct < 0 ? 0.0 : dtPct;
    return compraAjustada * (dt / 100.0);
  }

  double get gerais {
    return compraAjustada + encargosDt;
  }

  double get valorMargem {
    final m = margemPct < 0 ? 0.0 : margemPct;
    return gerais * (m / 100.0);
  }

  double get valorTotal {
    return gerais + valorMargem;
  }

  double get pvg {
    return valorTotal;
  }

  double get pvr {
    if (unid > 0) {
      return pvg / unid;
    }
    if (qtd > 0) {
      return pvg / qtd;
    }
    return pvg;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numeroFactura': numeroFactura,
      'mercadoria': mercadoria,
      'qtd': qtd,
      'kgs': kgs,
      'unid': unid,
      'precoCompra': precoCompra,
      'cambio': cambio,
      'freteAdicional': freteAdicional,
      'dtPct': dtPct,
      'margemPct': margemPct,
    };
  }

  factory ItemLancado.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic v, double fallback) {
      if (v == null) return fallback;
      if (v is num) return v.toDouble();
      final limpo = v.toString().trim().replaceAll(' ', '').replaceAll(',', '.');
      return double.tryParse(limpo) ?? fallback;
    }

    return ItemLancado(
      id: (map['id'] ?? '').toString(),
      numeroFactura: (map['numeroFactura'] ?? '').toString(),
      mercadoria: (map['mercadoria'] ?? '').toString(),
      qtd: parseDouble(map['qtd'], 0.0),
      kgs: parseDouble(map['kgs'], 0.0),
      unid: parseDouble(map['unid'], 1.0),
      precoCompra: parseDouble(map['precoCompra'], 0.0),
      cambio: parseDouble(map['cambio'], 1.0),
      freteAdicional: parseDouble(map['freteAdicional'], 0.0),
      dtPct: parseDouble(map['dtPct'], 20.0),
      margemPct: parseDouble(map['margemPct'], 25.0),
    );
  }
}
