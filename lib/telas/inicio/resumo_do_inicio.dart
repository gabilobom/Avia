import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/financas.dart';
import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/financeiro.dart';
import '../../dominio/modelos.dart';
import '../../dominio/resumo.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import 'meios_do_inicio.dart';

typedef ResumoDoInicio = ({
  bool vazio,
  Resumo resumo,
  List<BoletoDetalhado> boletos,
  List<CobrancaDetalhada> cobrancas,
  List<ParcelaCompartilhada> compartilhadas,
});

/// Se o recorte do Início me inclui: "Todos" ou "Eu". Entradas, orçamento e o
/// que devo a outras pessoas são só meus e não podem aparecer como se fossem
/// de quem está escolhido.
final inicioMeIncluiProvider = Provider<bool>((ref) {
  final escolhida = ref.watch(pessoaDoInicioProvider);
  final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
  return escolhida == null || pessoas.any((p) => p.id == escolhida && p.ehEu);
});

/// O resumo que o Início mostra, já com o filtro de pessoa e o mês escolhido.
/// Fica num provedor para que as telas de detalhe de cada total vejam
/// exatamente os mesmos itens que formaram o número, e se atualizem junto
/// quando algo é pago ou recebido.
final resumoDoInicioProvider = Provider<AsyncValue<ResumoDoInicio>>((ref) {
  final pessoaFiltro = ref.watch(pessoaDoInicioProvider);
  final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
  final cartoes = ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[];
  final todosBoletos = ref.watch(boletosProvider);
  final todasCobrancas = ref.watch(cobrancasProvider);
  final boletos = todosBoletos.whenData(
    (lista) => boletosDaPessoa(lista, cartoes, pessoas, pessoaFiltro),
  );
  final cobrancas = todasCobrancas.whenData(
    (lista) => cobrancasDaPessoa(lista, pessoaFiltro),
  );
  final entradas = ref.watch(entradasProvider).value ?? const <Entrada>[];
  final compartilhadas = ref.watch(parcelasRecebidasProvider).value ?? const [];
  final meInclui = ref.watch(inicioMeIncluiProvider);
  final hoje = ref.watch(hojeProvider);
  final mes = ref.watch(mesProvider);

  return switch ((boletos, cobrancas)) {
    (AsyncData(value: final b), AsyncData(value: final c)) => AsyncData((
      boletos: b,
      cobrancas: c,
      compartilhadas: meInclui ? compartilhadas : const [],
      // Vazio é o app inteiro sem nada, não o recorte do filtro: quem
      // escolheu uma pessoa sem contas não está começando do zero, e a tela
      // de boas-vindas no lugar da lista seria mentira.
      vazio:
          (todosBoletos.value ?? const []).isEmpty &&
          (todasCobrancas.value ?? const []).isEmpty &&
          compartilhadas.isEmpty &&
          entradas.isEmpty,
      resumo: montarResumo(
        boletos: b,
        cobrancas: c,
        hoje: hoje,
        mes: mes,
        entradas: meInclui ? entradas : const [],
        compartilhadas: meInclui ? compartilhadas : const [],
      ),
    )),
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError<ResumoDoInicio>(error, stackTrace),
    _ => const AsyncLoading<ResumoDoInicio>(),
  };
});

/// As finanças do mês escolhido, ou nulo quando o filtro está em outra
/// pessoa: o app não sabe quanto ela recebe, então não há sobra a mostrar.
final financasDoInicioProvider = Provider<Financas?>((ref) {
  final meInclui = ref.watch(inicioMeIncluiProvider);
  final dados = ref.watch(dadosFinanceirosProvider);
  if (!meInclui || dados == null) return null;
  return financasDoMes(dados, ref.watch(mesProvider));
});
