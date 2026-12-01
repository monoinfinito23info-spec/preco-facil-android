import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../servicos/servico_licenca.dart';

class TelaLicenca extends StatefulWidget {
  final String installId;
  final VoidCallback onLicencaAtivada;

  const TelaLicenca({
    super.key,
    required this.installId,
    required this.onLicencaAtivada,
  });

  @override
  State<TelaLicenca> createState() => _TelaLicencaState();
}

class _TelaLicencaState extends State<TelaLicenca> {
  final _clienteCtrl = TextEditingController();
  final _nifCtrl = TextEditingController();
  final _chaveCtrl = TextEditingController();
  String? _erro;
  bool _ativando = false;

  @override
  void dispose() {
    _clienteCtrl.dispose();
    _nifCtrl.dispose();
    _chaveCtrl.dispose();
    super.dispose();
  }

  Future<void> _copiarId() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.installId));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID de instalação copiado.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível copiar o ID: $error')),
      );
    }
  }

  Future<void> _validarEAtivar() async {
    setState(() {
      _erro = null;
      _ativando = true;
    });

    try {
      final ok = await ServicoLicenca.ativarLicenca(
        installId: widget.installId,
        chave: _chaveCtrl.text,
        cliente: _clienteCtrl.text,
        nif: _nifCtrl.text,
      );

      if (!mounted) return;
      setState(() => _ativando = false);

      if (ok) {
        widget.onLicencaAtivada();
      } else {
        setState(() {
          _erro = 'Chave inválida para este dispositivo. Solicite a chave à MONO INFINITO.';
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _ativando = false;
        _erro = 'Não foi possível ativar a licença: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6F8),
      appBar: AppBar(
        title: const Text('Licença — PREÇO - FÁCIL'),
        backgroundColor: const Color(0xFFF2F6F8),
        foregroundColor: const Color(0xFF18343A),
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/preco_facil_icone.jpg',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Licença Vinculada ao Dispositivo',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF152238),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Envie o ID abaixo à MONO INFINITO para obter a chave.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF526071),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F4F8),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD9E2EC)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ID-INSTALACAO',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF627D98),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.installId,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                      color: Color(0xFF102A43),
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                onPressed: _copiarId,
                                icon: const Icon(Icons.copy_rounded),
                                tooltip: 'Copiar ID',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _clienteCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Empresa / Cliente (opcional)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nifCtrl,
                          decoration: const InputDecoration(
                            labelText: 'NIF do Cliente (opcional)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _chaveCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Chave de Ativação (ex: MI-XXXX-XXXX-XXXX)',
                            border: const OutlineInputBorder(),
                            errorText: _erro,
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _ativando ? null : _validarEAtivar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF286D73),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _ativando ? 'A validar...' : 'Ativar Aplicação',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Sistema desenvolvido e licenciado por MONO INFINITO LDA\n'
                  'NIF: 5002755890\n'
                  'Email: mono.infinito23info@gmail.com\n'
                  'Tel: 939184491 / 939184496',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF627D98),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
