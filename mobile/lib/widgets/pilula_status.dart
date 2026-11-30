import 'package:material_ui/material_ui.dart';

import '../models/item_estante.dart';
import '../tema.dart';

/// Status de leitura numa pílula colorida (cada status com sua cor e seu ícone).
class PilulaStatus extends StatelessWidget {
  final StatusLeitura status;

  const PilulaStatus(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (fundo, texto, icone) = switch (status) {
      StatusLeitura.queroLer => (
        const Color(0xFFF1E7D8),
        const Color(0xFF7A5A2E),
        Icons.bookmark_border,
      ),
      StatusLeitura.lendo => (
        const Color(0xFFDCE3EE),
        Cores.marinho,
        Icons.auto_stories_outlined,
      ),
      StatusLeitura.lido => (
        const Color(0xFFDDE8DF),
        const Color(0xFF2F5E44),
        Icons.check_circle_outline,
      ),
      StatusLeitura.abandonado => (
        Cores.campo,
        Cores.textoSuave,
        Icons.do_not_disturb_on_outlined,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: texto),
          const SizedBox(width: 6),
          Text(
            status.rotulo,
            style: TextStyle(color: texto, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
