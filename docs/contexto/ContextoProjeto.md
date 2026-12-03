1. Planejamento das fases
1. Fase 1 — Fundação e autenticação local
    * Estrutura Flutter Android/iOS.  
    * Login e cadastro de perfil local.  
    * Banco SQLite.  
    * Configurações iniciais.  
    * Arquitetura preparada para API futura.  
2.  
3. Fase 2 — Contas financeiras
    * Cadastro de várias contas.  
    * Conta corrente, poupança, carteira e outras.  
    * Saldo inicial.  
    * Transferências entre contas.  
    * Histórico de movimentações.  
4.  
5. Fase 3 — Receitas e despesas
    * Cadastro de receitas.  
    * Cadastro de despesas.  
    * Categorias e subcategorias.  
    * Despesas fixas e variáveis.  
    * Parcelamentos.  
    * Filtros por período, conta e categoria.  
6.  
7. Fase 4 — Cartões de crédito
    * Cadastro de vários cartões.  
    * Limite individual.  
    * Dia de fechamento.  
    * Dia de vencimento.  
    * Compras e parcelamentos.  
    * Faturas abertas, fechadas e pagas.  
    * Controle de limite disponível.  
8.  
9. Fase 5 — Dashboard e relatórios
    * Resumo financeiro.  
    * Saldo total.  
    * Receitas e despesas.  
    * Gastos por categoria.  
    * Gastos por cartão.  
    * Evolução mensal.  
    * Próximos vencimentos.  
10.  
11. Fase 6 — Recursos avançados
    * Lançamentos recorrentes.  
    * Notificações.  
    * Exportação PDF e Excel.  
    * Backup e restauração.  
    * Metas financeiras.  
12.  
13. Fase 7 — API e autenticação Google
    * API C#/.NET.  
    * PostgreSQL.  
    * Login Google.  
    * Sincronização entre dispositivos.  
    * Controle de usuários.  
    * Backup em nuvem.   PROJETO: ORGANIZADOR FINANCEIRO PESSOAL
* 1. Objetivo
* Desenvolver um aplicativo de organização financeira pessoal, multiplataforma (Android e iOS), que permita ao usuário controlar suas receitas, despesas, contas bancárias e cartões de crédito em um único lugar.
* O sistema deverá oferecer uma experiência simples, intuitiva e moderna, permitindo acompanhar a situação financeira, consultar históricos, controlar faturas e visualizar relatórios.
* O desenvolvimento será realizado em fases, começando com uma aplicação totalmente local, sem dependência de API ou serviços externos.
* A arquitetura deverá permitir a evolução futura para uma aplicação centralizada com API C#/.NET, banco PostgreSQL e autenticação por Google.
* 2. Tecnologias e arquitetura
* Aplicativo
* Flutter.
* Dart.
* Compatibilidade com Android e iOS.
* Material Design 3.
* Interface responsiva.
* Gerenciamento de estado com Riverpod.
* Navegação com GoRouter.
* Banco de dados inicial
* SQLite.
* Drift como ORM.
* Persistência local.
* Migrações versionadas.
* Relacionamentos e integridade referencial.
* Arquitetura
* Adotar Clean Architecture com separação entre:
* Presentation.
* Application.
* Domain.
* Infrastructure/Data.
* Organizar o código por funcionalidades (feature-first), evitando dependências desnecessárias entre módulos.
* Preparação para o futuro
* A aplicação deverá utilizar interfaces para acesso aos dados, permitindo substituir as implementações locais por repositórios conectados à API sem reescrever as regras de negócio.
* Não implementar API, PostgreSQL ou autenticação Google nesta primeira etapa.
* 3. Usuários e autenticação
* O aplicativo deverá possuir uma tela de login.
* Na primeira versão:
* Cadastro de perfil local.
* Login local.
* Logout.
* Recuperação de acesso conforme o mecanismo local implementado.
* Possibilidade de proteger o acesso com PIN ou biometria.
* Não armazenar senhas em texto puro.
* Utilizar armazenamento seguro para credenciais e segredos.
* O usuário deverá possuir um identificador único (UUID).
* Todos os dados financeiros deverão estar associados ao perfil proprietário.
* A arquitetura deverá prever futuramente:
* Login com Google.
* Autenticação centralizada.
* API de usuários.
* Sincronização dos dados entre dispositivos.
* Importante: o login local não deverá ser confundido com autenticação em nuvem. Na primeira versão, os dados ficarão no dispositivo.
* 4. Módulo de contas financeiras
* Permitir que o usuário cadastre várias contas financeiras.
* Exemplos:
* Conta corrente.
* Conta poupança.
* Dinheiro em espécie.
* Carteira digital.
* Conta de investimento.
* Outras contas personalizadas.
* Cada conta deverá possuir:
* ID.
* Nome.
* Tipo.
* Instituição financeira (opcional).
* Saldo inicial.
* Saldo atual calculado.
* Data de criação.
* Status ativo/inativo.
* Cor ou identificação visual.
* Observações.
* Regras:
* Um usuário poderá cadastrar várias contas.
* Cada movimentação deverá poder ser associada a uma conta.
* Contas inativas não poderão receber novos lançamentos.
* O histórico de movimentações deverá ser preservado.
* A exclusão de contas com movimentações deverá ser protegida.
* Permitir edição e arquivamento.
* 5. Módulo de receitas e despesas
* Criar uma área específica para registrar movimentações financeiras.
* Receitas
* Campos:
* Descrição.
* Valor.
* Data de recebimento.
* Conta de destino.
* Categoria.
* Subcategoria.
* Observações.
* Status: recebido ou pendente.
* Exemplos:
* Salário.
* Freelance.
* Venda.
* Rendimentos.
* Outras receitas.
* Despesas
* Campos:
* Descrição.
* Valor.
* Data da compra ou despesa.
* Data de vencimento.
* Conta utilizada.
* Categoria.
* Subcategoria.
* Status: pago ou pendente.
* Tipo: fixa ou variável.
* Observações.
* Exemplos:
* Alimentação.
* Moradia.
* Transporte.
* Saúde.
* Educação.
* Lazer.
* Serviços.
* Compras.
* Outros.
* Categorias
* Permitir:
* Categorias padrão.
* Cadastro de categorias personalizadas.
* Subcategorias.
* Identificação por cores e ícones.
* Edição.
* Desativação.
* 6. Módulo de cartões de crédito
* Permitir cadastrar vários cartões de crédito.
* Cada cartão deverá possuir:
* ID.
* Nome do cartão.
* Banco ou instituição.
* Bandeira.
* Quatro últimos dígitos.
* Limite total.
* Dia de fechamento.
* Dia de vencimento.
* Conta utilizada para pagamento.
* Cor de identificação.
* Status ativo/inativo.
* Lançamentos do cartão
* Cada compra deverá possuir:
* Descrição.
* Valor total.
* Data da compra.
* Cartão utilizado.
* Categoria.
* Número de parcelas.
* Valor da parcela.
* Identificação da fatura.
* Observações.
* Faturas
* O sistema deverá controlar:
* Fatura aberta.
* Fatura fechada.
* Fatura paga.
* Valor total.
* Data de fechamento.
* Data de vencimento.
* Compras associadas.
* Pagamentos realizados.
* Regras importantes
* Uma compra realizada no cartão deverá gerar uma despesa vinculada ao cartão e à fatura correspondente.
* O valor da compra deverá comprometer o limite disponível.
* Compras parceladas deverão gerar as parcelas nas respectivas faturas.
* O limite disponível deverá considerar as compras que ainda comprometem o limite, inclusive parcelas futuras.
* O pagamento da fatura deverá gerar uma transferência ou movimentação de saída da conta financeira utilizada.
* O pagamento da fatura não poderá ser contabilizado novamente como uma despesa, pois as compras já foram registradas como despesas.
* Uma fatura não poderá ser considerada paga sem que exista um pagamento registrado.
* Permitir pagamento parcial de fatura, mantendo o saldo restante em aberto.
* Não permitir compras em cartões inativos.
* Preservar o histórico de faturas e pagamentos.
* 7. Transferências entre contas
* Permitir transferir valores entre contas cadastradas.
* Campos:
* Conta de origem.
* Conta de destino.
* Valor.
* Data.
* Descrição.
* Regras:
* A transferência deverá gerar uma saída na conta de origem e uma entrada na conta de destino.
* Não deverá ser contabilizada como receita ou despesa.
* Não permitir transferência entre contas iguais.
* Não permitir valores iguais ou inferiores a zero.
* 8. Dashboard financeiro
* Criar uma tela inicial com:
* Saldo consolidado das contas.
* Total de receitas do mês.
* Total de despesas do mês.
* Resultado financeiro mensal.
* Total de despesas pendentes.
* Total de faturas abertas.
* Próximos vencimentos.
* Gráfico de despesas por categoria.
* Gráfico de receitas versus despesas.
* Gastos por cartão.
* Permitir filtros por:
* Mês.
* Ano.
* Período personalizado.
* Conta.
* Cartão.
* 9. Regras gerais de validação
* Não permitir valores financeiros negativos em receitas, despesas, compras e transferências.
* Não permitir valores iguais a zero.
* Utilizar decimal para valores monetários, evitando cálculos com ponto flutuante impreciso.
* Validar datas.
* Validar campos obrigatórios.
* Impedir duplicidade acidental de lançamentos.
* Confirmar operações de exclusão.
* Não excluir movimentações financeiras sem preservar a integridade dos saldos e históricos.
* Garantir consistência entre compras, parcelas, faturas e pagamentos.
* Utilizar identificadores UUID.
* Garantir que os dados de um perfil não sejam acessíveis por outro perfil.
* Permitir arquivamento em vez de exclusão definitiva quando houver histórico financeiro.
* 10. Interface e experiência do usuário
* Criar uma interface moderna, limpa e intuitiva.
* Menu principal:
* Início.
* Movimentações.
* Contas.
* Cartões.
* Relatórios.
* Configurações.
* Utilizar:
* Cards financeiros.
* Gráficos.
* Ícones intuitivos.
* Cores para diferenciar receitas e despesas.
* Formulários objetivos.
* Navegação simples.
* Suporte a tema claro e escuro.
* Formatação monetária brasileira (R$).
* Datas no padrão brasileiro (DD/MM/AAAA).
* 11. Qualidade e testes
* Cada módulo deverá possuir:
* Validação de regras de negócio.
* Testes unitários.
* Testes de persistência.
* Testes de integração.
* Tratamento de erros.
* Estados de carregamento, sucesso e falha.
* As regras financeiras deverão ser testadas especialmente para evitar:
* Duplicidade de despesas.
* Duplicidade no pagamento de faturas.
* Saldo incorreto.
* Limite de cartão incorreto.
* Parcelas em faturas erradas.
* Transferências contabilizadas como receitas ou despesas.
* 12. Evolução futura
* Preparar o projeto para uma segunda arquitetura com:
* API ASP.NET Core C#.
* PostgreSQL.
* Autenticação Google.
* Controle de usuários.
* Sincronização de dados.
* Backup na nuvem.
* Controle de sessões e dispositivos.
* A camada de domínio e as regras financeiras deverão permanecer independentes da tecnologia de armazenamento.
* 13. Estratégia de execução
* O projeto deverá ser desenvolvido em fases independentes.
* Não implementar todas as funcionalidades de uma única vez.
* Para cada fase:
* Analisar os requisitos.
* Apresentar a estrutura técnica.
* Implementar o banco e as entidades necessárias.
* Implementar regras de negócio.
* Implementar interfaces.
* Criar testes.
* Executar testes e corrigir problemas.
* Apresentar o resultado.
* Aguardar aprovação antes de iniciar a próxima fase.
* O objetivo é construir um aplicativo financeiro confiável, escalável, organizado e preparado para evoluir de uma aplicação local para uma solução multiplataforma com sincronização em nuvem.
    *   Implemente a Fase 1 do projeto Organizador Financeiro.
* Objetivo: criar a estrutura inicial do aplicativo Flutter para Android e iOS.
* Requisitos:
* Configurar Flutter e Dart.
* Configurar Riverpod e GoRouter.
* Implementar Clean Architecture.
* Criar estrutura de pastas por funcionalidades.
* Configurar SQLite com Drift.
* Criar banco de dados com versionamento.
* Criar cadastro de perfil local.
* Criar tela de login.
* Implementar logout.
* Preparar proteção com PIN e biometria.
* Criar tela inicial provisória.
* Implementar tema claro e escuro.
* Criar interfaces de repositórios para permitir futura substituição do banco local por uma API C#.
* Não implementar ainda contas, receitas, despesas ou cartões.
* Entregar:
* Estrutura do projeto.
* Banco configurado.
* Autenticação local funcional.
* Navegação funcional.
* Testes unitários.
* Instruções para executar no Android e iOS.
* Ao finalizar, apresentar o resultado e aguardar aprovação.

Implemente a Fase 2 do Organizador Financeiro.
Criar o módulo de contas financeiras.
Funcionalidades:
* Cadastrar várias contas.
* Editar contas.
* Arquivar contas.
* Definir saldo inicial.
* Consultar saldo atual.
* Visualizar histórico.
* Realizar transferências entre contas.
  Implementar validações de negócio e persistência local com Drift.
  Garantir que transferências não sejam contabilizadas como receitas ou despesas.
  Criar testes para saldos, transferências e integridade dos dados.
  Não implementar cartões nesta fase.
  Aguardar aprovação antes de avançar.


Implemente a Fase 3 do Organizador Financeiro.
Criar o módulo de receitas e despesas.
Funcionalidades:
* Cadastro de receitas.
* Cadastro de despesas.
* Categorias e subcategorias.
* Lançamentos pagos e pendentes.
* Despesas fixas e variáveis.
* Parcelamentos.
* Filtros por data, categoria e conta.
* Edição e cancelamento de lançamentos.
  Garantir atualização correta dos saldos das contas.
  Implementar validações, testes unitários e testes de persistência.
  Não implementar cartões de crédito nesta fase.
  Aguardar aprovação antes de avançar.


Implemente a Fase 4 do Organizador Financeiro.
Criar o módulo completo de cartões de crédito.
Funcionalidades:
* Cadastro de vários cartões.
* Limite total e disponível.
* Dia de fechamento.
* Dia de vencimento.
* Compras.
* Compras parceladas.
* Geração automática de parcelas.
* Faturas abertas e fechadas.
* Pagamento total e parcial.
* Histórico de faturas.
* Vinculação da conta utilizada para pagamento.
  Regras fundamentais:
* Compra no cartão é uma despesa.
* Pagamento da fatura não é uma nova despesa.
* Parcelas futuras devem comprometer o limite.
* O pagamento deve atualizar corretamente o saldo da conta.
* Evitar duplicidade de lançamentos.
* Preservar o histórico financeiro.
  Criar testes específicos para fechamento, vencimento, parcelamento, limite disponível e pagamento de faturas.
  Aguardar aprovação antes de avançar.

Implemente a Fase 5 do Organizador Financeiro.
Criar dashboard financeiro com:
* Saldo total.
* Receitas do mês.
* Despesas do mês.
* Resultado mensal.
* Gastos por categoria.
* Gastos por cartão.
* Faturas pendentes.
* Próximos vencimentos.
* Gráficos de evolução financeira.
  Implementar filtros por período, conta e cartão.
  Os valores apresentados devem ser calculados a partir das movimentações reais, sem duplicidade de compras e pagamentos de faturas.
  Criar testes para validar os indicadores e relatórios.


Arquitetura inicial
Flutter — Android / iOS
Interface, navegação e gerenciamento de estado

Domain + Application
Regras financeiras e casos de uso

Repositories
Interfaces independentes do armazenamento

SQLite + Drift
Fase inicial
Dados armazenados no dispositivo

Evolução futura
API ASP.NET Core + PostgreSQL
Autenticação Google e sincronização


1. Definições oficiais do projeto
   Configuração do produto
   Definida
   Configuração	Decisão
   Plataformas	Android e iOS
   Perfil local	Único
   Finalidade	Financeiro pessoal
   Cartões	Somente crédito
   Lançamentos	Manuais
   Moeda	BRL (R$)
   Banco inicial	SQLite + Drift
   Backup	Manual
   Backend inicial	Nenhum
   Backend futuro	C#/.NET + PostgreSQL
   Autenticação futura	Google
   Estado inicial	Offline
2. Arquitetura atualizada
   Minha recomendação é manter Flutter + Riverpod + GoRouter + Drift, mas acrescentar algumas regras arquiteturais para evitar retrabalho na evolução.
   Arquitetura da aplicação
   Flutter
   Android / iOS · Interface e navegação

Presentation
Telas · Widgets · Riverpod · GoRouter

Application + Domain
Use cases · Entidades · Validações · Regras financeiras

Infrastructure
Repositories · Mappers · Persistência

SQLite + Drift
Implementação inicial
Banco local e transações consistentes

Evolução planejada
API ASP.NET Core + PostgreSQL
Google Identity · Sincronização · Backup remoto
Estrutura de pastas recomendada
lib/
├── core/
│   ├── database/
│   ├── errors/
│   ├── security/
│   ├── money/
│   ├── theme/
│   └── utils/
│
├── features/
│   ├── authentication/
│   ├── dashboard/
│   ├── accounts/
│   ├── transactions/
│   ├── categories/
│   ├── credit_cards/
│   ├── invoices/
│   ├── reports/
│   ├── backup/
│   └── settings/
│
├── shared/
│   ├── widgets/
│   └── extensions/
│
└── main.dart
Cada funcionalidade deverá conter suas próprias camadas quando necessário:
accounts/
├── domain/
├── application/
├── infrastructure/
└── presentation/
Decisão importante: as entidades financeiras não devem depender de Drift, Flutter ou de qualquer biblioteca de interface. Isso facilitará a substituição do armazenamento local pela API futuramente.
3. Regras de negócio atualizadas
   Estas serão as regras oficiais que os agentes de desenvolvimento deverão seguir.
   3.1. Perfil e acesso
* Existirá somente um perfil financeiro por instalação.  
* O perfil será criado no primeiro acesso.  
* Não haverá troca de usuário ou cadastro de outros perfis nesta versão.  
* O perfil terá identificador UUID.  
* Os dados financeiros pertencerão ao perfil local.  
* O acesso poderá ser protegido por PIN e biometria.  
* A biometria será opcional.  
* O acesso local não dependerá de internet.  
* Não haverá recuperação de senha por e-mail na versão local.  
                                                                                                                                                                                                                                                                                                                                                                                            Uma observação: o PIN ou a biometria serão mecanismos de proteção do aplicativo, não autenticação de uma conta online.
                                                                                                                                                                                                                                                                                                                                                                                            3.2. Contas financeiras
                                                                                                                                                                                                                                                                                                                                                                                            Permitir cadastrar várias contas dentro do mesmo perfil.
                                                                                                                                                                                                                                                                                                                                                                                            Tipos iniciais:
* Conta corrente.  
* Conta poupança.  
* Dinheiro em espécie.  
* Carteira digital.  
* Investimentos.  
* Outras.  
                                                                                             Regras:
* Cada conta terá saldo inicial.  
* O saldo atual será calculado pelas movimentações.  
* Transferências serão registradas como operações próprias.  
* Transferências não serão contabilizadas como receitas ou despesas.  
* Contas poderão ser arquivadas.  
* Não permitir exclusão de contas com histórico sem tratamento adequado.  
                                                                                                                                                                                                                                                    3.3. Receitas e despesas
                                                                                                                                                                                                                                                    Todos os lançamentos serão manuais.
                                                                                                                                                                                                                                                    Não haverá:
* Geração automática de despesas mensais.  
* Geração automática de salários.  
* Repetição automática de lançamentos.  
* Criação automática de parcelas recorrentes.  
                                                                                                                  Se uma despesa acontecer novamente, o usuário deverá cadastrá-la manualmente.
                                                                                                                  As despesas poderão ser:
* Fixas.  
* Variáveis.  
* À vista.  
* Parceladas, quando aplicável.  
                                Status:
* Pendente.  
* Pago.  
             As receitas terão:
* Pendente.  
* Recebido.  
             Os lançamentos deverão possuir data de competência ou ocorrência e data de pagamento/recebimento, quando aplicável, para permitir relatórios corretos.
             3.4. Cartões de crédito
             Somente cartões de crédito serão aceitos.
             Cada cartão poderá possuir:
* Nome personalizado.  
* Banco.  
* Bandeira.  
* Quatro últimos dígitos.  
* Limite.  
* Dia de fechamento.  
* Dia de vencimento.  
* Conta utilizada para pagamento.  
                                                                                                                    Regras fundamentais:
1. Cada cartão terá suas próprias faturas.  
2. Compras serão associadas ao cartão.  
3. Compras parceladas gerarão parcelas futuras.  
4. As parcelas deverão ser distribuídas nas faturas corretas.  
5. O limite será comprometido pelas compras realizadas, inclusive parcelas futuras.  
6. O pagamento da fatura reduzirá o saldo da conta bancária.  
7. O pagamento da fatura não gerará uma segunda despesa.  
8. Pagamentos parciais deverão atualizar o saldo pendente da fatura.  
9. Compras não poderão ser registradas em cartões inativos.  
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          Exemplo de contabilização:
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          Operação	Despesa	Conta bancária
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          Compra no cartão de R$ 500	+ R$ 500	Sem alteração
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          Pagamento da fatura de R$ 500	Sem nova despesa	- R$ 500
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          3.5. Moeda e valores
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          A moeda será exclusivamente o Real brasileiro.
* Formatação: R$ 1.250,50.  
* Separador decimal: vírgula.  
* Separador de milhares: ponto.  
* Banco de dados: valores monetários armazenados como inteiros em centavos (int), evitando imprecisão de ponto flutuante.  
* Não haverá conversão cambial.  
                                                                                                                                                                                                                 3.6. Backup e restauração
                                                                                                                                                                                                                 O backup será manual.
                                                                                                                                                                                                                 Funcionalidades necessárias:
* Exportar todos os dados.  
* Importar backup existente.  
* Validar integridade antes da restauração.  
* Verificar versão do arquivo.  
* Preservar relacionamentos entre contas, cartões, movimentações e faturas.  
* Proteger o arquivo com criptografia e senha.  
* Solicitar confirmação antes de substituir os dados atuais.  
                                                                                                                                                                                                                                                          Formato recomendado: arquivo .zip com dados JSON e metadados, protegido por criptografia autenticada.
                                                                                                                                                                                                                                                          Não utilizar backup automático na nuvem nesta fase.
                                                                                                                                                                                                                                                          Atenção ao backup
                                                                                                                                                                                                                                                          Como os dados serão exclusivamente locais, a desinstalação do aplicativo ou perda do aparelho poderá ocasionar perda das informações. O usuário deverá ser orientado a realizar backups periódicos e guardar os arquivos fora do dispositivo.
4. Modelo de dados atualizado
   A estrutura inicial deverá contemplar as seguintes entidades:
   Entidade	Responsabilidade
   UserProfile	Perfil local único
   Account	Contas financeiras
   Category	Categorias
   Subcategory	Subcategorias
   Transaction	Receitas e despesas
   Transfer	Transferências
   CreditCard	Cartões de crédito
   CreditCardPurchase	Compras
   PurchaseInstallment	Parcelas
   Invoice	Faturas
   InvoicePayment	Pagamentos
   BackupMetadata	Informações de backup
   Regras de modelagem:
* Todas as entidades deverão possuir UUID.  
* Movimentações deverão possuir datas de criação e atualização.  
* Utilizar transações SQLite para operações financeiras compostas.  
* Utilizar chaves estrangeiras.  
* Utilizar exclusão lógica quando houver histórico.  
* Implementar versionamento das migrações.  
* Não criar tabelas para recorrências automáticas nesta versão.  
* Não criar tabelas de usuários múltiplos nesta versão.  
                                                                                                                                                                                                                                                                                                                                                                        A modelagem deverá prever um userId nas entidades financeiras, mesmo com um único perfil local. Isso facilita a futura associação dos dados ao usuário autenticado na API.
5. Prompts atualizados para cada fase
   Os prompts abaixo já consideram todas as suas decisões. Podem ser utilizados individualmente em sequência no Cursor ou Claude Code.
   ORGANIZADOR FINANCEIRO — ROADMAP TÉCNICO DE DESENVOLVIMENTO
   CONFIGURAÇÃO FIXA DO PROJETO
* Flutter + Dart.
* Android e iOS.
* Riverpod.
* GoRouter.
* Clean Architecture.
* SQLite + Drift.
* Um único perfil local por instalação.
* Aplicativo de uso pessoal.
* Somente cartões de crédito.
* Moeda BRL.
* Lançamentos exclusivamente manuais.
* Backup e restauração manuais.
* Sem API na primeira versão.
* Preparado para futura API ASP.NET Core + PostgreSQL.
* Preparado para autenticação Google futura.
  Não alterar essas definições sem autorização.

FASE 1 — FUNDAÇÃO, BANCO LOCAL E ACESSO
Implemente a fundação do Organizador Financeiro.
Objetivos
1. Criar projeto Flutter multiplataforma.
2. Configurar Android e iOS.
3. Configurar Riverpod.
4. Configurar GoRouter.
5. Implementar Clean Architecture.
6. Configurar SQLite com Drift.
7. Criar sistema de migrações.
8. Criar perfil local único.
9. Implementar primeiro acesso.
10. Implementar tela de acesso local.
11. Implementar bloqueio por PIN.
12. Preparar autenticação biométrica opcional.
13. Criar tema claro e escuro.
14. Criar estrutura de navegação principal.
    Perfil local
    Criar UserProfile com:
* Id UUID.
* Nome.
* Data de criação.
* Data de atualização.
* PIN protegido por mecanismo seguro.
* Preferências do aplicativo.
  Não implementar múltiplos usuários.
  Telas
* Boas-vindas.
* Criação do perfil.
* Configuração de PIN.
* Login local.
* Dashboard provisório.
* Configurações.
  Segurança
* Não armazenar PIN em texto puro.
* Utilizar armazenamento seguro do dispositivo.
* Não depender de internet.
* Não implementar autenticação Google.
  Entregáveis
* Projeto funcional.
* Banco local.
* Migrações.
* Estrutura arquitetural.
* Navegação.
* Testes unitários.
* Testes de persistência.
  Não iniciar a Fase 2 sem validar esta etapa.

FASE 2 — CONTAS FINANCEIRAS
Implementar o gerenciamento de contas financeiras.
Funcionalidades
* Cadastrar várias contas.
* Editar contas.
* Arquivar contas.
* Definir saldo inicial.
* Consultar saldo atual.
* Consultar histórico.
* Criar transferências entre contas.
  Tipos de contas
* Corrente.
* Poupança.
* Dinheiro.
* Carteira digital.
* Investimentos.
* Outros.
  Regras
* Um único perfil poderá possuir várias contas.
* Todas as contas deverão pertencer ao perfil local.
* Saldo inicial deverá ser preservado.
* Transferências deverão gerar movimentações vinculadas.
* Transferências não serão receitas ou despesas.
* Não permitir valores zerados ou negativos.
* Não permitir transferência entre a mesma conta.
* Utilizar transações de banco para garantir consistência.
  Telas
* Lista de contas.
* Cadastro de conta.
* Edição de conta.
* Detalhes da conta.
* Histórico.
* Nova transferência.
  Testes
  Validar:
* Saldo inicial.
* Entradas.
* Saídas.
* Transferências.
* Contas arquivadas.
* Consistência dos saldos.
  Não iniciar a Fase 3 sem aprovação.

FASE 3 — RECEITAS E DESPESAS
Implementar o controle de movimentações financeiras.
Receitas
Campos:
* Descrição.
* Valor.
* Data de competência.
* Data de recebimento.
* Conta.
* Categoria.
* Subcategoria.
* Status.
* Observações.
  Despesas
  Campos:
* Descrição.
* Valor.
* Data da ocorrência.
* Data de vencimento.
* Data do pagamento.
* Conta utilizada.
* Categoria.
* Subcategoria.
* Tipo fixa ou variável.
* Status.
* Observações.
  Categorias padrão
  Receitas:
* Salário.
* Freelance.
* Rendimentos.
* Vendas.
* Outros.
  Despesas:
* Moradia.
* Alimentação.
* Transporte.
* Saúde.
* Educação.
* Lazer.
* Compras.
* Serviços.
* Assinaturas.
* Outros.
  Permitir categorias personalizadas.
  Regras
* Todos os lançamentos serão manuais.
* Não criar agendamento ou recorrência automática.
* Permitir lançamento pendente.
* Permitir marcar como pago ou recebido.
* Permitir edição e cancelamento.
* Permitir filtros por data, conta e categoria.
* Garantir atualização correta dos saldos.
* Não permitir valores inválidos.
  Interface
* Lista de movimentações.
* Cadastro de receita.
* Cadastro de despesa.
* Detalhes da movimentação.
* Filtros.
* Categorias.
  Testes
  Validar:
* Receita recebida.
* Receita pendente.
* Despesa paga.
* Despesa pendente.
* Atualização dos saldos.
* Cancelamentos.
* Edição.
* Filtros.
  Não iniciar a Fase 4 sem aprovação.

FASE 4 — CARTÕES DE CRÉDITO E FATURAS
Implementar o módulo de cartões de crédito.
Cadastro
* Nome do cartão.
* Instituição financeira.
* Bandeira.
* Últimos quatro dígitos.
* Limite.
* Dia de fechamento.
* Dia de vencimento.
* Conta utilizada para pagamento.
* Cor de identificação.
* Status.
  Compras
* Descrição.
* Valor total.
* Data da compra.
* Cartão.
* Categoria.
* Número de parcelas.
* Observações.
  Parcelamento
* Gerar parcelas automaticamente a partir da compra.
* Distribuir parcelas entre faturas.
* Manter histórico.
* Controlar valores individuais.
* Tratar arredondamentos em centavos.
* Não gerar recorrências automáticas de despesas comuns.
  Faturas
* Aberta.
* Fechada.
* Parcialmente paga.
* Paga.
  Regras financeiras
1. Compra no cartão deverá ser contabilizada como despesa.
2. Compra deverá comprometer o limite.
3. Parcelas futuras também deverão comprometer o limite.
4. Pagamento da fatura não será uma nova despesa.
5. Pagamento deverá reduzir o saldo da conta utilizada.
6. Pagamento parcial deverá manter o restante em aberto.
7. Não permitir pagamento acima do saldo devido.
8. Não duplicar pagamentos.
9. Não permitir compras em cartões inativos.
10. Compras canceladas deverão ajustar as faturas e o limite.
11. Não permitir alteração de faturas pagas sem operação de estorno apropriada.
    Regras de fechamento
* Compras realizadas até a data de fechamento, inclusive, entram na fatura que está sendo fechada.
* Compras posteriores entram na próxima fatura.
* Considerar o calendário real, inclusive meses com menos dias.
* Não permitir datas de fechamento e vencimento inválidas.
* Preservar o histórico quando o usuário alterar as configurações do cartão.
  Testes obrigatórios
* Compra à vista.
* Compra parcelada.
* Compra no dia de fechamento.
* Compra depois do fechamento.
* Fatura aberta.
* Fatura fechada.
* Pagamento total.
* Pagamento parcial.
* Cancelamento.
* Limite disponível.
* Parcelas futuras.
  Não iniciar a Fase 5 sem aprovação.

FASE 5 — DASHBOARD E RELATÓRIOS
Implementar a visão consolidada da situação financeira.
Dashboard
Apresentar:
* Saldo consolidado.
* Receitas do mês.
* Despesas do mês.
* Resultado mensal.
* Despesas pendentes.
* Receitas pendentes.
* Faturas abertas.
* Próximos vencimentos.
* Gastos por categoria.
* Gastos por cartão.
  Gráficos
* Receitas versus despesas.
* Evolução financeira mensal.
* Despesas por categoria.
* Despesas por cartão.
* Distribuição de despesas.
  Filtros
* Mês.
* Ano.
* Período personalizado.
* Conta.
* Cartão.
* Categoria.
  Regras
* Não contabilizar pagamento de fatura como nova despesa.
* Não contabilizar transferências como receitas ou despesas.
* Separar valores realizados de valores pendentes.
* Permitir visualizar compras parceladas.
* Utilizar exclusivamente BRL.
  Testes
  Validar os totais do dashboard com os lançamentos existentes no banco.
  Não iniciar a Fase 6 sem aprovação.

FASE 6 — BACKUP, RESTAURAÇÃO E EXPORTAÇÃO
Implementar ferramentas para proteção dos dados.
Backup
* Exportar todos os dados.
* Gerar arquivo protegido por senha.
* Utilizar criptografia autenticada.
* Incluir versão do formato.
* Incluir data de geração.
* Incluir identificador do perfil.
* Preservar relacionamentos.
  Restauração
* Selecionar arquivo.
* Validar arquivo.
* Solicitar senha.
* Validar integridade.
* Exibir resumo dos dados encontrados.
* Solicitar confirmação.
* Restaurar os dados de forma transacional.
  Exportações
  Preparar:
* PDF.
* CSV.
* Excel.
  Regras
* Não realizar backup automático.
* Não enviar informações para serviços externos.
* Não sobrescrever dados sem confirmação.
* Não permitir restauração de arquivo inválido.
* Preservar integridade financeira.
  Testes
* Backup completo.
* Backup sem dados.
* Arquivo corrompido.
* Senha incorreta.
* Restauração.
* Compatibilidade de versões.
* Integridade dos relacionamentos.
  Não iniciar a Fase 7 sem aprovação.

FASE 7 — EVOLUÇÃO PARA API C# E GOOGLE
Esta fase somente será iniciada quando as fases anteriores estiverem funcionando.
Backend
Criar API com:
* ASP.NET Core.
* C#.
* PostgreSQL.
* Entity Framework Core.
* Autenticação e autorização.
* Controle de usuários.
* Versionamento de API.
  Autenticação
* Login Google.
* Identidade centralizada.
* Associação dos dados locais à conta autenticada.
* Proteção por usuário.
* Controle de sessões.
  Sincronização
* Envio dos dados locais para API.
* Download dos dados remotos.
* Tratamento de conflitos.
* Identificação de registros alterados.
* Controle de sincronização.
* Estratégia para uso offline.
  Migração
  Permitir migrar os dados locais existentes sem perda de informações.
  Não reescrever as regras de negócio financeiras para adicionar a API.

REGRAS GERAIS DE DESENVOLVIMENTO
1. Implementar somente a fase solicitada.
2. Não antecipar funcionalidades de fases futuras.
3. Não criar funcionalidades não aprovadas.
4. Não utilizar dados fictícios como se fossem dados reais.
5. Não duplicar regras de negócio na interface.
6. Utilizar transações para operações financeiras.
7. Utilizar valores monetários em centavos.
8. Criar testes automatizados.
9. Documentar decisões arquiteturais.
10. Manter código organizado e reutilizável.
11. Não adicionar dependências desnecessárias.
12. Validar Android e iOS.
13. Preservar compatibilidade com futuras migrações.
14. Apresentar os arquivos modificados e os testes executados.
15. Aguardar aprovação antes de iniciar a próxima fase.
    O resultado esperado é um aplicativo financeiro pessoal confiável, offline, simples de utilizar e preparado para futura sincronização em nuvem.
6. Ordem de execução recomendada
   Roadmap de desenvolvimento
1. Primeiro passo Fase 1 — Fundação Criar o aplicativo, banco, perfil e acesso local.  
2. Fase 2 — Contas Garantir que os saldos e transferências estejam corretos.  
3. Fase 3 — Movimentações Implementar o controle financeiro diário.  
4. Fase 4 — Cartões Implementar o controle de compras, limites e faturas.  
5. Fase 5 — Dashboard Apresentar os indicadores consolidados.  
6. Fase 6 — Backup Proteger os dados financeiros.  
7. Fase 7 — Nuvem Evoluir para API, Google e sincronização.  
7. Uma recomendação adicional antes de começar
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         Eu acrescentaria três requisitos que considero muito importantes para um organizador financeiro:
1. Visão por competência e por caixa: saber quanto você gastou no mês e quanto efetivamente saiu da conta. São indicadores diferentes.  
2. Previsão de saldo: mostrar quanto dinheiro estará disponível considerando despesas pendentes, receitas previstas e faturas futuras, sem confundir previsão com saldo realizado.  
3. Auditoria financeira: manter histórico de alterações, cancelamentos e pagamentos para facilitar a identificação de divergências.  
                                                                                                                                                                                                                                                                                                                           Esses três recursos podem ser incorporados às fases 3, 4 e 5 sem aumentar muito a complexidade inicial.
                                                                                                                                                                                                                                                                                                                           Minha recomendação final: comece com Flutter e Drift, implemente primeiro a Fase 1 e não avance para os lançamentos financeiros antes de validar a persistência, a segurança e a arquitetura. O maior cuidado desse projeto deve ser a consistência dos cálculos financeiros.

