import 'package:flutter/material.dart';
import '../modelos/empresa_cliente.dart';
import '../modelos/folha_precos.dart';
import '../modelos/item_lancado.dart';
import '../servicos/gerador_pdf.dart';
import '../servicos/motor_precos.dart';
import 'tela_empresa_cliente.dart';

class TelaFolhaPdf extends StatefulWidget {
  final List<ItemLancado> itens;
  final List<EmpresaCliente> catalogoEmpresas;
  final EmpresaCliente? empresaInicial;

  const TelaFolhaPdf({
    super.key,
    required this.itens,
    this.catalogoEmpresas = const [],
    this.empresaInicial,
  });

  @override
  State<TelaFolhaPdf> createState() => _TelaFolhaPdfState();
}

class _TelaFolhaPdfState extends State<TelaFolhaPdf> {
  late final TextEditingController _empresaCtrl;
  late final TextEditingController _nifCtrl;
  late final TextEditingController _referenciaCtrl;
  late final TextEditingController _elaboradoCtrl;
  late final TextEditingController _conferenteCtrl;
  late final TextEditingController _aprovadoCtrl;

  late List<EmpresaCliente> _catalogo;

  @override
  void initState() {
    super.initState();
    _catalogo = List<EmpresaCliente>.from(widget.catalogoEmpresas);
    final agora = DateTime.now();
    final refPadrao = 'FCP-${agora.year}${agora.month.toString().padLeft(2, '0')}${agora.day.toString().padLeft(2, '0')}';

    _empresaCtrl = TextEditingController(text: widget.empresaInicial?.nome ?? '');
    _nifCtrl = TextEditingController(text: widget.empresaInicial?.nif ?? '');
    _referenciaCtrl = TextEditingController(text: refPadrao);
    _elaboradoCtrl = TextEditingController(text: 'Elaboração Técnica');
    _conferenteCtrl = TextEditingController(text: 'Conferência Contabilística');
    _aprovadoCtrl = TextEditingController(text: 'Coordenador da Comissão');
  }

  FolhaPrecos _construirFolha() {
    final resumo = MotorPrecos.resumirItens(widget.itens);
    return FolhaPrecos(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      empresa: _empresaCtrl.text.trim(),
      nif: _nifCtrl.text.trim(),
      referencia: _referenciaCtrl.text.trim(),
      dataCriacao: DateTime.now().toIso8601String(),
      itens: List<ItemLancado>.from(widget.itens),
      totalItens: resumo.quantidadeItens,
      totalCompra: resumo.totalCompra,
      totalDt: resumo.totalDt,
      totalGerais: resumo.totalGerais,
      totalMargem: resumo.totalMargem,
      totalPvg: resumo.totalPvg,
      elaboradoPor: _elaboradoCtrl.text.trim(),
      conferente: _conferenteCtrl.text.trim(),
      aprovadoPor: _aprovadoCtrl.text.trim(),
    );
  }

  Future<void> _selecionarEmpresaCatalogo() async {
    final atual = EmpresaCliente(
      id: 'atual',
      nome: _empresaCtrl.text.trim(),
      nif: _nifCtrl.text.trim(),
    );

    final escolhida = await Navigator.of(context).push<EmpresaCliente>(
      MaterialPageRoute(
        builder: (_) => TelaEmpresaCliente(
          catalogo: _catalogo,
          selecionada: atual,
        ),
      ),
    );

    if (escolhida != null) {
      setState(() {
        final existe = _catalogo.any((e) => e.id == escolhida.id);
        if (!existe) {
          _catalogo.insert(0, escolhida);
        }
        _empresaCtrl.text = escolhida.nome;
        _nifCtrl.text = escolhida.nif;
      });
    }
  }

  void _gerarFolha() {
    if (widget.itens.isEmpty) return;
    final folha = _construirFolha();
    Navigator.of(context).pop(folha);
  }

  @override
  void dispose() {
    _empresaCtrl.dispose();
    _nifCtrl.dispose();
    _referenciaCtrl.dispose();
    _elaboradoCtrl.dispose();
    _conferenteCtrl.dispose();
    _aprovadoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final folhaPreview = _construirFolha();
    final textoFolha = GeradorPdf.montarResumoFormatado(folhaPreview);
    final nomeSugerido = GeradorPdf.sugerirNomeArquivo(folhaPreview);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folha de Cálculo de Preços'),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Identificação & Referência',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: _selecionarEmpresaCatalogo,
                          icon: const Icon(Icons.business),
                          label: const Text('Catálogo / NIF'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _empresaCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Empresa',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nifCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'NIF',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _referenciaCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Ref. Folha',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _elaboradoCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Elaborado por',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _conferenteCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Conferente',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _aprovadoCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Aprovado coordenador da comissão',
                        border: OutlineInputBorder(),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Pré-visualização ($nomeSugerido)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      textoFolha,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: widget.itens.isEmpty ? null : _gerarFolha,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Confirmar e Guardar Folha'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
