import 'package:flutter/material.dart';
import '../modelos/folha_precos.dart';
import '../modelos/item_historico.dart';

class TelaHistorico extends StatelessWidget {
  final List<FolhaPrecos> folhas;
  final List<ItemHistoricoPreco> itensLegado;

  const TelaHistorico({
    super.key,
    this.folhas = const [],
    this.itensLegado = const [],
  });

  String _fmt(double v) => v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final temFolhas = folhas.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Folhas Geradas'),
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
                      'Itens: ${folha.totalItens}',
                    ),
                    trailing: Text(
                      'PVG: ${_fmt(folha.totalPvg)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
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
