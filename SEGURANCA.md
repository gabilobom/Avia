# Avia! — Mapeamento de segurança

Data: 30/11/2026 · Versão analisada: 1.2.0 (APK arm64)

## Atualização na 1.4.0

| # | Situação |
|---|---|
| 1 | Backup e restauração manuais implementados e testados no computador. Falta testar no aparelho e fazer o primeiro backup |
| 4 | Corrigido: não troca a pessoa nem reduz abaixo do recebido |
| 5 | Corrigido: aparece "Código não conferido" e há aviso no envio |
| 11 | Parcial: a restauração valida valores e vínculos; o banco segue sem restrições `CHECK` |

Novos pontos: o arquivo de backup não é criptografado; uma cópia dele fica no armazenamento privado do app antes de cada restauração e no cache após o compartilhamento. As notificações mostram nomes e contas, marcadas como privadas na tela de bloqueio conforme a configuração do Android. Desde a 1.3.0 o app tem login e pede internet, portanto o resumo abaixo sobre a 1.2.0 não vale mais nesse ponto.

## Atualização na 2.0.0

| Item | Situação |
|---|---|
| 7 | Bloqueio por digital ou senha, opcional e desligado por padrão. Quando ligado, oculta o app nos recentes e impede capturas de tela |
| 3 | Continua em aberto: o backup automático do Android não foi alterado |
| 12 | Falhas de carregamento não mostram mais texto técnico |

Novas superfícies, ainda não auditadas no aparelho:

- Permissões de câmera e notificações.
- O app aceita PDF e texto compartilhados por outros apps; o conteúdo é limitado a 5 MB e nada é salvo sem confirmação.
- Leitura do Gmail (`gmail.readonly`) e gravação em área privada do Drive, só após autorização.
- Anexos e comprovantes ficam no banco sem criptografia e vão para o backup.
- E-mails podem trazer boletos falsos: a tela mostra o remetente, mas não valida o beneficiário.

## Índices do Banco Central

O app consulta `api.bcb.gov.br` por HTTPS, sem login, quando há investimento em CDI, Selic ou IPCA. Vão só o código da série e o período, que começa sempre em 1º de janeiro para não revelar a data da aplicação. Nenhum valor ou dado pessoal é enviado.

## Resumo

O app **não tem endpoints próprios**: não há servidor, API nem chamadas de rede no código, e o APK **não pede permissão de internet**. A única saída é abrir um link `wa.me` no WhatsApp ou no navegador. Os riscos atuais estão no armazenamento, na integridade dos dados e na chave de assinatura.

## Achados

| # | Gravidade | Problema | Como foi verificado | Correção sugerida | Quando |
|---|---|---|---|---|---|
| 1 | Alta | Sem backup próprio: desinstalar ou perder o celular pode apagar tudo | Código | Backup e restauração testados | Fase 3 |
| 2 | Alta | Chave de assinatura e senha em texto, juntas, no computador. Cópia externa não confirmada | Arquivos | Cópia privada em outro local; idealmente guardar a senha separada em um gerenciador | Agora |
| 3 | Média | Backup automático do Android não foi desativado nem configurado (padrão ligado): o banco pode ir para a conta Google do celular | Manifesto do APK | Decidir: manter com regras explícitas e testar a restauração, ou desativar | Fase 3 |
| 4 | Média | Cobrança com recebimento pode mudar de pessoa ou ter o valor reduzido abaixo do recebido. O recebimento passa para a nova pessoa | Teste: R$ 50 recebidos, cobrança virou R$ 10 de outra pessoa, como "Recebida" | Bloquear a troca de pessoa e valor menor que o recebido | Próxima correção |
| 5 | Média | Código salvo com "Salvar mesmo assim" aparece como "Pronta" e é enviado sem novo aviso | Teste da regra e código | Marcar como "Código não conferido" e avisar no envio | Próxima correção |
| 6 | Média | Boleto falso passa na conferência: os dígitos verificadores não provam quem vai receber | Análise | Mostrar o banco emissor e lembrar de conferir o beneficiário no app do banco | Fase 4 |
| 7 | Média | Sem bloqueio no app; valores aparecem na lista de apps recentes | Código | Biometria e ocultação da prévia | Fase 6, ou antes |
| 8 | Baixa | Banco SQLite sem criptografia. O isolamento do Android protege, exceto em aparelho comprometido | Código | Avaliar SQLCipher | Opcional |
| 9 | Baixa | Código do boleto e chave Pix copiados ficam na área de transferência, sem marcação de sensível | Código | Marcar como sensível | Opcional |
| 10 | Baixa | Mensagem e telefone vão no endereço `wa.me`. Sem o WhatsApp instalado, abrem no navegador | Código | Aceitar o risco ou abrir somente o aplicativo | Opcional |
| 11 | Baixa | O banco não tem restrições próprias (aceita valor negativo e código inválido se gravado fora das telas) | Teste do repositório | Restrições `CHECK` antes de existir importação ou restauração | Fase 3 |
| 12 | Baixa | Telas de erro mostram o texto técnico da falha | Código | Mensagem simples | Opcional |
| 13 | Baixa | Depuração USB ligada no celular | Uso nesta sessão | Desligar quando não estiver instalando | Agora |

## O que está em ordem

- Sem permissão de internet na versão 1.2.0.
- Só a tela principal é acessível a outros apps, além de um componente do Android protegido pela permissão de sistema `DUMP`.
- APK assinado com chave própria (esquema v2).
- Nenhum arquivo de chave ou configuração encontrado pelo nome no histórico do Git; não há repositório remoto.
- Arquivos da chave legíveis apenas pelo meu usuário.
- Atualização do banco da versão 1 para a 2 testada sem perda.
- Toque duplo em "Salvar": não duplicou o cadastro no teste automático.

## Antes de ligar o login com Google

O login adiciona a permissão de internet e o primeiro serviço externo.

- [ ] No Google Cloud, restringir a chave de API ao pacote `app.avia.pessoal` e ao SHA-1 da chave.
- [ ] Ativar somente o provedor Google.
- [ ] Não criar Firestore nem Storage. Se um dia forem usados, escrever regras que limitem cada pessoa aos próprios dados.
- [ ] Saber que qualquer conta Google com o APK poderá se cadastrar.
- [ ] Separar o banco por conta, ou travar o aparelho em uma conta. Sem isso, outra conta no mesmo celular veria os mesmos dados. Sair da conta não protege o que está salvo.
- [ ] Não incluir Analytics.
- [ ] Avisar os amigos de que nome e e-mail ficam no painel do Firebase.
- [ ] Manter `google-services.json` fora do Git.

## Protótipo do Lovable

Tem banco online próprio, separado do app, e **não foi testado**. Se for continuar no ar, vale revisar quem pode ler e gravar cada tabela e o cadastro aberto. O link de prévia compartilhado na conversa dá acesso de visualização até expirar; revogue o compartilhamento se não precisar mais.

## Não coberto

Busca de vulnerabilidades conhecidas nas dependências, análise do APK por ferramenta especializada, teste do backup automático no aparelho e teste do backend do Lovable.

## Atualização na 2.4.0

- O backup no Drive agora fica visível na pasta "Avia" (escopo `drive.file`, que só enxerga arquivos criados pelo app). O arquivo não é criptografado: quem acessar o seu Drive consegue ler os dados financeiros. Compartilhar a pasta compartilha os dados.
- O Gmail passou a ler o corpo dos e-mails, além dos PDFs, ainda só para leitura e sempre com revisão antes de salvar.

## Atualização na 2.4.1

- Item 3 resolvido: backup automático do Android desligado (`allowBackup="false"` e `fullBackupContent="false"`). O banco não vai mais para a conta Google do celular nem é copiado na transferência entre aparelhos. A cópia de segurança passa a ser só o backup do Drive, controlado pelo app.

## 3.2.0: acesso por convite

- O repositório é público, então a lista de quem pode entrar fica só no Firestore (`convidados`), nunca no código.
- O login com Google continua aberto a qualquer conta, mas sem convite as regras do Firestore negam leitura e escrita, e o app mostra a tela de acesso restrito e não abre os dados.
- Só o dono (documento com `dono: true`, criado à mão no console) cria ou apaga convites. O convite vale para o e-mail Google exato, em minúsculas, e exige e-mail verificado.
- Para tirar o acesso de alguém: remover o convite em Ajustes → Quem pode entrar.

## 3.4.0: aviso de pagamento nas parcelas compartilhadas

- Quem deve passou a poder escrever no documento da parcela, mas só no campo `avisadoEm`: as regras usam `diff(resource.data).affectedKeys().hasOnly(['avisadoEm'])`. Valor, descrição, vencimento e o quanto já foi recebido continuam sendo só do credor.
- O documento passou a levar a chave Pix padrão do credor (`credorPix`), para quem deve pagar sem precisar pedir. É a mesma chave que já ia pelo WhatsApp na cobrança.
- A republicação do credor usa `SetOptions(merge: true)`, para não apagar o aviso de quem deve.

## Exclusão de conta

- As regras mudaram e precisam ser publicadas no console do Firebase: cada pessoa pode apagar o próprio convite (menos o do dono) e, mesmo sem convite, ler e apagar o que ela mesma gravou. Criar e alterar continuam exigindo convite.
- Com as regras antigas, quem tem convite já consegue excluir a conta, mas o e-mail fica na lista de convites, e quem perdeu o convite não consegue excluir.
