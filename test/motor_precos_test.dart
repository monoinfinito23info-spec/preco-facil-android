import 'package:flutter_test/flutter_test.dart';
import 'package:preco_facil_android/modelos/item_lancado.dart';
import 'package:preco_facil_android/servicos/motor_precos.dart';

void main() {
  test('usa margem padrão de 20% e mantém a opção de 25%', () {
    final item = MotorPrecos.criarItemLancado(
      id: 'item',
      numeroFactura: '',
      mercadoria: 'Produto',
      qtd: 1,
      kgs: 0,
      unid: 1,
      precoCompra: 100,
    );
    final margemAlternativa = MotorPrecos.criarItemLancado(
      id: 'item-25',
      numeroFactura: '',
      mercadoria: 'Produto',
      qtd: 1,
      kgs: 0,
      unid: 1,
      precoCompra: 100,
      margemPct: 25,
    );
    final registoAntigo = ItemLancado.fromMap({
      'id': 'legado',
      'numeroFactura': '',
      'mercadoria': 'Produto',
      'qtd': 1,
      'kgs': 0,
      'unid': 1,
      'precoCompra': 100,
    });

    expect(item.margemPct, 20);
    expect(margemAlternativa.margemPct, 25);
    expect(registoAntigo.margemPct, 20);
  });
}
