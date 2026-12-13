# Modelo Premium + AdMob

**Branch:** `feature/premium-admob`
**Status:** aguardando merge da `feature/SubidaNaPlayStore`

---

## Modelo de negócio

| Item | Detalhe |
|---|---|
| App base | Gratuito com anúncios |
| Remoção de anúncios | Compra única de **R$ 9,99** (in-app purchase) |
| Tipo de anúncio | Intersticial (tela cheia entre ações) |
| Rede | Google AdMob |
| Plataformas | Android (Play Store) e iOS (App Store) |

---

## O que precisa ser feito

### 1. Criar contas externas (você faz manualmente)

#### AdMob
1. Acesse https://admob.google.com
2. Faça login com a mesma conta Google do Play Console
3. Clique em **"Começar"** e siga o cadastro
4. Depois do cadastro: **Aplicativos → Adicionar app**
   - Plataforma: Android
   - O app está no Google Play? **Não** (ainda — adicionar depois que publicar)
   - Nome do app: `Controle Financeiro`
5. Anote o **ID do app AdMob** (formato: `ca-app-pub-XXXXXXXX~XXXXXXXXXX`)
6. Criar um bloco de anúncios:
   - Tipo: **Intersticial**
   - Nome: `intersticial_principal`
7. Anote o **ID do bloco de anúncios** (formato: `ca-app-pub-XXXXXXXX/XXXXXXXXXX`)

#### Google Play Billing (para a compra in-app)
Configurado dentro do Play Console, não precisa de conta separada.
Feito após o primeiro upload do AAB (Etapa 4 do guia de publicação).

---

### 2. O que será desenvolvido no código

#### Dependências a adicionar
```yaml
google_mobile_ads: ^5.x.x     # AdMob
in_app_purchase: ^3.x.x       # Compra in-app via Google Play Billing
shared_preferences: ^2.x.x    # já existe — persiste status premium
```

#### Arquivos novos
```
lib/
  features/
    premium/
      application/
        premium_provider.dart     # estado isPremium, lógica de compra
      data/
        services/
          purchase_service.dart   # in_app_purchase wrapper
          admob_service.dart      # inicialização e controle de ads
      presentation/
        screens/
          premium_screen.dart     # tela "Remova os anúncios por R$ 9,99"
        widgets/
          interstitial_ad_controller.dart  # quando e como exibir
```

#### Lógica principal
- `isPremium` começa como `false`, salvo em `SharedPreferences`
- Quando o usuário compra, `isPremium = true` e os anúncios param
- Intersticiais aparecem: ao abrir o detalhe de uma transação, ao sair
  do formulário de lançamento e ao abrir o detalhe do cartão
- Máximo 1 intersticial a cada 3 minutos (evitar abuso)
- Em modo de teste o AdMob usa IDs de teste para não infringir as políticas

#### IDs de teste (usar durante o desenvolvimento)
```dart
// Android — IDs oficiais de teste do Google (não geram receita real)
const String testAppId     = 'ca-app-pub-3940256099942544~3347511713';
const String testAdUnitId  = 'ca-app-pub-3940256099942544/1033173712';
```

---

### 3. Declarações a atualizar no Play Console

Depois de integrar o AdMob, volte em:
**Play Console → Conteúdo do app → Anúncios** e mude para:
- ✅ Sim, o app contém anúncios
- Tipo: Intersticial
- Rede: AdMob

---

### 4. Ordem de execução

1. `feature/SubidaNaPlayStore` → merge na `main` → app publicado na faixa interna
2. Criar conta AdMob e anotar os IDs reais
3. Configurar produto de compra no Play Console (`remove_ads` — R$ 9,99)
4. Implementar `feature/premium-admob`
5. Testar com IDs de teste em modo debug
6. Testar compra com conta de teste do Play
7. Atualizar declaração de anúncios no Play Console
8. Tag `v1.1.0` → workflow sobe o novo AAB
9. Promover para produção

---

### 5. Checklist

- [ ] Conta AdMob criada
- [ ] ID do app AdMob anotado
- [ ] ID do bloco intersticial anotado
- [ ] Produto `remove_ads` criado no Play Console (R$ 9,99)
- [ ] Dependências adicionadas ao pubspec.yaml
- [ ] `PremiumProvider` implementado
- [ ] `AdmobService` implementado com controle de frequência
- [ ] `PurchaseService` implementado
- [ ] Intersticiais aparecendo apenas para não-premium
- [ ] Compra funcionando e persistindo `isPremium`
- [ ] Testado em dispositivo físico Android
- [ ] Declaração de anúncios atualizada no Play Console
- [ ] Tag `v1.1.0` publicada
