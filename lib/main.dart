import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'componentes/comuns.dart';
import 'core/tema.dart';
import 'estado/loja.dart';
import 'firebase_options.dart';
import 'modelos/modelos.dart';
import 'telas/cadastro_cliente.dart';
import 'telas/casca.dart';
import 'telas/login.dart';
import 'telas/verificar_email.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GarimpinhosApp());
}

class GarimpinhosApp extends StatefulWidget {
  const GarimpinhosApp({super.key});

  @override
  State<GarimpinhosApp> createState() => _GarimpinhosAppState();
}

class _GarimpinhosAppState extends State<GarimpinhosApp> {
  final loja = Loja();

  @override
  void dispose() {
    loja.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LojaScope(
        loja: loja,
        child: MaterialApp(
          title: 'SmartBrechó Garimpinhos',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: mensageiro,
          theme: tema(Brightness.light),
          darkTheme: tema(Brightness.dark),
          themeMode: ThemeMode.system,
          home: const Raiz(),
        ),
      );
}

class Raiz extends StatelessWidget {
  const Raiz({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    if (loja.me == null) return const TelaLogin();
    if (loja.carregando) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (loja.erro != null) return _Aviso(loja.erro!);
    if (loja.precisaVerificarEmail) return const TelaVerificarEmail();
    if (loja.me!.papel == Papel.cliente && loja.me!.id.isEmpty) {
      return loja.minhaSolicitacao != null ? const TelaCadastroEmAnalise() : const TelaCompletarCadastro();
    }
    return const Casca();
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.msg);
  final String msg;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Paleta.of(context).soft,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, spacing: 16, children: [
              Text(msg, textAlign: TextAlign.center),
              Botao('Sair', sm: true, ghost: true, onPressed: LojaScope.read(context).sair),
            ]),
          ),
        ),
      );
}
