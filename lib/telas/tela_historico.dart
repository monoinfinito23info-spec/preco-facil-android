import 'package:material_ui/material_ui.dart';
import '../modelos/folha_precos.dart';
import '../modelos/item_historico.dart';
import '../modelos/item_lancado.dart';
import '../servicos/motor_precos.dart';

class TelaHistorico extends StatelessWidget {
  final List<FolhaPrecos> folhas;
  final List<ItemHistoricoPreco> itensLegado;

  const TelaHistorico({
    super.key,
    this.folhas = const [],
    this.itensLegado = const [],
  });

  String _fmt(double v) => v.toStringAsFixed(2);

  Future<void> _editarClonagem(BuildContext context, FolhaPrecos folha) async {
    final itens = await Navigator.of(context).push<List<ItemLancado>>(
      MaterialPageRoute(
        builder: (_) => _EditorClonagemFolha(folha: folha),
      ),
    );
    if (itens != null && context.mounted) {
      Navigator.of(context).pop(itens);
    }
  }

  @override
  Widget build(BuildContext context) {
    final temFolhas = folhas.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PREÇO - FÁCIL | Histórico'),
      ),
      body: temFolhas
          ? ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: folhas.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final folha = folhas[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      folha.referencia.isEmpty ? 'Folha sem referência' : folha.referencia,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Empresa: ${folha.empresa.isEmpty ? "-" : folha.empresa} | '
                      'NIF: ${folha.nif.isEmpty ? "-" : folha.nif} | '
                      'Itens: ${folha.totalItens} | PVG: ${_fmt(folha.totalPvg)}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Clonar / editar',
                      onPressed: () => _editarClonagem(context, folha),
                      icon: const Icon(Icons.copy_outlined),
                    ),
                    isThreeLine: true,
                    onTap: () => _editarClonagem(context, folha),
                  ),
                );
              },
            )
          : itensLegado.isEmpty
              ? const Center(
                  child: Text('Nenhuma folha gerada no histórico ainda.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: itensLegado.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = itensLegado[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          item.mercadoria.isEmpty ? 'Mercadoria sem nome' : item.mercadoria,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Qtd: ${item.unidades.toStringAsFixed(0)} | Compra: ${_fmt(item.compra)}',
                        ),
                        trailing: Column(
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
                      ),
                    );
                  },
                ),
    );
  }
}

class _EditorClonagemFolha extends StatefulWidget {
  final FolhaPrecos folha;

  const _EditorClonagemFolha({required this.folha});

  @override
  State<_EditorClonagemFolha> createState() => _EditorClonagemFolhaState();
}

class _EditorClonagemFolhaState extends State<_EditorClonagemFolha> {
  late final List<ItemLancado> _itens;

  @override
  void initState() {
    super.initState();
    _itens = widget.folha.itens
        .map(
          (item) => MotorPrecos.criarItemLancado(
            id: DateTime.now().microsecondsSinceEpoch.toString() + item.id,
            numeroFactura: item.numeroFactura,
            mercadoria: item.mercadoria,
            qtd: item.qtd,
            kgs: item.kgs,
            unid: item.unid,
            precoCompra: item.precoCompra,
            cambio: item.cambio,
            freteAdicional: item.freteAdicional,
            dtPct: item.dtPct,
            margemPct: item.margemPct,
          ),
        )
        .toList();
  }

  String _fmt(double value) => value.toStringAsFixed(2);

  void _atualizarItem(ItemLancado item) {
    setState(() {
      final index = _itens.indexWhere((e) => e.id == item.id);
      if (index >= 0) _itens[index] = item;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resumo = MotorPrecos.resumirItens(_itens);
    return Scaffold(
      appBar: AppBar(title: const Text('PREÇO - FÁCIL | Clonar folha')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Card(
              child: ListTile(
                title: Text(
                  'Totais atualizados — ${resumo.quantidadeItens} produtos',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Compra: ${_fmt(resumo.totalCompra)} | '
                  'Gerais: ${_fmt(resumo.totalGerais)} | '
                  'Margem: ${_fmt(resumo.totalMargem)}\n'
                  'P.V.G: ${_fmt(resumo.totalPvg)}',
                ),
              ),
            ),
          ),
          Expanded(
            child: _itens.isEmpty
                ? const Center(child: Text('Esta folha não tem produtos para clonar.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _itens.length,
                    itemBuilder: (context, index) => _EditorItemClonado(
                      key: ValueKey(_itens[index].id),
                      item: _itens[index],
                      onChanged: _atualizarItem,
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _itens.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(List<ItemLancado>.from(_itens)),
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Usar cópia na planilha de cálculo'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorItemClonado extends StatefulWidget {
  final ItemLancado item;
  final ValueChanged<ItemLancado> onChanged;

  const _EditorItemClonado({
    super.key,
    required this.item,
    required this.onChanged,
  });

  @override
  State<_EditorItemClonado> createState() => _EditorItemClonadoState();
}

class _EditorItemClonadoState extends State<_EditorItemClonado> {
  late final TextEditingController _facturaCtrl;
  late final TextEditingController _mercadoriaCtrl;
  late final TextEditingController _qtdCtrl;
  late final TextEditingController _kgsCtrl;
  late final TextEditingController _unidCtrl;
  late final TextEditingController _compraCtrl;
  late final TextEditingController _cambioCtrl;
  late final TextEditingController _freteCtrl;
  late double _margem;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _facturaCtrl = TextEditingController(text: item.numeroFactura);
    _mercadoriaCtrl = TextEditingController(text: item.mercadoria);
    _qtdCtrl = TextEditingController(text: item.qtd.toString());
    _kgsCtrl = TextEditingController(text: item.kgs.toString());
    _unidCtrl = TextEditingController(text: item.unid.toString());
    _compraCtrl = TextEditingController(text: item.precoCompra.toString());
    _cambioCtrl = TextEditingController(text: item.cambio.toString());
    _freteCtrl = TextEditingController(text: item.freteAdicional.toString());
    _margem = item.margemPct;
  }

  double _valor(TextEditingController controller, double fallback) {
    final texto = controller.text.trim();
    if (texto.isEmpty) return 0;
    final value = double.tryParse(texto.replaceAll(',', '.'));
    return value ?? fallback;
  }

  void _recalcular() {
    final item = widget.item;
    widget.onChanged(
      MotorPrecos.criarItemLancado(
        id: item.id,
        numeroFactura: _facturaCtrl.text,
        mercadoria: _mercadoriaCtrl.text,
        qtd: _valor(_qtdCtrl, item.qtd),
        kgs: _valor(_kgsCtrl, item.kgs),
        unid: _valor(_unidCtrl, item.unid),
        precoCompra: _valor(_compraCtrl, item.precoCompra),
        cambio: _valor(_cambioCtrl, item.cambio),
        freteAdicional: _valor(_freteCtrl, item.freteAdicional),
        dtPct: item.dtPct,
        margemPct: _margem,
      ),
    );
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    bool numerico = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: numerico ? const TextInputType.numberWithOptions(decimal: true) : null,
      onChanged: (_) => _recalcular(),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  @override
  void dispose() {
    _facturaCtrl.dispose();
    _mercadoriaCtrl.dispose();
    _qtdCtrl.dispose();
    _kgsCtrl.dispose();
    _unidCtrl.dispose();
    _compraCtrl.dispose();
    _cambioCtrl.dispose();
    _freteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _campo(label: 'Mercadoria', controller: _mercadoriaCtrl),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _campo(label: 'Factura', controller: _facturaCtrl)),
                const SizedBox(width: 8),
                Expanded(child: _campo(label: 'Compra', controller: _compraCtrl, numerico: true)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _campo(label: 'QTD', controller: _qtdCtrl, numerico: true)),
                const SizedBox(width: 8),
                Expanded(child: _campo(label: 'UNID', controller: _unidCtrl, numerico: true)),
                const SizedBox(width: 8),
                Expanded(child: _campo(label: 'KGS', controller: _kgsCtrl, numerico: true)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _campo(label: 'Câmbio', controller: _cambioCtrl, numerico: true)),
                const SizedBox(width: 8),
                Expanded(child: _campo(label: 'Frete +', controller: _freteCtrl, numerico: true)),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Margem 25%'),
                  selected: _margem == 25,
                  onSelected: (_) {
                    setState(() => _margem = 25);
                    _recalcular();
                  },
                ),
                ChoiceChip(
                  label: const Text('Margem 20%'),
                  selected: _margem == 20,
                  onSelected: (_) {
                    setState(() => _margem = 20);
                    _recalcular();
                  },
                ),
              ],
            ),
            Text(
              'P.V.R: ${_fmt(widget.item.pvr)} | P.V.G: ${_fmt(widget.item.pvg)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(double value) => value.toStringAsFixed(2);
}
