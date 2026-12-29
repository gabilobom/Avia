# Avia! — Arquitetura

> App de boletos e cobranças. "Avia!" é a expressão cearense para "anda logo!".
> Nome exibido: **Avia!** · Pacote Dart: `avia` · `applicationId`: `app.avia.pessoal`

## 1. Objetivo

Aplicativo Android de uso pessoal para:

- guardar boletos, códigos de barras e vencimentos;
- distribuir boletos para a família pelo WhatsApp;
- cobrar por Pix as compras feitas no meu cartão;
- lembrar de cada etapa com notificações no celular;
- controlar o que foi pago, recebido e o que está pendente.

**Fora do escopo:** iPhone, Play Store, servidor próprio, integração com bancos e leitura de mensagens do WhatsApp.

## 2. Decisões

| Tema | Escolha | Motivo |
|---|---|---|
| Plataforma | Flutter (somente Android) | Leve, boa câmera e notificações, permite iOS no futuro |
| Banco | SQLite com `drift` | Funciona sem internet, consultas tipadas e migrações |
| Estado | `flutter_riverpod` | Simples de testar |
| Login | Google, via Firebase Authentication | Identifica a pessoa sem servidor próprio |
| Avisos | Notificações locais | Sem servidor e sem custo |
| Backup | Arquivo `.json` salvo no Google Drive | Sem configuração, legível e validado na restauração |
| Distribuição | APK assinado, instalado direto | Uso pessoal |

## 3. Pacotes

| Função | Pacote |
|---|---|
| Banco | `drift`, `drift_flutter` |
| Estado | `flutter_riverpod` |
| Notificações | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Tarefa em segundo plano | `workmanager` |
| WhatsApp | `url_launcher` |
| Compartilhar arquivos | `share_plus` |
| Câmera | `mobile_scanner` |
| Desenhar código de barras | `barcode_widget` |
| Anexos e restauração | `file_picker`, `image_picker`, `path_provider` |
| Backup | `archive` |
| Bloqueio | `local_auth` |
| Gráficos | `fl_chart` |
| Datas e moeda | `intl` |

Conferir versões e manutenção de cada um no pub.dev antes de adicionar. Cada pacote entra só na fase em que é usado.

## 4. Camadas

```
Telas (widgets)
   ↓
Controladores (Riverpod)
   ↓
Regras de negócio (Dart puro, sem Flutter)
   ↓
Repositórios
   ↓
SQLite · Notificações · WhatsApp · Arquivos
```

As regras (boleto, parcelas, situação, agenda de avisos) ficam em Dart puro para serem testadas sem celular. Telas não acessam o banco diretamente.

```
avia/
├── ARQUITETURA.md
├── lib/
│   ├── main.dart
│   ├── app/              # tema, rotas, inicialização
│   ├── core/             # dinheiro, datas, erros
│   ├── dados/            # banco drift, migrações, repositórios
│   ├── dominio/          # boleto, parcelas, situação, agenda, mensagens
│   ├── servicos/         # notificações, whatsapp, backup
│   └── telas/
│       ├── inicio/
│       ├── boletos/
│       ├── cobrancas/
│       ├── pessoas/
│       ├── financeiro/
│       └── ajustes/
└── test/
```

## 5. Modelo de dados

Convenções: dinheiro em **centavos** (inteiro), vencimento como data sem hora (`AAAA-MM-DD`), mês de referência como `AAAA-MM`.

| Tabela | Campos principais |
|---|---|
| `pessoas` | id, nome, telefone, ativo, eh_eu |
| `chaves_pix` | id, apelido, tipo, chave, padrao |
| `categorias` | id, nome |
| `recorrencias` | id, nome, categoria_id, dia_vencimento, valor_estimado, responsavel_id, quem_arca, ativa |
| `boletos` | id, recorrencia_id, competencia, descricao, categoria_id, valor (opcional), vencimento, codigo_barras, linha_digitavel, responsavel_id, quem_arca, enviado_em, pago_em, repasse_em |
| `compras` | id, descricao, categoria_id, data_compra, valor_total, qtd_parcelas, mensal, ativa |
| `parcelas` | id, compra_id, numero, competencia, valor |
| `cobrancas` | id, parcela_id, pessoa_id, valor, vencimento, enviada_em |
| `recebimentos` | id, cobranca_id, valor, recebido_em |
| `entradas` | id, descricao, valor, data |
| `anexos` | id, boleto_id ou cobranca_id, tipo, nome, dados |
| `configuracoes` | chave, valor |

Regras de integridade:

- `recorrencia_id + competencia` é único, para não gerar o mesmo boleto duas vezes.
- Pessoa com histórico é desativada, não apagada.
- A divisão fica registrada nas cobranças de cada parcela. A parte própria é o valor da parcela menos a soma delas.
- Na divisão em parcelas, os centavos que sobram vão para as primeiras. A soma sempre fecha com o total.
- Recorrência no dia 29, 30 ou 31 usa o último dia em meses mais curtos.

## 6. Situações

A situação é **calculada** a partir dos campos, sem coluna própria.

**Boleto**

| Situação | Condição |
|---|---|
| Paga | `pago_em` preenchido |
| Falta o código | sem código |
| Repassada | com código e `enviado_em` preenchido |
| Pronta | com código, ainda não enviada |

**Cobrança**

| Situação | Condição |
|---|---|
| Recebida | soma dos recebimentos cobre o valor |
| Parcial | há recebimento, mas falta saldo |
| Enviada | `enviada_em` preenchido |
| A cobrar | demais casos |

**Vencida** é um marcador adicional: não quitada e com vencimento anterior a hoje.

**Quem arca** (`familia` ou `eu`): padrão `familia`. Só boletos com `eu` entram nos meus gastos. Se outra pessoa paga com o meu dinheiro, `repasse_em` registra que já transferi.

## 7. Leitura de boletos

Aceitar entrada digitada, colada ou lida pela câmera, ignorando espaços e pontos.

### Boleto bancário

- Linha digitável: 47 dígitos. Código de barras: 44 (ITF).
- Conversão (índices a partir de 0, fim não incluído):
  `barras = L[0:4] + L[32] + L[33:47] + L[4:9] + L[10:20] + L[21:31]`
- No código de barras: fator em `[5:9]`, valor em `[9:19]`.
- Campos 1 a 3 da linha: dígito por módulo 10.
- Dígito geral (posição `[4]`): módulo 11, pesos 2 a 9. Resultado 0, 10 ou 11 vira 1.
- Fator `0000`: sem vencimento. Valor zerado: pedir o valor.

### Fator de vencimento

O fator chegou a 9999 em 21/02/2025 e voltou a 1000 em 22/02/2025. Há duas datas possíveis:

- ciclo antigo: `07/10/1997 + fator dias`
- ciclo novo: `22/02/2025 + (fator − 1000) dias`

Usar a mais próxima de hoje e sempre mostrar para confirmação.

### Arrecadação (começa com 8)

- Linha digitável: 48 dígitos, em 4 blocos de 11 + 1 verificador.
- O terceiro dígito define o cálculo: 6 ou 7 usam módulo 10; 8 ou 9 usam módulo 11.
- Com terceiro dígito 6 ou 8, o valor em reais está em `[4:15]` do código de barras. Com 7 ou 9, pedir o valor.
- Vencimento: sem posição padronizada, informado manualmente.

Validar estas regras contra a documentação da FEBRABAN e com boletos reais antes de fechar a fase. Dados reais de teste não devem ir para o Git.

## 8. WhatsApp

- Texto: `https://wa.me/55<DDD+número>?text=<mensagem codificada>`.
- Arquivo (PDF ou foto): compartilhamento do Android, escolhendo a conversa.
- O código de barras e a chave Pix vão **sozinhos em uma segunda mensagem**, para copiar sem erro.
- O app não sabe se a mensagem foi enviada. Ao voltar, pergunta "Enviou?" antes de gravar `enviado_em`.

**Boleto**

```
Oi, {nome}! Segue boleto para pagamento:
Conta: {descricao}
Valor: {valor}
Vencimento: {data}
```

**Cobrança mensal (uma por pessoa)**

```
Oi, {nome}! Segue o que ficou no meu cartão em {mes}:

• {descricao} ({n}/{total}): {valor}

Total: {soma}
Vencimento: {data}
```

**Pix Copia e Cola (fase 5):** gerar o BR Code estático no próprio app (formato EMV com CRC16), com chave e valor.

## 9. Notificações

No máximo **um aviso por dia**, no horário escolhido (padrão 9h), reunindo as pendências.

| Motivo | Quando |
|---|---|
| Venceu ou atrasou | Todo dia até resolver |
| Vai vencer | 2 dias antes (ajustável: só no dia, 1, 2, 3, 5 ou 7), todo dia até pagar |
| Vence hoje, ou confirmar se a pessoa pagou | No vencimento |
| Falta o código | 7 dias antes, diário até informar |
| Enviar o boleto | 5 dias antes, se há responsável e não foi enviado |
| Cobrar | 5 dias antes, se não foi enviada |

- A regra está em `dominio/avisos.dart` e cobre os próximos 30 dias.
- A agenda é refeita ao abrir ou retomar o app e a cada alteração. **Não há tarefa em segundo plano**: sem abrir o app por 30 dias, os avisos acabam.
- Alarmes exatos quando o usuário libera "Alarmes e lembretes" (botão "Avisar na hora certa" em Ajustes, permissão `SCHEDULE_EXACT_ALARM`); sem ela, alarmes não exatos e o Android pode atrasar vários minutos.
- Ajustes tem "Tirar da economia de bateria" (abre a configuração do sistema) e "Testar em 5s", que agenda um aviso para testar com o app minimizado.
- Canal `vencimentos_v2`, importância máxima (pop-up). Canal Android não muda depois de criado: para mudar a importância, criar outro id.
- Reagendados pelo sistema após reiniciar o celular.
- Tocar no aviso abre o app. Com um único item, há os botões "Marcar como pago"/"Recebido" e "Copiar Pix".
- Sair da conta cancela os avisos.

### Contas mensais

- Boleto com "Repetir todo mês" gera os próximos até o mês seguinte, com o valor como estimativa e sem código.
- Cobrança mensal copia a divisão do último mês gerado.
- Mês já gerado não é recriado se o lançamento for apagado.
- A geração ocorre ao abrir o app, ao mudar o dia e após salvar.
- Editar o boleto mais recente da série atualiza o modelo dos próximos.

## 10. Backup e segurança

- Backup: JSON com todas as tabelas e a versão do banco, salvo pelo compartilhamento do Android.
- Restauração: valida identificação, versão, valores e vínculos; guarda uma cópia dos dados atuais antes; tudo em uma transação.
- Só restaura backup da mesma versão do banco. Antes de mudar o esquema, tratar versões anteriores.
- Lembrete no Painel quando não há backup ou ele tem mais de 7 dias.
- O arquivo não é criptografado: não compartilhar.
- **Chave de assinatura do APK:** guardar uma cópia segura, fora do Git. Sem ela, não dá para atualizar o app sem desinstalar, o que apaga os dados.
- O `applicationId` não deve mudar depois da primeira instalação.

## 11. Telas

| Tela | Conteúdo |
|---|---|
| Painel | A pagar no mês, a receber, em atraso e próximas pendências |
| Contas | Boletos e cobranças juntos, com filtros; envio, pagamento e recebimento |
| Pessoas | Cadastro de quem paga ou deve |
| Pix | Chaves, com cópia rápida |
| Financeiro (fase 5) | Fatura do cartão, gráficos, gastos por categoria, saldo, CSV |
| Ajustes (fases 3 e 6) | Categorias, avisos, backup, bloqueio |

### Identidade visual

- Origem: protótipo no Lovable, adaptado para celular.
- Logo em `assets/logo/` (clara e escura). Ícone: a exclamação com a moeda.
- Fontes: Baloo 2 nos títulos e valores, Nunito no texto (licença OFL).
- Cores em `lib/app/tema.dart`. O tema segue o celular ou a escolha no Painel.

### Login e dados por conta

- O login registra nome e e-mail no Firebase. Boletos e cobranças continuam só no celular.
- A primeira conta que entra fica com o banco `avia`, incluindo o que já existia. Outras contas no mesmo celular usam um banco separado.
- Depois do primeiro acesso, o app abre sem internet.
- `android/app/google-services.json` fica fora do Git.
- Sem Analytics, Firestore ou Storage.

## 12. Fases

| Fase | Situação na 2.0.0 |
|---|---|
| 0. Ambiente, 1. Base | Concluídas |
| 2. Códigos e WhatsApp | Implementada; conferir com boletos reais |
| 3. Rotina | Implementada; conferir avisos e backup no celular |
| 4. Captura | Câmera, código de barras na tela e anexos; conferir no celular |
| 5. Financeiro | Resumo do mês, categorias, entradas, extrato, planilha e Pix Copia e Cola |
| 6. Extras | Bloqueio e backup no Drive; conferir no celular |
| 7. PDF compartilhado | Implementada; conferir com PDFs reais |
| 8. Gmail | Implementada; depende da configuração no Google Cloud |

Daqui em diante, apenas correções.

### Como ficou, em relação ao planejado

- Anexos ficam dentro do banco (até 5 MB cada) e entram no backup.
- PDF é lido no Android com PDFBox, nas 10 primeiras páginas. Boleto em imagem não é lido.
- Gmail: PDFs dos últimos 60 dias, até 20 e-mails, sem busca automática em segundo plano.
- Drive: pasta privada do app (`drive.appdata`); o automático roda ao abrir o app, no máximo uma vez por dia.
- Sem gráficos de biblioteca externa: barras simples.

### Grupos, mês e ano (2.1.0)

- Grupo (viagem): pessoas com cotas, indicando por quantas cada uma paga. Ex.: 8 pessoas, uma paga por 3, outra por 2 e três por 1.
- O gasto é dividido pelas cotas e gera as cobranças. Os centavos que sobram não ficam com "Eu".
- Vale para gastos pagos por mim; não há acerto de gastos pagos por outras pessoas.
- Painel, Contas e Finanças compartilham o mês escolhido. No mês atual, as atrasadas continuam aparecendo.
- Banco na versão 5; backups da versão 4 continuam podendo ser restaurados.

### Dia a dia (2.2.0)

- Entradas com tipo (salário, renda extra, reembolso, rendimento, outro) e repetição mensal; aviso no dia do salário.
- Finanças: pizza por categoria, entradas e saídas em 6 meses, saldo previsto ao longo dos meses (gráficos próprios, sem biblioteca externa).
- Notificação com um único item mostra "Marcar como pago" ou "Recebido". O botão abre o app, marca e oferece desfazer.
- Busca em Contas por nome, pessoa ou valor, em todos os meses. Calendário do mês com os dias de vencimento.
- Reservas: saldo por movimentos (guardar e retirar) e meta opcional. Ficam fora do saldo previsto.
- Orçamento mensal por categoria, com alerta no Painel a partir de 80%.
- Cartão: dia de fechamento e vencimento em Ajustes; os formulários sugerem a data da fatura.
- Painel lista quem está devendo com atraso, com botão para cobrar.
- Grupos: gasto pago por outra pessoa e acerto com o menor número de transferências.
- Widget na tela inicial com o que vence hoje; com o bloqueio ligado, mostra só quantidades. O botão "+ Gasto" abre direto o formulário de compra (`avia://gasto`), depois do desbloqueio. Ajustes > "Widget na tela inicial" pede ao Android para fixá-lo; se a tela inicial não aceitar o pedido, ensina o caminho manual.
- Duplicar boleto (para o mês seguinte) e compra.
- No dia 1, o aviso traz o resumo do mês.
- Banco na versão 6; backups das versões 4 e 5 continuam aceitos.

## 13. Testes

| O que | Como |
|---|---|
| Boleto, fator, parcelas, situação, agenda, mensagens | Testes unitários |
| Repositórios e migrações | Banco em memória |
| Fluxos principais | Testes de widget |
| Notificações, câmera, WhatsApp, backup | Manual no celular |

## 14. Riscos

| Risco | Prevenção |
|---|---|
| Perder dados | Backup já na fase 3 e aviso de backup antigo |
| Aviso não chegar | Permissões, bateria, teste nos ajustes e painel de pendências |
| Código lido errado | Dígitos verificadores e confirmação na tela |
| Data errada pelo fator | Testes nos dois ciclos e confirmação |
| Trocar de celular | Restauração do backup |

## 15. Tom das mensagens

As notificações usam o jeito cearense, sempre deixando claro qual é a conta e a ação.

| Momento | Texto |
|---|---|
| Vence hoje | "Avia! {conta} vence hoje." |
| Falta o código | "Eita, falta o código de barras: {conta}." |
| Atrasada | "Vixe, venceu: {conta}." |
| Tudo pago | "Pai d'égua! Tudo pago este mês." |

As mensagens enviadas pelo WhatsApp à família seguem os modelos da seção 8.

## 16. Boletos vindos do Gmail

- Acesso direto do app à API do Gmail, sem servidor, com escopo somente de leitura (`gmail.readonly`).
- Exige projeto no Google Cloud e cliente OAuth Android. O escopo é restrito: para uso pessoal, sem verificação, há um aviso no login. Em modo "Teste", o acesso expira a cada 7 dias. Conferir as regras vigentes antes de implementar.
- Busca ao abrir o app e em tarefa periódica, filtrando por remetentes cadastrados e anexos PDF.
- Resultados entram numa caixa de revisão. Nada é salvo como boleto ou repassado sem confirmação.
- Mostrar remetente e beneficiário para reduzir o risco de boleto falso.
- Evitar duplicados pelo identificador do e-mail e pelo código de barras.
- Casos que podem exigir preenchimento manual: link no lugar do anexo, PDF com senha e boleto em imagem.


## Pix, comprovantes e grupos encerrados (2.3.0)

- Boleto aceita chave Pix ou Pix copia e cola (`boletos.chave_pix`). Conta só com Pix fica "Pronta"; a chave simples segue para os próximos meses da recorrência, o copia e cola não.
- Aviso de um único boleto Pix traz o botão "Copiar Pix", que abre o app, copia a chave e mostra a conta.
- Anexos são apagados 30 dias depois de o boleto ser pago, de a cobrança ser recebida por inteiro ou de o grupo ser encerrado (`grupos.encerrado_em`). Ligado por padrão em Ajustes; roda ao abrir o app e faz `VACUUM` quando apaga algo.
- A aba inicial passou a se chamar "Resumo".

## Cartões, cores, busca e Gmail pelo corpo (2.4.0)

- Vários cartões (`cartoes_de_credito`: nome, fechamento, vencimento, cor). Cada compra pode apontar para um cartão; o formulário preenche a 1ª parcela com o vencimento da fatura.
- A fatura vira um boleto em Contas (`boletos.cartao_id`, único por cartão e competência), gerada para o mês atual, o próximo e os meses com parcelas. O valor é a soma das parcelas do cartão naquela competência, salvo quando a pessoa digita outro (`valor_digitado`). Faturas ficam fora de "Meus boletos" em Finanças para não somar duas vezes com o total da fatura.
- O cartão único que ficava nas preferências vira cadastro "Cartão" na primeira abertura e leva as compras sem cartão.
- Categorias ganham cor e tela própria de cadastro; a cor aparece numa faixa na lista e no gráfico de pizza. Acesso por Ajustes, Contas e Finanças.
- Abas: Resumo, Contas, Finanças, Pessoas e Grupos. As chaves Pix ficam dentro de Pessoas.
- Busca geral no Resumo: contas, cobranças, entradas, pessoas, grupos, categorias e chaves Pix.
- Gmail lê também o texto do e-mail (texto puro e HTML) e acha linha digitável e Pix copia e cola, além dos PDFs.
- Backup no Drive passou para o escopo `drive.file`: cada envio cria `Avia_controle_financeiro_AAAA-MM-DD_HH-MM-SS.json` na pasta visível "Avia" e mantém os 10 mais recentes. A restauração usa o mais recente.

## Nuvem, fase 1 (Firestore)

- O banco do celular continua sendo o principal. Gatilhos SQL (`nuvem_<tabela>_insert/update/delete`, criados ao abrir o banco) anotam cada alteração em `fila_de_envio`.
- A cada 30 segundos e ao voltar para o app, a fila é enviada em lotes de até 400 para `usuarios/<uid>/<tabela>/<id>`. Só a última versão de cada linha vai; exclusões apagam o documento.
- Anexos não sobem. Ficam no celular e no backup do Drive.
- Limite próprio de 14 mil gravações por dia (70% das 20 mil gratuitas); o resto espera o dia seguinte. Ajustes mostra espaço estimado e gravações do dia.
- "Restaurar da nuvem" só roda em aparelho sem contas lançadas e limpa a fila depois.
- Desligado por padrão. Precisa do banco criado no console (southamerica-east1) e das regras de `firestore.rules`.

## Repetições, cor do tema e Pix das pessoas (2.5.0)

- Repetição com frequência (`Frequencia`: diária, semanal, mensal, anual) em boletos (`recorrencias.frequencia`) e entradas (`entradas.frequencia`). Mensal e anual usam a chave `AAAA-MM`; diária e semanal usam a data `AAAA-MM-DD`. Diária gera até 3 dias à frente, semanal até 14, mensal e anual até o mês seguinte.
- Trocar a frequência apaga as próximas ainda não pagas e recomeça a série a partir da conta editada.
- Exclusão: "Só este", "Este e os próximos" (apaga a partir do vencimento e para a série) ou "Todos da repetição" (apaga a série inteira). Entradas: "Só esta" ou "Todas da repetição".
- Cor do tema (`tema_cor`): a semente gera o esquema de cores claro e escuro; sem escolha, fica o marrom e ouro original. Aparência e Ajustes ficam no menu da conta, presente em todas as abas.
- `pessoas.chave_pix`: aparece no extrato com botão de copiar e como atalho no campo Pix do boleto.
- Campo do código de barras: ao apagar dígitos, não interpreta o código parcial; se valor e vencimento tinham vindo do código, voltam ao que eram antes.
- Finanças: filtro "Ver por quem paga" com contas e cobranças do mês daquela pessoa.

## Fluxo novo (2.6.0)

- Abas: Início, Movimentos, Adicionar (abre o menu, não troca de aba), Finanças e Pessoas (com Pessoas e Grupos em abas internas).
- Adicionar reúne todos os cadastros: conta a pagar, ler código de barras (câmera direto para o formulário), cobrar alguém, entrada, gasto de grupo (escolhe o grupo aberto ou cria um), guardar na reserva, cartão e Gmail. Os botões flutuantes de Início, Movimentos e Finanças saíram.
- Movimentos substitui Contas: filtros Tudo, A pagar, A receber, Entradas, Cartões e Pagas; filtro por pessoa e por categoria; lista e calendário na mesma tela. Em Cartões, cada fatura abre mostrando as compras do mês.
- Deslizar um item para a direita marca como pago ou recebido (ou desfaz); para a esquerda abre o item.
- "Pagar agora" nas contas que são suas: copia o código ou o Pix e pergunta se já pagou.
- Finanças ganha o quadro "Fechamento do mês": pagas, em atraso, a vencer, recebido e falta receber.
- Menu da conta (todas as abas): Aparência, Cartões, Categorias, Minhas chaves Pix, Ajustes e Sair.

## 3.0: Firestore como fonte da verdade e versão web

- Cada registro novo recebe um id sorteado entre 2^44 e 2^53 (`lib/dados/ids.dart`), único entre aparelhos e seguro para o navegador.
- Envio: gatilhos temporários (`CREATE TEMP TRIGGER`, recriados ao abrir o banco) anotam alterações em `fila_de_envio`; o envio grava `usuarios/<uid>/<tabela>/<id>` com `_em` (hora do servidor) e `_aparelho`. Exclusão vira documento com `_apagado: true`.
- Recebimento: enquanto o app está aberto, uma escuta por tabela pede só documentos com `_em` depois do último aplicado (guardado por tabela). As mudanças entram com os gatilhos pausados (`controle_da_nuvem.aplicando`) e chaves estrangeiras desligadas durante a aplicação. Alteração local ainda não enviada vence a remota.
- Conflito de índice único (mesma conta gerada em dois aparelhos): fica o registro de menor id; o outro é apagado e a exclusão é enviada.
- Nuvem ligada por padrão; o primeiro envio manda tudo o que já existe no aparelho.
- Versão web (Flutter web + drift com `sqlite3.wasm` e `drift_worker.js` em `web/`): avisos, widget, bloqueio, leitura de PDF e compartilhamento de outros apps ficam desativados; login por janela do Google (`signInWithPopup`); backup vira download. Publicação pelo GitHub Actions em `.github/workflows/web.yml`, com a configuração web do Firebase nos segredos `FIREBASE_API_KEY`, `FIREBASE_APP_ID` e `FIREBASE_SENDER_ID`.

## 3.1.0: entradas do ano seguinte e campo valor

- Entradas repetidas (salário e outras) são criadas 12 meses à frente (`mesesDeEntradasAFrente`); contas a pagar continuam até o mês seguinte. Ao mudar valor, descrição ou tipo de uma entrada repetida, o app pergunta se vale só para ela ou também para as próximas (`atualizarProximasEntradas`).
- "A receber no mês" do Início soma as entradas do mês com data de hoje em diante, além das cobranças.
- Finanças com outra pessoa escolhida mostra só as contas e cobranças dela; entradas, cartão, reservas e gráficos são do dono do app.
- Campo valor (`lib/telas/comum/campo_de_valor.dart`): vírgula separa os centavos, ponto digitado vira vírgula, ponto de milhar entra sozinho (1.234,56); só dígitos e uma vírgula, no máximo 2 casas.
- Paleta de cores com 20 opções.

## 3.2.0: entrada recebida, aviso de fatura e acesso por convite

- `entradas.recebido_em` (esquema 11): entradas de datas já passadas entram como recebidas na migração. "A receber no mês" do Início soma só as entradas do mês ainda não recebidas. Botão de marcar na lista de entradas e chave "Já recebi" no formulário.
- Aviso "A fatura do cartão fecha em 3 dias" e "fecha hoje" (`_linhaDoCartao` em `avisos.dart`), além do aviso de vencimento que a fatura já tinha como boleto.
- Acesso por convite: a coleção `convidados/{email em minúsculas}` do Firestore guarda quem pode usar o app; o documento do dono tem `dono: true`. As regras (`firestore.rules`) só liberam `usuarios/{uid}/...` para e-mail verificado que tenha convite, e só o dono cria, atualiza ou apaga convites. Nenhum e-mail fica no código. No app, `acessoProvider` consulta o convite depois do login: sem convite aparece `TelaSemConvite`; sem internet usa a última resposta guardada no aparelho. Em Ajustes, o dono tem "Quem pode entrar" para convidar e remover.

## Cartões e contas bancárias por pessoa (esquema 13)

- `cartoes_de_credito.pessoa_id` (nulo = meu) e a tabela `contas_bancarias` (nome, banco, agência, número, cor, `pessoa_id`; nulo = minha). A exclusão da pessoa zera o vínculo no banco, mas `removerPessoa` só desativa quem tem cartão ou conta, para o dono não se perder.
- Catálogo de bancos em `dominio/bancos.dart` (nome, cor e código COMPE), sem API externa. Ligar ao banco de verdade (Open Finance) exigiria um agregador pago e servidor, fora do plano Spark.
- Em Pessoas: cada pessoa tem "Cartões de crédito" e "Contas bancárias" (adicionar e editar), e há "Meus cartões e contas". O formulário de cartão e o de conta têm o campo "De quem é".
- **Tela do cartão** (`telas/ajustes/tela_cartao.dart`): escolhe o mês da fatura e mostra o total, a divisão por pessoa (valor e %) e as compras de cada uma com a parcela (2/5) e o total da compra. "Lançar compra" abre o formulário já com o cartão. A regra está em `dominio/estratificacao.dart`: a parte das outras pessoas vem das cobranças; o que sobra da parcela é meu.
- Sincronização e backup incluem `contas_bancarias`; backups antigos continuam abrindo.

## 3.3.0: início com cartões e contas, ajustes em telas, avisos por dia escolhido (esquema 14)

- **Início**: filtro por pessoa, resumo do mês, depois carrosséis de cartões
  (fatura do mês, vencimento e melhor dia de compra = dia seguinte ao
  fechamento) e de contas bancárias (`meios_do_inicio.dart`). Botão de olho
  esconde os valores (`comum/valores.dart`: `mostrarCentavos` na interface,
  `formatarCentavos` continua nas mensagens e formulários).
- **Ajustes** virou um menu: Avisos, Backup e Drive, Nuvem, Segurança e acesso
  (`acoes_de_ajustes.dart` guarda as ações compartilhadas).
- **Avisos**: `ConfigAvisos.diasEscolhidos` (ex.: 7 e 2 dias antes) substitui a
  contagem diária; no dia e depois de vencer continua todo dia até pagar.
- **Contas bancárias** (esquema 14): `tipo` (corrente, poupança, pagamento),
  `empresa` e `documento` (CNPJ validado em `core/documentos.dart`).
- **Parcelas da cobrança**: o formulário sempre confere as parcelas reais
  (`alterarParcelamento`) em vez de confiar em `qtdParcelas`.

## 3.4.0: sobra do mês, compra no cartão sem cobrança e meio de pagamento (esquemas 15 e 16)

Esta versão arruma os fluxos de dinheiro que não fechavam.

### Sobra do mês, uma só conta

- `Financas.saldoPrevisto` virou **entradas do mês − meus gastos** e é o mesmo
  número no Início ("Sobra do mês") e em Finanças ("Sobra prevista"). Antes o
  Início calculava `a receber − a pagar`, então receber o salário derrubava a
  sobra, pagar uma conta aumentava, e conta da família descontava do meu
  dinheiro. Agora pagar ou receber não muda a sobra: o mês já estava contado.
- `meusGastos` = meus boletos (`quem_arca = eu`, fora as faturas) + minha parte
  do cartão + minha parte dos rateios. Conta da família fica em
  `boletosDaFamilia`, fora da sobra.
- `fatura` passou a somar só os **meus** cartões (`cartoes_de_credito.pessoa_id`
  nulo). Parcela de compra sem cartão (rateio, gasto de grupo, débito) saiu da
  fatura e virou `comprasSemCartao`, com a sua própria linha em Finanças.
- Quando a fatura foi digitada à mão (`valor_digitado`), é esse valor que vale
  em Finanças, como já valia em Movimentos. A fatura aberta mostra a diferença
  entre o que foi digitado e a soma das compras.
- `saldoRealizado`: só o que já entrou e já saiu, no quadro "Já aconteceu".
- O CSV do mês leva também as parcelas e a situação das entradas.

### Compra no cartão

- **Compra toda minha**: o formulário não exige mais escolher quem paga. Sem
  ninguém escolhido, a compra é inteira sua e não gera cobrança. Era o furo que
  deixava a fatura sempre menor que a real.
- A repetição mensal passou a ser da compra, não das cobranças
  (`_gerarCobrancas` usava a última cobrança como modelo e desistia quando não
  havia nenhuma): assinatura só sua também entra todo mês.
- O menu Adicionar tem "Compra no cartão" no lugar de "Cobrar alguém".
- A fatura só é criada nos meses em que há compra no cartão. Cartão parado não
  gera mais fatura vazia, e fatura aberta que ficou sem compra é apagada.
- Cartão de outra pessoa não gera fatura nas minhas contas a pagar nem aviso de
  fechamento. Na tela do cartão dela, o que sobra da parcela é dela, não meu.
- A fatura aberta em Movimentos tem "Lançar compra".

### Meio de pagamento

- `boletos.conta_id`, `entradas.conta_id`, `compras.conta_id` e
  `cartoes_de_credito.conta_id` (conta de débito da fatura, que já nasce na
  fatura do mês). O campo aparece como "Saiu de qual conta", "Cai em qual
  conta" e "A fatura é debitada de", e só lista contas minhas.
- `contas_bancarias.saldo_inicial` (opcional) e `dominio/contas.dart`: o saldo
  da conta é o saldo informado + entradas recebidas nela − contas pagas por ela
  − compras sem cartão que saíram dela. Aparece no carrossel do Início. Conta
  sem saldo informado e sem movimento não mostra valor.
- No formulário da conta a pagar, "É no cartão: lançar como compra" abre a
  compra já preenchida: conta debitada no cartão é compra, para entrar na
  fatura em vez de virar uma segunda conta a pagar.

### Parcelas compartilhadas

- O documento leva a chave Pix padrão do credor (`credorPix`), e quem deve tem
  "Copiar Pix" e "Já paguei" (`avisadoEm`). O credor continua sendo quem dá
  baixa; o aviso aparece na cobrança como "Avisou que pagou"
  (`parcelasAvisadasProvider`).
- `firestore.rules`: o devedor só pode mexer em `avisadoEm`. A republicação do
  credor usa `merge`, para não apagar o aviso.

- Conta a pagar com "Quem vai pagar" em outra pessoa com e-mail também vai para
  `parcelas_compartilhadas`, com `tipo: conta` e id `{uid}_b{boletoId}`
  (`contasParaPublicar`). Fatura fica de fora. Conta já paga não é enviada, mas
  a que já tinha sido continua lá, como paga. `dinheiroDoCredor` aparece para
  quem paga sem entrar nos totais dela. Versões antigas do app apagam esses
  documentos ao publicar, porque só conhecem as cobranças.
- O que recebi aparece no Início e em Movimentos ("Tudo", "A pagar", "Pagas"),
  e não só em "De outras pessoas".

### Outros

- Busca geral acha cartões e contas bancárias.
- Migração 15 apaga as faturas em aberto sem valor e as de cartão de outra
  pessoa, que as versões anteriores criavam a cada abertura.
- Banco na versão 15; backups da versão 4 em diante continuam abrindo.

### O ciclo do dinheiro fechado (esquema 16)

O esquema 15 deu conta de onde o dinheiro sai. O 16 fecha o resto do ciclo:
sem isso o saldo da conta mentia no primeiro reembolso ou resgate.

- `recebimentos.conta_id`: o que as outras pessoas me devolvem volta para a
  conta onde caiu. Antes a compra dividida saía inteira da conta e o reembolso
  não entrava em lugar nenhum, então o saldo só caía. O recebimento rápido
  ("Recebido" na cobrança, botão do aviso) usa `contaProvavel`: a conta do
  gasto, ou a única conta minha; com mais de uma, fica sem conta até alguém
  informar, porque palpite errado é pior que vazio.
- `boletos.valor_pago` (nulo = pagou o valor da conta): multa, juros, desconto
  e pagamento parcial. `valorQueSaiu` em `dominio/contas.dart` é o que o saldo
  da conta e `boletosPagos` usam. Desmarcar o pagamento limpa o campo.
- `transferencias` (nova tabela): dinheiro que anda entre contas minhas. Não é
  gasto nem entrada, só muda de lugar, e sem isso o saldo das duas contas vira
  ficção. Entra no menu Adicionar quando há duas contas minhas e aparece na
  lista de Entradas em Movimentos, com origem e destino.
- `movimentos_de_reserva.conta_id`: guardar tira da conta, retirar devolve.
  `Financas.guardado` é o quanto do mês foi guardado e `sobraLivre` é a sobra
  depois disso — o número que responde "posso gastar?". Retirada de reserva não
  entra como entrada: ela só desfaz o que tinha sido guardado.
- `Financas.faturaPaga`: `saldoRealizado` descontava a minha parte do cartão
  mesmo com a fatura em aberto, então o quadro "Já aconteceu" contava o que não
  aconteceu. Agora desconta a fatura paga, pelo valor pago.
- Gasto de grupo que **outra pessoa** pagou entra nas finanças pela minha parte
  (`DadosFinanceiros.pagamentosDeGrupo` e `eu`). Metade da hospedagem que a Ana
  pagou é gasto meu mesmo que o dinheiro não tenha saído da minha conta; o que
  eu devo a ela continua sendo acertado em Grupos. Gasto que **eu** pago já era
  uma compra com `grupo_id`, e por isso o formulário de gasto do grupo ganhou a
  conta — não há coluna de conta em `pagamentos_de_grupo`, que seria sempre
  nula.
- Banco na versão 16. `transferencias` entrou em `tabelasSincronizadas` e no
  backup; backup de antes da 16 abre sem a tabela (`_ausentePermitida`).
- `valorQueSaiu` é usado em todo lugar que soma boleto pago: Finanças (quadros
  do mês e por pessoa), o item na lista, o calendário e o CSV. O campo "Valor
  pago" só aparece em conta que sai do meu dinheiro, porque na conta da família
  o valor seria ignorado.
- A validação do backup aceita transferência com os dois lados nulos: apagar as
  duas contas deixava o arquivo inteiro ilegível.

### Revisão dos fluxos

- **Compra sem cobrança tem porta de entrada.** A compra na fatura (Movimentos)
  e na tela do cartão abre `abrirAcoesDaCompra`: "Parar de repetir todo mês" e
  "Excluir compra". Antes só se mexia numa compra pela cobrança, então uma
  assinatura toda sua somava na fatura para sempre. Excluir uma compra (por
  aqui ou pela cobrança) roda `gerarRecorrencias` para recalcular a fatura
  aberta na hora.
- **Recorrências levam a conta.** `_gerarBoletos` copia o `conta_id` do mês
  anterior (só quando `quem_arca = eu`) e `_gerarEntradas` copia o da entrada
  modelo. Antes a luz e o salário do mês seguinte nasciam sem conta e não
  mexiam no saldo.
- **Reserva com dinheiro não é excluída.** Os movimentos iriam junto e a conta
  de onde o dinheiro saiu voltaria a subir. `excluirReserva` recusa com saldo
  diferente de zero; a tela pede para retirar primeiro.
- **Fatura aberta sem conta herda a conta de débito do cartão** quando ela é
  configurada depois. Conta escolhida na própria fatura não é trocada.
- A fatura paga com outro valor mostra "paga R$ X" em Movimentos.

### Novidades sem mudar o esquema

- **Ajustar saldo** (ícone no cartão da conta no Início): a pessoa informa o
  saldo do banco e `saldoInicialParaAjuste` recalcula `saldo_inicial` como
  `informado − movimento`. Corrige o ponto de partida sem inventar lançamento.
- **Orçamento**: `orcamentosEstourados` (80% ou mais do limite, estouradas
  primeiro) alimenta `DestaqueDoOrcamento`, logo abaixo da sobra em Finanças.
- **Comprometido no cartão** (`dominio/comprometido.dart`): soma das parcelas
  das faturas depois da atual, em quantos meses e a minha parte, no topo da
  tela do cartão. Compra mensal conta só as parcelas já geradas.
- A tela da reserva mostra a conta de cada movimento, e a busca geral acha
  transferências e reservas.

### Conta principal, limite, estorno e antecipação (esquema 17)

- **Conta principal** (`contas_bancarias.principal`): só uma por vez, marcar
  uma desmarca as outras (`salvarContaBancaria`, em transação). `contaProvavel`
  agora decide assim: a conta do gasto, depois a principal, depois a única
  conta. Com duas contas e nenhuma principal continua sem palpite.
- **Pagar e receber sem conta usam a padrão.** `definirPagamento` e
  `marcarEntradaRecebida` dão ao lançamento a conta padrão (`contaPadrao`, em
  `dominio/contas.dart`: a principal ou a única) quando ele não tem uma. Antes
  o saldo da conta ignorava, sem avisar, tudo que foi lançado sem escolher
  conta. Conta da família não ganha conta, porque o dinheiro não sai de mim, e
  a conta escolhida no lançamento nunca é trocada.
- **Limite do cartão** (`cartoes_de_credito.limite`): `limiteDoCartao` conta
  como usado as parcelas de fatura ainda não paga, inclusive os meses que vêm,
  e a tela do cartão mostra o disponível e a barra de uso. Parcela de mês que
  já passou só pesa se a fatura dela existe e está aberta: as faturas só são
  criadas de agora em diante, então uma compra lançada tarde, de um mês sem
  fatura, encolheria o limite para sempre.
- **Estorno**: é uma compra de valor negativo (`valorTotal` e `parcela.valor`
  menores que zero, nunca zero) na mesma categoria e cartão, em uma parcela
  só. `planejarParcelas` aceita total negativo só nesse caso, a estratificação
  e a categoria abatem, e o backup aceita `!= 0`. Fatura não fica negativa:
  estorno maior que as compras do mês zera a fatura e o resto se perde, em vez
  de virar crédito para a próxima. Compra dividida com outras pessoas não aceita
  estorno solto, porque ele só abateria a minha parte; ajusta-se pela cobrança.
- **Estorno ligado à compra (esquema 18)**: `compras.estornoDeId` guarda de
  qual compra o crédito saiu (inteiro simples, sem chave estrangeira, porque
  backup e sincronização gravam as compras em qualquer ordem). `estornarCompra`
  soma o que já voltou (`valorJaEstornado`) e recusa passar do valor da
  compra; a tela sugere só o que ainda resta. Estorno antigo, de antes do
  esquema 18, não tem vínculo e não entra nessa soma. O saldo da conta também
  aceita sinal de menos (cheque especial), só nos campos de saldo.
- **Antecipar parcelas** (`anteciparParcelas`): as parcelas de competência
  futura vão para a fatura de agora, ou para a primeira aberta quando a de
  agora já foi paga (fatura paga não é recalculada). Cobrança que ainda tem
  saldo passa a vencer hoje; a já recebida mantém a data.
- Estas ações ficam na folha da compra (`abrirAcoesDaCompra`), junto de parar
  de repetir e excluir. A folha rola, para não estourar em tela baixa.

### Lembretes como despertador

- **Tocar de novo no mesmo dia** (`ConfigAvisos.repetirACadaHoras`, 0 a 4): o
  que vence hoje ou já venceu e continua em aberto repete de tantas em tantas
  horas a partir da hora do aviso, até as 21h (`horaLimiteDaRepeticao`). Só
  repete nos três primeiros dias à frente (`diasComRepeticao`), porque cada
  repetição é um alarme agendado e o Android limita quantos o app pode ter; o
  resto dos dias fica com o aviso da hora escolhida e o app renova tudo toda vez
  que é aberto. Conta que ainda não venceu não repete.
- **A hora do aviso já ter passado não derruba o dia**: `planejarAvisos`
  descartava o dia inteiro quando a hora do aviso principal passava, e com isso
  perderia também as repetições da tarde e da noite.
- **Adiar** é um botão no aviso (`Adiar`, ao lado de "Marcar como pago"). Abre
  o app numa folha com 1 hora, 3 horas, hoje às 20h (só se for depois de 3
  horas), amanhã na hora do aviso e "escolher o horário"
  (`opcoesDeAdiamento`). Abre o app de propósito: assim não depende de código
  rodando com ele fechado, que só dá para validar num aparelho.
- O adiamento fica no aparelho, em `SharedPreferences` (`AvisosAdiados`), e entra
  no plano como um aviso a mais (`planejarAvisos(adiados: ...)`). Por isso
  reagendar não o apaga, adiar de novo troca a hora, e conta paga ou cobrança
  recebida some sozinha. O id do aviso adiado (`idDoAdiamento`) é calculado por
  hash próprio e não por `hashCode`, que não é estável entre execuções.
- **Avisar todo dia até pagar com dias escolhidos** (`ConfigAvisos.insistir`,
  desligado por padrão): do primeiro dia escolhido até pagar, em vez de só nos
  dias marcados. No modo "dias antes" isso já era assim, e vencida a conta já
  avisava todo dia.

## Seleção para compartilhar

- O menu Adicionar é uma grade de ícones com nome curto; a explicação aparece ao
  segurar o dedo.
- No Início, em Movimentos e na Busca, segurar o dedo numa conta ou cobrança
  começa a seleção (`AreaDeSelecao`); os toques seguintes marcam outras e a
  barra de baixo manda tudo numa mensagem só no WhatsApp. Se tudo for de uma
  pessoa, abre direto a conversa dela. Depois do "Enviei", ficam marcadas como
  enviadas.

## Forma de pagamento e investimentos

- O formulário de conta tem "Forma de pagamento" no topo: Boleto (padrão, com o
  campo do código), Pix (chave ou copia e cola) ou Outro. O que não pertence à
  forma escolhida não é salvo; conta que já tinha código e Pix mostra os dois.
- Banco na versão 19: `investimentos` e `movimentos_de_investimento` (ambas em
  `tabelasSincronizadas` e no backup). Tipo, indexador e tributação são enums
  em `tabelas.dart`; a taxa guarda centésimos de ponto percentual (110% = 11000).
- Valor aplicado = soma dos movimentos (aporte positivo, resgate negativo). O
  resgate pode passar do aplicado, porque leva o rendimento; "Resgatei tudo"
  zera o valor. Valor atual é o último informado do extrato mais os movimentos
  depois dele; movimento no mesmo dia do valor informado ajusta esse valor.
- `dominio/investimentos.dart`: ganho, rentabilidade, IR regressivo estimado
  (CDB e Tesouro; LCI, LCA e poupança isentos; fundo e ações sem estimativa),
  projeção no vencimento só para prefixado, e situação do resgate (diário,
  carência, liberado, vencido). Depois de um resgate parcial o IR não é
  estimado: parte do ganho já foi tributada.
- Aporte e resgate com conta mexem no saldo dela (`saldoDaConta`), como a
  reserva. Investimento não entra em "A pagar" nem em "Sobra".
- Cofrinho (a caixinha do banco digital) é um tipo de investimento, com o IR
  do CDB e liquidez diária já ligada. As reservas de Finanças, que não rendem,
  aparecem na mesma seção "Investimentos e cofrinhos" do Início e de "Meus
  cartões e contas", mas não entram na soma nem no gráfico.
- Fora do Início de "Eu": investimento de outra pessoa não movimenta saldo.
- Avisos: investimento meu com dinheiro aplicado avisa 7 dias, 1 dia e no dia do vencimento, e no fim da carência (`_linhaDoInvestimento`). Resgatado por inteiro e de outra pessoa não avisam.
- Evolução: banco na versão 20, com `valores_de_investimento` (um ponto por
  investimento por dia, criado toda vez que o valor atual é informado; entra na
  sincronização e no backup). O cálculo e o gráfico estão na seção 3.5.0.
- Índices: `dominio/indices.dart` calcula o rendimento e `servicos/indices.dart`
  busca CDI (12), Selic (11) e IPCA (433) na API pública do Banco Central (SGS).
  `indicesProvider` só consulta a série que algum investimento usa, até ter a taxa do
  último dia útil (nova tentativa a cada hora), e guarda em `SharedPreferences` (fora do backup e da nuvem). Sem internet
  vale o que já foi baixado; sem índice nenhum, nada rende.
- IPCA de mês ainda não publicado conta como zero até sair. O rendimento para no
  vencimento, menos em cofrinho, onde a data é só a meta. É sempre bruto e aparece marcado como estimativa.
- Telas largas (`telas/comum/larguras.dart`): a partir de 700 px de largura e
  480 de altura o menu vai para o lado, e a partir de 1100 px mostra os nomes.
  Finanças usa duas colunas quando cabem 860 px e o Início, 600 px. `abrirTela` abre um
  painel central nessas telas e tela cheia no celular. Celular não muda.
- Filtro de pessoa do Início: entradas, orçamento e o que devo a outras pessoas
  são só meus e só contam em "Todos" e "Eu" (`inicioMeIncluiProvider`).
- Foto ou PDF pode ser anexado já na conta nova; fica na memória e só vai para o
  banco ao salvar. Anexos continuam fora da nuvem.
- Foto do perfil (`app/perfil.dart`): reduzida para até 400 px, guardada em
  `SharedPreferences` por conta e, com a nuvem ligada, em
  `usuarios/{uid}/perfil/foto`. Fica fora da fila de envio e do backup; troca
  ainda não enviada vence a da nuvem.
- Campo de data (`telas/comum/escolher_data.dart`): as barras entram sozinhas
  enquanto se digita no calendário.
- Excluir conta (`app/exclusao.dart`): pede o login de novo e apaga a nuvem, o
  convite, o aparelho e o login, nessa ordem. Tudo que grava na nuvem passa por
  `Envios` (`app/envios.dart`), que para durante a exclusão. Também aparece para
  quem não tem convite.
- `web/privacidade.html` e `web/excluir-conta.html` são publicadas junto com o
  site. Mudou o que o app coleta ou compartilha, a política muda junto.
- Versão da Play Store: compilar com `--dart-define=LOJA=true`, que esconde a
  busca no Gmail.

## 3.5.0: fatura pelo total, repetição com fim, orçamento de outro mês e widget (esquema 21)

- Esquema 21: `investimentos.cor` e `boletos.mes_do_orcamento` ('AAAA-MM'),
  os dois opcionais.
- Fatura do mês (`formulario_fatura.dart`, `lancarFatura`): grava o total com
  `valorDigitado`, que vale no lugar da soma das compras. Apagar o total volta
  para a soma.
- "Quantas vezes" cria todas as contas de uma vez (até 120) e a recorrência já
  nasce encerrada. Vazio continua sem fim, criado pela rotina.
- Conta paga em mês diferente do vencimento pergunta de qual orçamento sai.
  `orcamentoDoBoleto` decide o mês nos totais; o vencimento não muda.
- Evolução: `evolucaoPorPeriodo` separa rendimento de aporte e resgate, por dia,
  mês ou ano. `PainelDeEvolucao` mostra isso em barras e numa lista.
- `TelaInvestimentos` lista todos e grava vários valores numa transação só
  (`informarValores`). Sem cor escolhida, `corDoInvestimento` tira uma do id.
- Início: lista ou calendário (`calendarioNoInicioProvider`) e, em tela larga,
  menu que se esconde (`menuEscondidoProvider`). Valem só para o aparelho.
- Widget: um layout só, e `AviaWidget.kt` esconde partes conforme o tamanho. As
  próximas contas chegam em texto, uma por linha (`resumo_da_tela.dart`), e não
  são enviadas com o bloqueio ligado.

## Cartões com a mesma visão dos investimentos

- `TelaFaturas` lista os cartões com a fatura do mês e lança o total de vários
  numa transação só (`lancarFaturas`). Cartão de outra pessoa aparece, mas não
  tem fatura para lançar.
- `TelaGastosNosCartoes` mostra as faturas por mês ou ano, um cartão por cor, e
  até 3 meses à frente com o que já foi parcelado (`dominio/faturas.dart`).
- O valor de cada mês vem da conta a pagar; sem ela, da soma das parcelas.
- `GraficoDeBarras` é o mesmo dos investimentos. Cartão sem cor escolhida usa
  `corDoCartao`, tirada do id.
- O boleto da fatura é um anexo da conta a pagar dela: entra ao lançar o total,
  na lista de vários ou na tela do cartão. Como todo anexo, fica só no aparelho.
