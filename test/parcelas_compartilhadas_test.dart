import 'package:avia/core/dinheiro.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/financeiro.dart';
import 'package:avia/dominio/resumo.dart';
import 'package:avia/dominio/resumo_da_tela.dart';
import 'package:avia/servicos/parcelas_compartilhadas.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('salva pessoa com e-mail vinculado', () async {
    final banco = Banco(NativeDatabase.memory());
    final repositorio = Repositorio(banco);

    await repositorio.salvarPessoa(nome: 'Maria', email: 'maria@exemplo.com');

    final pessoas = await banco.select(banco.pessoas).get();
    final maria = pessoas.firstWhere((p) => p.nome == 'Maria');
    expect(maria.email, 'maria@exemplo.com');

    await banco.close();
  });

  test('parcelas compartilhadas entram nos totais e no fluxo de saída', () {
    final hoje = DateTime(2026, 12, 3);
    final compartilhadas = [
      ParcelaCompartilhada(
        id: 'u1_1',
        credorId: 'u1',
        credorNome: 'Gabriel',
        credorEmail: 'gabriel@exemplo.com',
        devedorEmail: 'maria@exemplo.com',
        descricao: 'Mercado',
        parcela: 1,
        totalParcelas: 3,
        mensal: false,
        valor: 15000,
        recebido: 5000,
        vencimento: hoje,
      ),
      ParcelaCompartilhada(
        id: 'u1_2',
        credorId: 'u1',
        credorNome: 'Gabriel',
        credorEmail: 'gabriel@exemplo.com',
        devedorEmail: 'maria@exemplo.com',
        descricao: 'Farmácia',
        parcela: 1,
        totalParcelas: 1,
        mensal: false,
        valor: 8000,
        recebido: 8000,
        vencimento: DateTime(2026, 12, 10),
      ),
    ];

    final resumo = montarResumo(
      boletos: const [],
      cobrancas: const [],
      hoje: hoje,
      mes: DateTime(2026, 12),
      compartilhadas: compartilhadas,
    );
    expect(resumo.totalBoletos, 10000);
    expect(resumo.totalDoMes, 10000);

    final tela = resumoDaTela(
      boletos: const [],
      cobrancas: const [],
      hoje: hoje,
      ocultarValores: false,
      compartilhadas: compartilhadas,
    );
    expect(tela.titulo, '1 hoje · ${formatarCentavos(10000)}');
    expect(tela.detalhe, 'Mês: ${formatarCentavos(10000)}');

    final financas = financasDoMes(
      DadosFinanceiros(
        boletos: const [],
        cobrancas: const [],
        parcelas: const [],
        recebimentos: const [],
        entradas: const [],
        categorias: const [],
        compartilhadas: compartilhadas,
      ),
      DateTime(2026, 12),
    );
    expect(financas.boletosPendentes, 10000);
    expect(financas.boletosPagos, 13000);
    expect(financas.meusBoletos, 23000);
    expect(financas.meusGastos, 23000);
    expect(financas.saldoPrevisto, -23000);
  });
}
