<p align="center">
  <img src="public/images/logo-full.svg" alt="Logo do Monarch LinguaBridge" width="700">
</p>

# Monarch LinguaBridge

O **Monarch LinguaBridge** é a especificação funcional e técnica do subsistema `monarch.lingua_bridge` do futuro Monarch OS. Ele combina legenda ao vivo, assistência de resposta, revisão de escrita técnica e desmame gradual da dependência linguística.

## Objetivos

- acompanhar calls internacionais em português e inglês;
- transcrever e traduzir áudio em tempo real;
- sugerir respostas curtas sem substituir a voz do usuário;
- futuramente, sintetizar a fala traduzida no idioma da call usando uma voz de referência autorizada pelo usuário;
- revisar Slack, Teams, PRs, issues e e-mails em inglês técnico;
- reduzir progressivamente o apoio até o nível autônomo;
- preservar privacidade e operação Local-First.

## Documentação

- [Especificação completa do Monarch LinguaBridge](./docs/Monarch-LinguaBridge.md)
- [Status de implementação](./docs/STATUS-IMPLEMENTACAO.md)
- [Arquivo de configuração atual](./configs/lingua.cfg)
- [Como contribuir](./CONTRIBUTION.md)

A especificação documenta as chaves do `lingua.cfg`, seus valores esperados e quais ainda não estão conectadas à implementação, além de cobrir arquitetura, níveis de assistência, roteamento de áudio, eventos, streaming, sotaques, custos e privacidade.

> **Voz traduzida é planejada, não implementada.** Para um protótipo português/inglês, a especificação recomenda avaliar **Qwen3-TTS-12Hz-0.6B-Base**: clonagem de voz a partir de referência curta, suporte a português/inglês e geração streaming. A latência publicada é do modelo, não uma garantia do fluxo completo. Consulte os critérios e ressalvas na [especificação](./docs/Monarch-LinguaBridge.md#fala-traduzida-com-voz-do-usuário-planejada).

## Preparar configuração e modelos

Execute o script a partir da raiz do repositório:

```bash
kof run scripts/setup_all.kf "development"
```

O argumento `development` é passado ao gerador de configuração e gravado como `environment=development` em `configs/lingua.cfg`. No runtime, o ambiente seleciona os caminhos de configuração e modelos apropriados. Em `development`, os caminhos relativos dos modelos são resolvidos a partir da raiz do projeto, não do diretório atual. Se a aplicação ou o script for iniciado fora dessa raiz, defina `LINGUABRIDGE_PROJECT_ROOT` com o caminho absoluto do repositório.

O script gera novamente `configs/lingua.cfg` e inicia o download dos modelos. **Ele sobrescreve a configuração existente**, portanto faça uma cópia antes de executar se quiser preservar suas alterações. Os downloads exigem conexão com a internet e podem levar tempo devido ao tamanho dos modelos.

## Componentes principais

```text
src/lingua_bridge/
├── lingua_core.kf
├── live_call_copilot.kf
├── writing_studio.kf
├── gradual_weaning.kf
├── call_memory.kf
├── voice_interpreter.kf
└── lingua_config.kf
```

## Modos de assistência

| Nível | Uso |
|---|---|
| 0 | Intérprete de emergência bidirecional |
| 1 | Suporte ativo contínuo |
| 2 | Apoio seletivo e palavras-âncora |
| 3 | Assistência somente sob demanda |
| 4 | Observação discreta e resumo pós-call |

## Princípios

- Local-First por padrão;
- streaming parcial seguido de confirmação final;
- cache antes de modelo;
- modelo leve antes de modelo maior;
- legenda e teleprompter antes de dublagem;
- barge-in e TTL obrigatórios em voz;
- desmame gradual de acordo com autonomia real;