# MCP, PR 4: conectar e gerenciar assistentes no app. Plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** o usuário aprova a conexão de um assistente em `/connect-assistant` e o pausa ou desconecta em Configurações; o nginx leva o assistente até o servidor.

**Architecture:** o nginx repassa `/mcp`, `/oauth/` e `/.well-known/oauth-*` à API. `lib/features/assistants/` tem API, modelos, controller, a tela de permissão e o cartão. Aprovar ou recusar devolve um endereço, e o navegador vai para ele.

**Spec:** `monthra-server/docs/superpowers/specs/2027-01-02-mcp-design.md` (§3.2, §3.3, §5.1, §6, §7)

**Branch:** `feature/connect-assistant`, de `develop`, com PR para `develop`. Execução direta na sessão.

## Fora deste PR

- PR 5: barra ao vivo, histórico de cada assistente, citar os assistentes nas telas de exportação e exclusão da conta, ligar `MCP_ENABLED`.
- PRs 6 e 7: escrita.

## Decisões

- **O id do pedido passa do fragmento para `?request=`** no redirecionamento do app. O caminho de volta do login (`from`) leva caminho e query, nunca fragmento. O id não é segredo: vale 10 min e só para quem o abriu primeiro. O log do nginx não grava a query.
- **Sem um id válido, a tela abre sem login:** só há um erro a explicar.
- **O código de `#error=` nunca é mostrado**, só escolhe a frase: o link pode ser forjado.
- **Com `MCP_ENABLED=false` (`404`), o cartão não aparece**, nem enquanto carrega.
- **O endereço do servidor MCP aparece também com assistentes conectados**, para conectar o segundo.
- **`/.well-known/` desconhecido responde `404`**, não a página do app, para não confundir a descoberta.
- **Permissão desconhecida é mostrada com o nome técnico:** nada é concedido sem aparecer.

## Global Constraints

- Textos em pt-BR, es-ES e en-US; alvos de 44 px; dois temas.
- `clientHost` sempre ao lado de `clientName`, que é texto do próprio assistente.
- O endereço de retorno só é aceito em `https`, ou `http` em `localhost`, `127.0.0.1` e `::1`.
- Nenhum golden atual muda.

## Tasks

### Task 1: Rotas até o servidor

**Files:** Create `nginx/api-proxy.conf` · Modify `nginx/nginx.conf`, `Dockerfile`, `web_dev_config.yaml`, `scripts/smoke-web.sh`

- [x] `smoke-web.sh`: sem API, as rotas repassadas respondem `502`, nunca a página; `/.well-known/openid-configuration` é `404`; `/connect-assistant` é a página.
- [x] Implementar; testar a imagem com uma API de eco.

### Task 2: Dados e saída do app

**Files:** Create `lib/features/assistants/{data,application}/`, `lib/core/platform/leave_app*.dart` · Modify `api_problem.dart`, `change_password_page.dart` · Test ao lado

- [x] `AssistantsApi`: `request`, `approve`, `deny` (endereço validado), `list`, `setPaused`, `disconnect`.
- [x] `AssistantsController`: `null` com o recurso desligado; zera com o usuário; relê depois da troca de senha.

### Task 3: Tela de permissão

**Files:** Create `connect_assistant_page.dart` · Modify `routes.dart`, `router.dart`, `step_up_form.dart` · Test `connect_assistant_test.dart`, `router_test.dart`

- [x] Testes: volta do login com o mesmo id; senha errada; verificação em duas etapas ligada em outro lugar; pedido vencido; limite de 20; recusar; erro forjado; permissão desconhecida.

### Task 4: Configurações → Assistentes

**Files:** Create `assistants_section.dart` · Modify `settings_sections.dart`, `settings_page.dart` · Test `assistants_section_test.dart`

- [x] Testes: desligado, vazio, pausar, retomar, desconectar com confirmação, já desconectado em outro lugar, falhas.

### Task 5: Privacidade, documentação e revisão

- [x] Política em pt, es e en (rascunho para o usuário revisar), `make landing`.
- [x] README, `CLAUDE.md`, goldens (CI), `make lint`, `make test`, fluxo real local pelo nginx, revisão do diff, PR.

## Condição para ligar `MCP_ENABLED`

Conexão real com Claude e ChatGPT, em HTTPS. Se ela parar depois de aprovar, o primeiro suspeito é `Cross-Origin-Opener-Policy: same-origin`, na página e no `302` da API, que corta a ligação com a janela que abriu o login.
