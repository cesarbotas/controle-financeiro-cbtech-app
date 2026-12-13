# Parte 2C — Declarações obrigatórias no Play Console

Esta parte cobre as seções que ficam em **Conteúdo do app** e que
são necessárias para completar o fluxo de publicação.

---

## Seção 1 — Anúncios

**Menu:** Conteúdo do app → Anúncios

### Situação atual (antes do AdMob)

O app ainda **não contém anúncios** na versão atual. Selecione:

> ✅ **"Não, o app não contém anúncios"**

Clique em **Salvar**.

### Quando o AdMob for implementado (branch `feature/premium-admob`)

Depois de integrar o Google AdMob, volte aqui e mude para:

> ✅ **"Sim, o app contém anúncios"**

O Play Console vai pedir que você declare:
- Tipo de anúncio: **Intersticiais** (tela cheia entre ações)
- Rede de anúncios: **AdMob (Google)**
- O app permite remover anúncios via compra: **Sim** (R$ 9,99 — compra única)

---

## Seção 2 — Login do Google / Acesso a dados

**Menu:** Conteúdo do app → Acesso a dados

O app usa login do Google **apenas** para o backup no Google Drive
(funcionalidade opcional no Android). Não há login obrigatório para
usar o app.

1. Clique em **"Adicionar instruções de acesso"**
2. Preencha:
   - **O app requer login?** → **Não** (o app abre sem nenhum cadastro)
   - **Alguma funcionalidade requer login?** → **Sim**
   - **Qual funcionalidade?** → Backup no Google Drive
   - **Tipo de conta:** Google
3. No campo de instruções de teste, escreva:
   ```
   O login com Google é opcional e usado apenas para a funcionalidade
   de backup. Para testar sem login: abra o app, crie um perfil local,
   defina um PIN e use normalmente. Para testar o backup com Drive:
   acesse Configurações → Backup e Restauração → Enviar para o Google Drive.
   ```
4. Clique em **Salvar**

---

## Seção 3 — Segurança dos dados (revisão)

**Menu:** Conteúdo do app → Segurança dos dados

Revise os campos considerando o backup no Drive:

| Pergunta | Resposta |
|---|---|
| O app coleta dados do usuário? | **Não** (dados ficam no dispositivo) |
| O app compartilha dados com terceiros? | **Não** |
| O app usa criptografia no trânsito? | **Sim** (HTTPS para o Drive) |
| O app usa criptografia em repouso? | **Sim** (backup protegido por senha) |
| O usuário pode solicitar exclusão dos dados? | **Sim** (resetar dados nas configurações) |

Clique em **Salvar**.

---

## Seção 4 — Classificação de conteúdo (confirmação)

**Menu:** Conteúdo do app → Classificação de conteúdo

Se já preencheu, confirme que a classificação é:
- **Brasil:** Livre (L)
- **Classificação geral:** Everyone / Livre

Se ainda não preencheu:
1. Clique em **"Iniciar questionário"**
2. Categoria: **Utilitários / Produtividade**
3. Responda **Não** para todas as perguntas
4. Clique em **"Calcular classificação"** → **"Aplicar"**

---

## Seção 5 — Público-alvo (confirmação)

**Menu:** Conteúdo do app → Público-alvo e conteúdo

- Faixa etária: **18 e mais**
- O app atrai crianças involuntariamente? **Não**

Clique em **Salvar**.

---

## Seção 6 — Declaração de política de privacidade

**Menu:** Conteúdo do app → Política de privacidade

URL a usar:
```
https://cesarbotas.github.io/controle-financeiro-cbtech-app/privacy-policy.html
```

> Se a página ainda não estiver no ar, verifique se o workflow
> **"Deploy Web (Pages)"** rodou com sucesso em:
> https://github.com/cesarbotas/controle-financeiro-cbtech-app/actions

---

## Checklist desta parte

- [ ] Anúncios: declarado como "sem anúncios" (atualizar quando AdMob for integrado)
- [ ] Acesso a dados: login Google declarado como opcional (só para backup)
- [ ] Segurança dos dados: preenchida corretamente
- [ ] Classificação de conteúdo: Livre / Everyone
- [ ] Público-alvo: 18+
- [ ] Política de privacidade: URL cadastrada

---

## Próximo passo

Com todas as seções acima preenchidas, o Play Console vai liberar:
- **Configuração → Acesso à API** (para vincular a service account)

Siga para a **[Etapa 3 do Guia Completo](GUIA-COMPLETO-PLAY-STORE.md#etapa-3----criar-a-service-account-e-vincular-no-play-console)**.
