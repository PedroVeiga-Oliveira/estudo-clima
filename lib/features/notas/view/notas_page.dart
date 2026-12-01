import 'package:flutter/material.dart';

import '../model/nota_model.dart';
import '../service/midia_service.dart';
import '../viewmodel/notas_viewmodel.dart';

class NotasPage extends StatefulWidget {
  final String uid;
  final NotasViewModel viewModel;
  final MidiaService midiaService;
  final VoidCallback onLogout;

  const NotasPage({
    super.key,
    required this.uid,
    required this.viewModel,
    required this.midiaService,
    required this.onLogout,
  });

  @override
  State<NotasPage> createState() => _NotasPageState();
}

class _NotasPageState extends State<NotasPage> with WidgetsBindingObserver {
  final _tituloController = TextEditingController();
  bool _fotoSelecionada = false;
  String? _caminhoAnexoSelecionado;
  String? _statusMidia;
  bool _oferecerConfiguracoes = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.viewModel.carregarTudo(widget.uid);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.midiaService.registrarCicloDeVida(state);
    if (state == AppLifecycleState.resumed && _oferecerConfiguracoes) {
      setState(() {
        _statusMidia = widget.midiaService.mensagemAoRetornarDasConfiguracoes();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tituloController.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto() async {
    final res = await widget.midiaService.escolherFotoGaleria();
    setState(() {
      _fotoSelecionada = res.selecionouFoto;
      _caminhoAnexoSelecionado = res.caminhoAnexo;
      _statusMidia = res.mensagem;
      _oferecerConfiguracoes = res.oferecerConfiguracoes;
    });
  }

  Future<void> _abrirConfiguracoes() async {
    await widget.midiaService.abrirConfiguracoesApp();
  }

  Future<void> _salvarNota() async {
    final texto = _tituloController.text.trim();
    if (texto.isEmpty) return;
    await widget.viewModel.adicionarNota(
      uid: widget.uid,
      titulo: texto,
      temAnexoFoto: _fotoSelecionada,
      caminhoAnexoLocal: _caminhoAnexoSelecionado,
    );
    _tituloController.clear();
    setState(() {
      _fotoSelecionada = false;
      _caminhoAnexoSelecionado = null;
      _statusMidia = null;
      _oferecerConfiguracoes = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EstudoClima'),
        actions: [
          IconButton(
            key: const Key('botao_logout'),
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          return Column(
            children: [
              if (vm.origemLabel != null)
                Container(
                  width: double.infinity,
                  color: vm.veioDoCache
                      ? Colors.amber.shade100
                      : Colors.blue.shade50,
                  padding: const EdgeInsets.all(8),
                  child: Text(vm.origemLabel!),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('campo_titulo_nota'),
                      controller: _tituloController,
                      decoration: const InputDecoration(
                        labelText: 'Título da nota de estudo',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          key: const Key('botao_escolher_foto'),
                          onPressed: _escolherFoto,
                          icon: const Icon(Icons.photo),
                          label: Text(
                            _fotoSelecionada ? 'Foto anexada' : 'Escolher foto',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _statusMidia ??
                                'Opcional: você pode salvar sem foto.',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    if (_oferecerConfiguracoes)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: const Key('botao_abrir_configuracoes'),
                          onPressed: _abrirConfiguracoes,
                          child: const Text('Abrir Configurações do app'),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        key: const Key('botao_salvar_nota'),
                        onPressed: _salvarNota,
                        child: const Text('Salvar nota'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _construirCorpoEstado(vm)),
            ],
          );
        },
      ),
    );
  }

  Widget _construirCorpoEstado(NotasViewModel vm) {
    switch (vm.estado) {
      case EstadoTela.loading:
        return const Center(
          key: Key('estado_loading'),
          child: CircularProgressIndicator(),
        );
      case EstadoTela.erro:
        return Center(
          key: Key('estado_erro'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.mensagemErro ?? 'Erro inesperado'),
              const SizedBox(height: 12),
              ElevatedButton(
                key: const Key('botao_retry'),
                onPressed: () => vm.tentarNovamente(widget.uid),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        );
      case EstadoTela.vazio:
        return const Center(
          key: Key('estado_vazio'),
          child: Text('Nenhuma nota cadastrada ainda.'),
        );
      case EstadoTela.sucesso:
        return ListView.builder(
          key: const Key('lista_notas'),
          itemCount: vm.notas.length,
          itemBuilder: (context, index) {
            final NotaEstudo item = vm.notas[index];
            return ListTile(
              title: Text(item.titulo),
              subtitle: Text(
                '${item.resumoClima}\n'
                '${item.temAnexoFoto ? "Com foto (descartada ao excluir)" : "Sem foto"}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => vm.editarTitulo(
                      widget.uid,
                      item.id,
                      '${item.titulo} (editada)',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => vm.excluirNota(widget.uid, item),
                  ),
                ],
              ),
            );
          },
        );
    }
  }
}
