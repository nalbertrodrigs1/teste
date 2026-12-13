# HANDOFF — orquestrador

**Função de longo prazo:** manter o projeto coerente entre sessões e harnesses — priorizar, distribuir trabalho, mover planos, revisar commits e resolver conflito entre domínios.
**Atualizado em:** 2026-12-13 · **Último commit:** docs da fase 1 · **Harness:** opencode

## Estado atual
- **Fase 1** definida em `planos/ROADMAP.md`: 0002 console/render, 0003 assets Forge2D, 0004 UI minimalista, 0005 cadeias detalhadas, 0006 spike Forge3D.
- Remoto `origin` conectado ao GitHub (repositório estava vazio); `main` local pronta para o primeiro push.
- Projeto roda limpo em headless e com janela; único defeito observado é um **flake antigo** do teste de simulação.
- Forge2D gera byte a byte os assets atuais; Forge3D/BB é **só referência** e o tema é **medieval genérico** (PLANO-0006 concluído).

## Funcionando
- Estrutura de memória, planos, branches e prompts de abertura prontos para os 3 chats paralelos.
- Teste de simulação passa; jogo abre em 1280×720.

## Próximo passo (comece por aqui)
1. Humano abre os chats: **0002** e **0003** já; **0004** pode começar pelo spec; **0005** só depois do 0002.
2. Confirmar com o humano o modelo de campos/fila do **0005** antes de codar.
3. Revisar commits das frentes e manter a `main` integrada.

## Bloqueios / dúvidas para o humano
- Modelo de campos/fila do 0005 (auto-replantio, nº de campos, tempos).

## Arquivos quentes
- `planos/ROADMAP.md`, `planos/em-execucao/*`, `AGENTS.md`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
