import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../services/api_service.dart';
import '../tema.dart';
import '../utils/validadores.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/marca.dart';
import '../widgets/mensagens.dart';
import 'cadastro_screen.dart';
import 'principal_screen.dart';

/// Tela de login: e-mail e senha. Usa `POST /autenticacao/login`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formulario = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _enviando = false;
  bool _senhaVisivel = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ApiService.entrar(_email.text.trim(), _senha.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PrincipalScreen()),
      );
    } catch (erro) {
      if (!mounted) return;
      mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _abrirCadastro() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CadastroScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formulario,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              const Align(alignment: Alignment.centerLeft, child: LogoBookVerse()),
              const SizedBox(height: 40),
              const CabecalhoSecao(
                etiqueta: 'Para quem vive entre páginas',
                titulo: 'Toda leitura merece uma boa conversa.',
                descricao:
                    'Entre para organizar sua estante, avaliar livros e ver o que outros leitores acharam.',
              ),
              const SizedBox(height: 28),
              if (Config.usarDadosSimulados) ...[
                const _AvisoDadosSimulados(),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const Key('campo_email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: Validadores.email,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_senha'),
                controller: _senha,
                obscureText: !_senhaVisivel,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _entrar(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _senhaVisivel ? 'Ocultar senha' : 'Mostrar senha',
                    icon: Icon(_senhaVisivel ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
                  ),
                ),
                validator: Validadores.senhaLogin,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('botao_entrar'),
                onPressed: _enviando ? null : _entrar,
                iconAlignment: IconAlignment.end,
                icon: _enviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.arrow_forward),
                label: const Text('Entrar'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _enviando ? null : _abrirCadastro,
                child: const Text('Criar conta'),
              ),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 20),
              const _Destaque(
                icone: Icons.bookmark_border,
                texto: 'Guarde cada leitura na sua estante',
              ),
              const _Destaque(icone: Icons.star_border, texto: 'Avalie com seu próprio olhar'),
              const _Destaque(
                icone: Icons.chat_bubble_outline,
                texto: 'Descubra o que outros leitores acharam',
              ),
              const SizedBox(height: 8),
              Text(
                'Boas histórias. Novas conexões. Seu lugar é aqui.',
                style: textos.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvisoDadosSimulados extends StatelessWidget {
  const _AvisoDadosSimulados();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE3EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.science_outlined, color: Cores.marinho),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Modo de dados simulados: entre com leitor@bookverse.com e a senha 12345678.',
              style: TextStyle(color: Cores.marinho, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Destaque extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _Destaque({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icone, size: 20, color: Cores.marinho),
          const SizedBox(width: 12),
          Expanded(
            child: Text(texto, style: const TextStyle(color: Cores.texto, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
