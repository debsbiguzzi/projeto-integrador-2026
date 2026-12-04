import 'package:material_ui/material_ui.dart';

import '../core/regras.dart';
import '../core/tema.dart';
import 'comuns.dart';

const _secoes = <(String, String)>[
  (
    'Quem somos',
    'A Garimpinhos é um brechó infantil que vende peças em consignação ou recebidas em doação. '
        'Este app é usado pela loja e pelas consignantes para acompanhar as peças.',
  ),
  (
    'Dados que coletamos',
    'Nome, e-mail, telefone e a forma de participação (consignação ou doação). Para cada peça: '
        'descrição, foto, valores e datas. Também registramos as ações feitas no app, como login e '
        'alterações, com data e hora.',
  ),
  (
    'Para que usamos',
    'Para identificar você, mostrar suas peças, calcular e pagar os repasses e entrar em contato '
        'sobre suas peças. Não usamos seus dados para publicidade e não os vendemos.',
  ),
  (
    'Base legal',
    'Execução do contrato de consignação ou doação (LGPD, art. 7º, V) e cumprimento de obrigações '
        'legais (LGPD, art. 7º, II).',
  ),
  (
    'Com quem compartilhamos',
    'Os dados ficam armazenados no Firebase, serviço do Google que atua como operador. '
        'Só a equipe da loja e você têm acesso aos seus dados.',
  ),
  (
    'Por quanto tempo guardamos',
    'Enquanto você for consignante. Depois disso, guardamos apenas o necessário para cumprir '
        'obrigações legais.',
  ),
  (
    'Seus direitos',
    'Você pode pedir acesso, correção ou exclusão dos seus dados e revogar este consentimento '
        'falando com a loja (LGPD, art. 18).',
  ),
  (
    'Segurança',
    'O acesso exige senha e e-mail confirmado. Cada consignante só vê os próprios dados, e as ações '
        'ficam registradas em um histórico que não pode ser alterado.',
  ),
];

Future<void> mostrarPolitica(BuildContext context) => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Paleta.of(ctx).bg,
        title: Text('Política de Privacidade', style: fredoka(ctx, 20)),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text('Versão $kVersaoPolitica', style: pequenoMudo(ctx)),
                for (final (titulo, texto) in _secoes)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(titulo, style: nunito(ctx, peso: FontWeight.w800)),
                      Text(texto, style: nunito(ctx, size: 15)),
                    ],
                  ),
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar'))],
      ),
    );

class CampoAceite extends FormField<bool> {
  CampoAceite({super.key})
      : super(
          initialValue: false,
          validator: (v) => v == true ? null : 'É preciso aceitar a Política de Privacidade.',
          builder: (state) {
            final c = state.context;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Checkbox(value: state.value ?? false, onChanged: state.didChange),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Li e aceito a ', style: nunito(c, size: 14)),
                          LinkTexto('Política de Privacidade', onTap: () => mostrarPolitica(c)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(state.errorText!, style: nunito(c, size: 12, cor: Paleta.of(c).bad)),
                  ),
              ],
            );
          },
        );
}
