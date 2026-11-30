import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datas.dart';

class Carregado<T> extends StatelessWidget {
  const Carregado({super.key, required this.valor, required this.construir});

  final AsyncValue<T> valor;
  final Widget Function(T dados) construir;

  @override
  Widget build(BuildContext context) => valor.when(
    data: construir,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (erro, _) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Não foi possível carregar os dados.\n$erro'),
      ),
    ),
  );
}

class Vazio extends StatelessWidget {
  const Vazio(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(mensagem, textAlign: TextAlign.center),
    ),
  );
}

class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.data,
    required this.aoMudar,
  });

  final String rotulo;
  final DateTime? data;
  final ValueChanged<DateTime> aoMudar;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey(data),
      initialValue: data,
      validator: (valor) => valor == null ? 'Escolha a data' : null,
      builder: (campo) => InkWell(
        onTap: () async {
          final escolhida = await showDatePicker(
            context: context,
            initialDate: data ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );
          if (escolhida != null) aoMudar(somenteDia(escolhida));
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: rotulo,
            errorText: campo.errorText,
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          child: Text(
            data == null ? 'Toque para escolher' : formatarData(data!),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmarExclusao(BuildContext context, String mensagem) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Excluir?'),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}

void avisarComDesfazer(
  ScaffoldMessengerState mensageiro,
  String mensagem,
  VoidCallback desfazer,
) {
  mensageiro
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensagem),
        persist: false,
        action: SnackBarAction(label: 'Desfazer', onPressed: desfazer),
      ),
    );
}

void abrirTela(BuildContext context, Widget tela) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
}

class Formulario extends StatelessWidget {
  const Formulario({
    super.key,
    required this.titulo,
    required this.chave,
    required this.campos,
    required this.aoSalvar,
    this.antesDeSalvar,
    this.aoExcluir,
  });

  final String titulo;
  final GlobalKey<FormState> chave;
  final List<Widget> campos;
  final Future<void> Function() aoSalvar;
  final Future<bool> Function()? antesDeSalvar;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          if (aoExcluir != null)
            IconButton(
              tooltip: 'Excluir',
              onPressed: aoExcluir,
              icon: const Icon(Icons.delete),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: chave,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                ...campos,
                FilledButton(
                  onPressed: () async {
                    if (!chave.currentState!.validate()) return;
                    final navegador = Navigator.of(context);
                    final confirmar = antesDeSalvar;
                    if (confirmar != null && !await confirmar()) return;
                    await aoSalvar();
                    navegador.pop();
                  },
                  child: const Text('Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
