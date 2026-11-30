import 'package:flutter/material.dart';
import '../modelos/item_lancado.dart';
import '../servicos/motor_precos.dart';
import 'tela_historico.dart';

class TelaCalcular extends StatefulWidget {
  const TelaCalcular({super.key});

  @override
  State<TelaCalcular> createState() => _TelaCalcularState();
}

class _TelaCalcularState extends State<TelaCalcular> {
  final _facturaCtrl = TextEditingController();
  final _mercadoriaCtrl = TextEditingController();
  final _qtdCtrl = TextEditingController(text: '1');
  final _unidCtrl = TextEditingController(text: '1');
  final _compraCtrl = TextEditingController();
  final _kgsCtrl = TextEditingController(text: '0');
  final _cambioCtrl = TextEditingController(text: '1.0');
  final _freteCtrl = TextEditingController(text: '0');
  final _margemCtrl = TextEditingController(text: '25');

  bool _mostrarAjustes = false;
  final List<ItemLancado> _itens = [];

  double _num(String txt, {double padrao = 0.0}) {
    final limpo = txt.trim().replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(limpo) ?? padrao;
  }

  String _fmt(double v) => v.toStringAsFixed(2);

  void _adicionarProduto() {
    final mercadoria = _mercadoriaCtrl.text.trim();
    final compra = _num(_compraCtrl.text, padrao: 0.0);
    if (mercadoria.isEmpty && compra <= 0) return;

    final item = MotorPrecos.criarItemLancado(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      numeroFactura: _facturaCtrl.text,
      mercadoria: mercadoria.isEmpty ? 'Mercadoria sem nome' : mercadoria,
      qtd: _num(_qtdCtrl.text, padrao: 1.0),
      kgs: _num(_kgsCtrl.text, padrao: 0.0),
      unid: _num(_unidCtrl.text, padrao: 1.0),
      precoCompra: compra,
      cambio: _num(_cambioCtrl.text, padrao: 1.0),
      freteAdicional: _num(_freteCtrl.text, padrao: 0.0),
      dtPct: MotorPrecos.encargoFixoPct,
      margemPct: _num(_margemCtrl.text, padrao: MotorPrecos.margemPadraoPct),
    );

    setState(() {
      _itens.insert(0, item);
      _mercadoriaCtrl.clear();
      _compraCtrl.clear();
    });
  }

  void _removerItem(String id) {
    setState(() {
      _itens.removeWhere((e) => e.id == id);
    });
  }

  void _limparTudo() {
    setState(() {
      _itens.clear();
    });
  }

  void _abrirHistorico() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const TelaHistorico(),
      ),
    );
  }

  @override
  void dispose() {
    _facturaCtrl.dispose();
    _mercadoriaCtrl.dispose();
    _qtdCtrl.dispose();
    _unidCtrl.dispose();
    _compraCtrl.dispose();
    _kgsCtrl.dispose();
    _cambioCtrl.dispose();
    _freteCtrl.dispose();
    _margemCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resumo = MotorPrecos.resumirItens(_itens);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preço Fácil — Planilha'),
        actions: [
          IconButton(
            tooltip: 'Histórico',
            onPressed: _abrirHistorico,
            icon: const Icon(Icons.history),
          ),
          if (_itens.isNotEmpty)
            IconButton(
              tooltip: 'Limpar tudo',
              onPressed: _limparTudo,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _facturaCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nº Factura',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _mercadoriaCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Mercadoria',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _qtdCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'QTD',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _unidCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'UNID',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _compraCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Preço Compra',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _mostrarAjustes = !_mostrarAjustes;
                        });
                      },
                      icon: Icon(_mostrarAjustes ? Icons.expand_less : Icons.expand_more),
                      label: Text(_mostrarAjustes ? 'Ocultar KGS / Câmbio / Frete / Margem' : 'Ajustes (KGS, Câmbio, Frete, Margem)'),
                    ),
                    if (_mostrarAjustes) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _kgsCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'KGS',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _cambioCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Câmbio',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _freteCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Frete +',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _margemCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Margem %',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: _adicionarProduto,
                        icon: const Icon(Icons.add),
                        label: const Text('+ Adicionar Produto'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumo da Folha (Itens: ${resumo.quantidadeItens})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text('Compra: ${_fmt(resumo.totalCompra)} | D.T 20%: ${_fmt(resumo.totalDt)}'),
                    Text('Gerais/PCA: ${_fmt(resumo.totalGerais)} | Margem: ${_fmt(resumo.totalMargem)}'),
                    const SizedBox(height: 6),
                    Text(
                      'P.V.G Total: ${_fmt(resumo.totalPvg)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Nenhum produto lançado na planilha ainda.'),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _itens.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = _itens[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        item.mercadoria,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Fact: ${item.numeroFactura.isEmpty ? "-" : item.numeroFactura} | '
                        'QTD: ${_fmt(item.qtd)} | UNID: ${_fmt(item.unid)} | '
                        'Compra: ${_fmt(item.compraAjustada)} | Gerais: ${_fmt(item.gerais)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'PVR: ${_fmt(item.pvr)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text('PVG: ${_fmt(item.pvg)}'),
                            ],
                          ),
                          IconButton(
                            tooltip: 'Remover',
                            onPressed: () => _removerItem(item.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
