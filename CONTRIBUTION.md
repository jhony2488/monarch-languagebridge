# Guia de contribuição

Este guia descreve o fluxo esperado para contribuir com o Monarch LinguaBridge. O objetivo é manter mudanças pequenas, verificáveis e coerentes com a linguagem Kof e com a arquitetura Local-First do projeto.

## Princípios do projeto

- **Local-First e privacidade:** não enviar áudio, texto, credenciais ou dados de usuário a serviços externos sem uma decisão explícita de produto e consentimento apropriado.
- **Mudanças pequenas:** resolver o problema pedido sem incluir refatorações ou arquivos sem relação.
- **Código e documentação juntos:** atualizar documentação e [status de implementação](./docs/STATUS-IMPLEMENTACAO.md) quando a mudança alterar comportamento, configuração ou o estado de uma feature.
- **Comportamento verificável:** explicar como a mudança foi validada. Não declarar como funcional uma capacidade que só está descrita ou configurável.
- **Falhas explícitas:** não ocultar erros nem retornar sucesso quando uma operação falhar.

## Filosofia de Kof neste repositório

- Use Kof para o código da aplicação e mantenha os arquivos de app em `src/`, conforme `kof.toml`.
- Mantenha o `package` coerente com o caminho relativo à raiz de fontes. Por exemplo, `src/lingua_bridge/runtime/` usa `package lingua_bridge.runtime`.
- Preserve os tipos explícitos e os padrões de sintaxe já usados no projeto; não introduza construções de outra linguagem sem confirmar que o Kof as suporta.
- Mantenha um único `main()` por módulo executável. Coloque funções auxiliares em arquivos sem `main()` e deixe o ponto de entrada coordenar a execução.
- Prefira bibliotecas/recursos Kof e Java interop restrito a adaptadores quando necessário. Isole dependências de plataforma, como `cmd.exe`, para não espalhá-las pelo domínio.
- Execute `kof check` no alvo apropriado após mudanças Kof. Acrescente testes de comportamento para a lógica nova ou corrigida; uma compilação bem-sucedida, sozinha, não prova o comportamento.

## Branches

Crie uma branch a partir da branch-base definida para a tarefa. Use um prefixo e um nome curto em kebab-case:

```text
feat/<resumo>
fix/<resumo>
docs/<resumo>
refactor/<resumo>
test/<resumo>
chore/<resumo>
```

Exemplos:

- `feat/live-caption-pipeline`
- `fix/config-load-path`
- `docs/implementation-status`

Evite nomes genéricos como `update`, `changes` ou `branch1`.

## Commits

Use mensagens no formato Conventional Commits:

```text
<tipo>: <resumo curto no imperativo>
```

Tipos comuns:

- `feat`: adiciona capacidade;
- `fix`: corrige comportamento;
- `docs`: altera documentação;
- `refactor`: reorganiza código sem mudar comportamento;
- `test`: adiciona ou corrige testes;
- `build`: altera compilação ou dependências;
- `chore`: manutenção sem mudança funcional.

Exemplos:

```text
feat: add caption mode configuration
fix: preserve config values when loading
docs: describe local runtime limitations
test: cover invalid latency settings
```

Cada commit deve representar uma unidade coerente. Não inclua arquivos gerados, modelos GGUF, credenciais, tokens ou dados privados. Nunca grave segredos no histórico Git.

## Pull requests

O PR deve permitir que alguém entenda o motivo da mudança, o que foi alterado e como revisar o resultado. Inclua:

1. **Contexto e objetivo:** problema ou necessidade atendida.
2. **O que mudou:** componentes e arquivos relevantes, com comportamento antes/depois quando aplicável.
3. **Como validar:** comandos executados e resultado; liste testes não executados e o motivo.
4. **Documentação:** documentos atualizados ou justificativa para não serem necessários.
5. **Configuração e compatibilidade:** novas chaves, mudanças de defaults, migrações ou requisitos de ambiente.
6. **Limitações e riscos:** o que ainda não está coberto, especialmente privacidade, áudio, providers e dependências de plataforma.
7. **Evidências visuais:** screenshots ou gravação quando houver mudança de interface.

Modelo sugerido:

```markdown
## Objetivo
<!-- Qual problema este PR resolve? -->

## Mudanças
- 

## Validação
- [ ] `kof check ...` — resultado:
- [ ] Testes — resultado:

## Documentação e configuração
- 

## Limitações / riscos
- 
```

Não marque como concluída uma feature somente porque suas opções foram adicionadas ao `lingua.cfg`. Atualize [STATUS-IMPLEMENTACAO.md](./docs/STATUS-IMPLEMENTACAO.md) apenas quando houver código e evidência compatíveis com o novo estado.

## Antes de solicitar revisão

- Verifique `git diff` e confirme que não incluiu alterações alheias à tarefa.
- Execute o menor conjunto relevante de checks e testes.
- Confirme que não há segredos, arquivos temporários ou modelos grandes no diff.
- Garanta que nomes, exemplos e comportamento descritos no PR correspondam ao código.
