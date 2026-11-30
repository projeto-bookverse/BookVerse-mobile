import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../utils/datas.dart';
import '../utils/validadores.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/mensagens.dart';
import 'principal_screen.dart';

/// Tela de cadastro. Usa `POST /usuarios` e depois entra automaticamente.
///
/// A conta criada é sempre de leitor: o app não oferece a opção de administrador.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  final _dataTexto = TextEditingController();
  DateTime? _dataNascimento;
  bool _enviando = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    _dataTexto.dispose();
    super.dispose();
  }

  Future<void> _escolherDataNascimento() async {
    final hoje = Datas.hoje();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataNascimento ?? DateTime(hoje.year - 18, hoje.month, hoje.day),
      firstDate: DateTime(1900),
      lastDate: hoje,
      helpText: 'Data de nascimento',
    );
    if (escolhida == null) return;
    setState(() {
      _dataNascimento = escolhida;
      _dataTexto.text = Datas.paraTela(escolhida);
    });
  }

  Future<void> _cadastrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enviando = true);
    final email = _email.text.trim();
    try {
      await ApiService.cadastrar(
        nome: _nome.text.trim(),
        email: email,
        senha: _senha.text,
        dataNascimento: _dataNascimento!,
      );
      await ApiService.entrar(email, _senha.text);
      if (!mounted) return;
      mostrarSucesso(context, 'Conta criada. Boas leituras!');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PrincipalScreen()),
        (rota) => false,
      );
    } catch (erro) {
      if (!mounted) return;
      mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _formulario,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
            children: [
              const CabecalhoSecao(
                etiqueta: 'Crie sua conta',
                titulo: 'Sua estante começa aqui.',
                descricao:
                    'Sua conta será de leitor: você poderá montar sua estante e avaliar livros.',
              ),
              const SizedBox(height: 28),
              TextFormField(
                key: const Key('campo_nome'),
                controller: _nome,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: Validadores.nome,
              ),
              const SizedBox(height: 12),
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
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Senha',
                  helperText: 'Mínimo de ${Validadores.tamanhoMinimoSenha} caracteres',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: Validadores.senhaCadastro,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_confirmacao'),
                controller: _confirmacao,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Confirme a senha',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (valor) => Validadores.confirmacaoSenha(valor, _senha.text),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_data_nascimento'),
                controller: _dataTexto,
                readOnly: true,
                onTap: _escolherDataNascimento,
                decoration: const InputDecoration(
                  labelText: 'Data de nascimento',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                validator: (_) => Validadores.dataNascimento(_dataNascimento),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('botao_cadastrar'),
                onPressed: _enviando ? null : _cadastrar,
                iconAlignment: IconAlignment.end,
                icon: _enviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.arrow_forward),
                label: const Text('Criar conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
