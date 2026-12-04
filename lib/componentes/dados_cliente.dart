import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/regras.dart';
import '../modelos/modelos.dart';
import 'comuns.dart';

class CamposDadosCliente extends StatelessWidget {
  const CamposDadosCliente({
    super.key,
    required this.nome,
    required this.tel,
    required this.modo,
    required this.aoMudarModo,
  });

  final TextEditingController nome, tel;
  final Modo modo;
  final ValueChanged<Modo> aoMudarModo;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Campo(
            'Nome completo',
            TextFormField(
              controller: nome,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              inputFormatters: [LengthLimitingTextInputFormatter(100)],
              validator: obrigatorio,
            ),
          ),
          Campo(
            'Telefone (com DDD)',
            TextFormField(
              controller: tel,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              validator: validarTelefone,
              decoration: const InputDecoration(hintText: '(11) 91234-5678'),
            ),
          ),
          Campo(
            'Como você quer participar?',
            DropdownButtonFormField<Modo>(
              initialValue: modo,
              isExpanded: true,
              items: [
                for (final m in Modo.values)
                  DropdownMenuItem(value: m, child: Text(m.label[0].toUpperCase() + m.label.substring(1))),
              ],
              onChanged: (m) {
                if (m != null) aoMudarModo(m);
              },
            ),
          ),
        ],
      );
}
