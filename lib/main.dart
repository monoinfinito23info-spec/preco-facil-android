import 'dart:io';
import 'package:flutter/material.dart';
import 'modelos/empresa_cliente.dart';
import 'modelos/folha_precos.dart';
import 'modelos/item_lancado.dart';
import 'servicos/armazenamento_local.dart';
import 'servicos/servico_licenca.dart';
import 'telas/tela_licenca.dart';
import 'servicos/motor_precos.dart';
import 'telas/tela_empresa_cliente.dart';
import 'telas/tela_folha_pdf.dart';
import 'telas/tela_historico.dart';

void main() {
  runApp(const PrecoFacilApp());
}

class PrecoFacilApp extends StatelessWidget {
  const PrecoFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Preço Fácil — MONO INFINITO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B4332),
        useMaterial3: true,
      ),
      home: const _PortaoLicenca(),
    );
  }
}

class HomePrecoFacil extends StatefulWidget {
  const HomePrecoFacil({super.key});

  @override
  State<HomePrecoFacil> createState() => _HomePrecoFacilState();
}

class _HomePrecoFacilState extends State<HomePrecoFacil> {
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
  List<FolhaPrecos> _folhas = [];
  List<EmpresaCliente> _catalogoEmpresas = [];
  EmpresaCliente? _empresaSelecionada;

  @override
  void initState() {
    super.initState();
    _carregarDadosLocais();
  }

  Directory _pastaDadosLocal() {
    return Directory('${Directory.current.path}${Platform.pathSeparator}.dados_preco_facil');
  }

  Future<void> _carregarDadosLocais() async {
    try {
      final pasta = _pastaDadosLocal();
      final arqFolhas = File('${pasta.path}${Platform.pathSeparator}${ArmazenamentoLocal.nomeArquivoHistorico}');
      final arqEmpresas = File('${pasta.path}${Platform.pathSeparator}${ArmazenamentoLocal.nomeArquivoEmpresas}');

      final jsonFolhas = await ArmazenamentoLocal.lerTextoSeguro(arqFolhas);
      final jsonEmpresas = await ArmazenamentoLocal.lerTextoSeguro(arqEmpresas);

      final folhasCarregadas = ArmazenamentoLocal.deserializarFolhas(jsonFolhas);
      final empresasCarregadas = ArmazenamentoLocal.deserializarEmpresas(jsonEmpresas);

      if (!mounted) return;
      setState(() {
        _folhas = folhasCarregadas;
        _catalogoEmpresas = empresasCarregadas;
        if (_empresaSelecionada == null && _catalogoEmpresas.isNotEmpty) {
          _empresaSelecionada = _catalogoEmpresas.first;
        }
      });
    } catch (_) {
      // Mantém estado vazio seguro caso o diretório ainda não exista
    }
  }

  Future<void> _persistirDadosLocais() async {
    try {
      final pasta = _pastaDadosLocal();
      final arqFolhas = File('${pasta.path}${Platform.pathSeparator}${ArmazenamentoLocal.nomeArquivoHistorico}');
      final arqEmpresas = File('${pasta.path}${Platform.pathSeparator}${ArmazenamentoLocal.nomeArquivoEmpresas}');

      await ArmazenamentoLocal.gravarTextoSeguro(
        arqFolhas,
        ArmazenamentoLocal.serializarFolhas(_folhas),
      );
      await ArmazenamentoLocal.gravarTextoSeguro(
        arqEmpresas,
        ArmazenamentoLocal.serializarEmpresas(_catalogoEmpresas),
      );
    } catch (_) {
      // Ignora erro de gravação em ambiente sem permissão de escrita
    }
  }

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

  void _limparPlanilha() {
    setState(() {
      _itens.clear();
    });
  }

  Future<void> _abrirEmpresaCatalogo() async {
    final escolhida = await Navigator.of(context).push<EmpresaCliente>(
      MaterialPageRoute(
        builder: (_) => TelaEmpresaCliente(
          catalogo: _catalogoEmpresas,
          selecionada: _empresaSelecionada,
        ),
      ),
    );

    if (escolhida != null) {
      setState(() {
        final idx = _catalogoEmpresas.indexWhere((e) => e.id == escolhida.id);
        if (idx >= 0) {
          _catalogoEmpresas[idx] = escolhida;
        } else {
          _catalogoEmpresas.insert(0, escolhida);
        }
        _empresaSelecionada = escolhida;
      });
      await _persistirDadosLocais();
    }
  }

  Future<void> _abrirFolhaPdf() async {
    if (_itens.isEmpty) return;

    final folhaGerada = await Navigator.of(context).push<FolhaPrecos>(
      MaterialPageRoute(
        builder: (_) => TelaFolhaPdf(
          itens: _itens,
          catalogoEmpresas: _catalogoEmpresas,
          empresaInicial: _empresaSelecionada,
        ),
      ),
    );

    if (folhaGerada != null) {
      setState(() {
        _folhas.insert(0, folhaGerada);
        if (folhaGerada.empresa.isNotEmpty || folhaGerada.nif.isNotEmpty) {
          final emp = EmpresaCliente(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            nome: folhaGerada.empresa,
            nif: folhaGerada.nif,
          );
          final existe = _catalogoEmpresas.any(
            (e) => e.nome.toLowerCase() == emp.nome.toLowerCase() && e.nif == emp.nif,
          );
          if (!existe) {
            _catalogoEmpresas.insert(0, emp);
          }
          _empresaSelecionada = emp;
        }
      });
      await _persistirDadosLocais();
    }
  }

  void _abrirHistorico() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaHistorico(folhas: _folhas),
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
        title: const Text('Preço Fácil — MONO INFINITO'),
        actions: [
          IconButton(
            tooltip: 'Empresa / NIF',
            onPressed: _abrirEmpresaCatalogo,
            icon: const Icon(Icons.business),
          ),
          IconButton(
            tooltip: 'Histórico (${_folhas.length})',
            onPressed: _abrirHistorico,
            icon: const Icon(Icons.history),
          ),
          if (_itens.isNotEmpty)
            IconButton(
              tooltip: 'Limpar planilha',
              onPressed: _limparPlanilha,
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
              child: ListTile(
                leading: const Icon(Icons.verified_user_outlined),
                title: Text(
                  _empresaSelecionada == null || _empresaSelecionada!.nome.isEmpty
                      ? 'Empresa não selecionada'
                      : _empresaSelecionada!.nome,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'NIF: ${_empresaSelecionada == null || _empresaSelecionada!.nif.isEmpty ? "-" : _empresaSelecionada!.nif} '
                  '| Folhas guardadas: ${_folhas.length}',
                ),
                trailing: TextButton(
                  onPressed: _abrirEmpresaCatalogo,
                  child: const Text('Alterar'),
                ),
              ),
            ),
            const SizedBox(height: 10),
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
                      label: Text(
                        _mostrarAjustes
                            ? 'Ocultar KGS / Câmbio / Frete / Margem'
                            : 'Ajustes (KGS, Câmbio, Frete, Margem)',
                      ),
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
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: _itens.isEmpty ? null : _abrirFolhaPdf,
                        icon: const Icon(Icons.description_outlined),
                        label: const Text('Montar Folha de Cálculo de Preços'),
                      ),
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


class _PortaoLicenca extends StatefulWidget {
  const _PortaoLicenca();

  @override
  State<_PortaoLicenca> createState() => _PortaoLicencaState();
}

class _PortaoLicencaState extends State<_PortaoLicenca> {
  bool? _licenciado;
  String _installId = '';

  @override
  void initState() {
    super.initState();
    _verificarLicenca();
  }

  Future<void> _verificarLicenca() async {
    final id = await ServicoLicenca.obterOuCriarIdInstalacao();
    final ok = await ServicoLicenca.estaLicenciado();
    if (!mounted) return;
    setState(() {
      _installId = id;
      _licenciado = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_licenciado == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_licenciado == false) {
      return TelaLicenca(
        installId: _installId,
        onLicencaAtivada: () {
          setState(() => _licenciado = true);
        },
      );
    }
    return const HomePrecoFacil();
  }
}
