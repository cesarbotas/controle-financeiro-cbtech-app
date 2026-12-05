# Parte 5 — Da faixa interna para a produção

O AAB já está na faixa interna. Falta mover para produção e passar na revisão.

## 1. Testar na faixa interna (recomendado)

1. Na faixa interna, adicionar testers por e-mail (você, no mínimo)
2. Instalar via link opt-in no celular
3. Abrir o app e validar o básico (abre, dados salvam, ícone correto)

## 2. Avançar para produção

1. Faixa interna → **Promover a produção** (pode passar por teste
   fechado/aberto, opcional)
2. Em **Países**, confirmar Brasil (ou o que escolheu na Parte 3)
3. Revisar o release: `v1.0.0`, versionCode 1, release notes curtos em pt-BR

## 3. Enviar para revisão

1. **Production → Create release** (ou usar o promovido)
2. Preencher "O que há de novo"
3. Enviar para revisão

Primeira revisão de conta nova costuma levar de 1 a 7 dias. O console mostra
o status em **Overview**.

## 4. Depois do approve

- [ ] App aparece como publicado na busca da Play Store
- [ ] Instalar em um dispositivo limpo e conferir
- [ ] Comemorar 🎉

## Próximos releases

1. Bump de versão no `pubspec.yaml` (`1.0.1+2` — o `+2` é o versionCode,
   precisa sempre subir)
2. `git tag v1.0.1 && git push origin v1.0.1`
3. Promover da faixa interna para produção no console e submeter de novo

A revisão dos próximos updates é mais rápida (horas).
