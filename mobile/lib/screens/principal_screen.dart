import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import 'catalogo_screen.dart';
import 'estante_screen.dart';
import 'inicio_screen.dart';

/// Tela principal depois do login: barra inferior com as abas Início, Explorar e Estante.
///
/// A aba escolhida fica em [_aba] e muda com setState. Cada vez que uma aba é
/// aberta, a tela dela é criada de novo e busca os dados atualizados na API.
/// Explorar e Estante mostram uma seta que volta para a aba anterior; o botão
/// "voltar" do Android faz o mesmo. Detalhe do livro, avaliação e formulários
/// abrem por cima, com Navigator.
class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  static const int _abaInicio = 0;
  static const int _abaExplorar = 1;
  static const int _abaEstante = 2;

  int _aba = _abaInicio;

  /// Aba onde a pessoa estava antes, para onde a seta de voltar leva.
  int _abaAnterior = _abaInicio;

  void _trocarAba(int aba) {
    if (aba == _aba) return;
    setState(() {
      _abaAnterior = _aba;
      _aba = aba;
    });
  }

  /// Volta para a aba anterior; se ela for a mesma, volta para o Início.
  void _voltar() {
    setState(() {
      _aba = _abaAnterior != _aba ? _abaAnterior : _abaInicio;
      _abaAnterior = _abaInicio;
    });
  }

  Widget _telaDaAba() {
    return switch (_aba) {
      _abaExplorar => CatalogoScreen(aoVoltar: _voltar),
      _abaEstante => EstanteScreen(
        aoAbrirExplorar: () => _trocarAba(_abaExplorar),
        aoVoltar: _voltar,
      ),
      _ => InicioScreen(
        aoAbrirExplorar: () => _trocarAba(_abaExplorar),
        aoAbrirEstante: () => _trocarAba(_abaEstante),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // No Início, o "voltar" do Android funciona normalmente; nas outras abas, volta de aba.
    return PopScope(
      canPop: _aba == _abaInicio,
      onPopInvokedWithResult: (saiu, resultado) {
        if (!saiu) _voltar();
      },
      child: Scaffold(
        body: _telaDaAba(),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Cores.borda)),
          ),
          child: NavigationBar(
            selectedIndex: _aba,
            onDestinationSelected: _trocarAba,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Início',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: Icon(Icons.collections_bookmark_outlined),
                selectedIcon: Icon(Icons.collections_bookmark),
                label: 'Estante',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
