import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Os três estados de toda tela que busca dados: carregando, erro e vazio.

/// Estado "carregando": indicador de progresso com um texto.
class Carregando extends StatelessWidget {
  final String texto;

  const Carregando({super.key, this.texto = 'Carregando...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 16),
          Text(texto, style: const TextStyle(color: Cores.textoSuave)),
        ],
      ),
    );
  }
}

/// Estado "erro": mostra a mensagem e um botão para tentar de novo.
class MensagemDeErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback aoTentarNovamente;

  const MensagemDeErro({
    super.key,
    required this.mensagem,
    required this.aoTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return _EstadoComIcone(
      icone: Icons.cloud_off_outlined,
      corIcone: Cores.erro,
      titulo: 'Algo não saiu como esperado',
      mensagem: mensagem,
      acao: OutlinedButton.icon(
        onPressed: aoTentarNovamente,
        icon: const Icon(Icons.refresh),
        label: const Text('Tentar de novo'),
      ),
    );
  }
}

/// Estado "vazio": não houve erro, mas não há nada para mostrar.
class MensagemVazia extends StatelessWidget {
  final IconData icone;
  final String mensagem;
  final String? rotuloAcao;
  final VoidCallback? aoAgir;

  const MensagemVazia({
    super.key,
    required this.icone,
    required this.mensagem,
    this.rotuloAcao,
    this.aoAgir,
  });

  @override
  Widget build(BuildContext context) {
    return _EstadoComIcone(
      icone: icone,
      corIcone: Cores.marinho,
      mensagem: mensagem,
      acao: rotuloAcao != null && aoAgir != null
          ? FilledButton(onPressed: aoAgir, child: Text(rotuloAcao!))
          : null,
    );
  }
}

class _EstadoComIcone extends StatelessWidget {
  final IconData icone;
  final Color corIcone;
  final String? titulo;
  final String mensagem;
  final Widget? acao;

  const _EstadoComIcone({
    required this.icone,
    required this.corIcone,
    this.titulo,
    required this.mensagem,
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: Cores.campo, shape: BoxShape.circle),
              child: Icon(icone, size: 32, color: corIcone),
            ),
            const SizedBox(height: 20),
            if (titulo != null) ...[
              Text(titulo!, textAlign: TextAlign.center, style: textos.titleLarge),
              const SizedBox(height: 8),
            ],
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: textos.bodyMedium?.copyWith(color: Cores.textoSuave),
            ),
            if (acao != null) ...[const SizedBox(height: 20), acao!],
          ],
        ),
      ),
    );
  }
}
