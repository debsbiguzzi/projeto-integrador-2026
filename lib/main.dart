import 'package:flutter/material.dart';

import 'core/tema.dart';
import 'estado/loja.dart';
import 'telas/casca.dart';
import 'telas/login.dart';

void main() => runApp(const GarimpinhosApp());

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
  Widget build(BuildContext context) =>
      LojaScope.of(context).me == null ? const TelaLogin() : const Casca();
}
