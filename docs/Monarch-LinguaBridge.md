# Monarch LinguaBridge

## Visão geral

`monarch.lingua_bridge` é o subsistema de comunicação internacional e adaptação linguística do Monarch OS. Ele foi concebido com uma abordagem **Local-First**, integrada à HUD, a `monarch.audio` e a `monarch.inference`.

O módulo tem dois objetivos:

1. oferecer suporte operacional em tempo real em calls e comunicação escrita;
2. promover autonomia linguística gradual até que o usuário possa operar sem o assistente no dia a dia.

O suporte é mais seguro e eficaz em legendas, teleprompter e revisão escrita. Dublagem automática deve ser tratada como recurso opcional de emergência, não como dependência permanente.

## Capacidades

### Assistente de call ao vivo

- transcrição em tempo real de reuniões;
- legenda em português, inglês ou modo bilíngue;
- destaque de termos técnicos e expressões;
- identificação de perguntas dirigidas ao usuário;
- resumo rápido da pergunta;
- sugestões curtas ou tópicos para resposta;
- suporte pós-call em modo estudo ou ensaio;
- tradução incremental com resultados parciais e finais.

### Copiloto de escrita internacional

- revisão de mensagens do Slack e Teams;
- adaptação de pull requests, issues, comentários e e-mails;
- preservação de termos técnicos;
- ajustes de clareza e tom profissional;
- explicação breve do motivo das alterações;
- integração com fluxos de engenharia e comunicação assíncrona.

### Aclimatação e desmame

O usuário pode avançar manualmente pelos níveis ou permitir sugestões automáticas com base no uso e na confiança:

| Nível | Nome | Comportamento |
|---|---|---|
| 1 | Suporte ativo | Legenda traduzida contínua, sugestões completas e revisão detalhada |
| 2 | Apoio seletivo | Inglês principal, tradução de trechos densos e palavras-âncora |
| 3 | Rede de segurança | Apoio somente sob demanda ou após pausa/indecisão longa |
| 4 | Modo autônomo | Operação discreta, vocabulário novo e resumo pós-call opcional |
| 0 | Intérprete de emergência | Dublagem bidirecional completa em reuniões críticas |

O nível 0 não deve ser ativado por padrão.

### Memória de call

`lingua.call_memory` pode manter:

- termos recorrentes do projeto;
- siglas;
- nomes de serviços;
- expressões usadas pelo time;
- correções conhecidas de transcrição por sotaque;
- histórico mínimo necessário para evitar repetir dúvidas;
- resumo enxuto da reunião;
- três a cinco expressões úteis para prática posterior.

Dados sensíveis devem permanecer locais ou seguir a política de privacidade configurada.

## Arquitetura

```text
[ Áudio da call / microfone / texto assíncrono ]
                         |
                         v
      Orquestrador Linguístico
      monarch.lingua_bridge
                         |
          +--------------+--------------+
          |                             |
          v                             v
 Pipeline de call ao vivo    Pipeline de escrita
 STT, tradução, pergunta      clareza, tom,
 teleprompter, memória        vocabulário
          |                             |
          +--------------+--------------+
                         |
                         v
 Motor de aclimatação e desmame
```

O orquestrador decide o nível de assistência, a privacidade, o dispositivo de áudio e a rota de inferência adequada para cada solicitação.

## Estrutura proposta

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

- `lingua_core.kf`: orquestra call, escrita, níveis e voz;
- `live_call_copilot.kf`: legendas, perguntas e teleprompter;
- `writing_studio.kf`: revisão assíncrona;
- `gradual_weaning.kf`: níveis e redução de assistência;
- `call_memory.kf`: vocabulário, contexto e resumo;
- `voice_interpreter.kf`: pipeline bidirecional;
- `lingua_config.kf`: idioma, privacidade, dispositivos e latência.

## Configuração

O arquivo `configs/lingua.cfg` usa uma chave por linha no formato `nome=valor`. O exemplo atual é:

```ini
provider=llama.cpp
ggufPath=./models/Qwen2.5-3B-Instruct-Q4_K_M.gguf
modelName=linguabridge-qwen
apiKey=
baseUrl=http://127.0.0.1:8080
sourceLang=auto
targetLang=pt-BR
keepWarm=true
environment=development

callPrivacyMode=LOCAL_ONLY
voiceBridgeMode=DISABLED
physicalMicId=
virtualMicOutId=
virtualSpeakerInId=
physicalHeadsetId=
vadSilenceMs=400
ttlMs=2800
streamInterimCaptions=true
assistanceLevel=LEVEL_2_GUIDED_ANCHORS
captionMode=BILINGUAL_COMPACT
responseAidMode=TELEPROMPTER_HINTS
autoWeaningEnabled=true
accentAssistBoost=true
```

### Provider e modelo

| Chave | Finalidade | Valores e observações |
|---|---|---|
| `provider` | Runtime que fornece inferência. | O código do runtime atualmente contém tratamento para `llama.cpp` e `gpt4all`; outros providers exigem implementação antes de serem usados. |
| `ggufPath` | Caminho para o arquivo GGUF usado por providers compatíveis. | Exemplo: `./models/Qwen2.5-3B-Instruct-Q4_K_M.gguf`. |
| `modelName` | Nome ou identificador do modelo no runtime/API. | Exemplo: `linguabridge-qwen`. |
| `apiKey` | Credencial para providers que exigem autenticação. | Vazio para serviços locais sem autenticação. Trate como segredo e não o inclua em commits. |
| `baseUrl` | URL base do servidor de inferência. | Exemplo local: `http://127.0.0.1:8080`. |
| `keepWarm` | Indica se o modelo deve ser mantido carregado/aquecido quando o provider oferecer esse recurso. | Booleano: `true` ou `false`. |
| `environment` | Rótulo de ambiente/perfil da configuração. | Exemplo: `development`. No código atual, é armazenado como texto; não define sozinho o comportamento do provider. |

### Idiomas e assistência

| Chave | Finalidade | Valores e observações |
|---|---|---|
| `sourceLang` | Idioma de origem para reconhecimento/tradução. | Exemplo: `auto` para detecção automática ou uma locale como `pt-BR`/`en-US`. |
| `targetLang` | Idioma de destino. | Exemplo: `pt-BR`. |
| `assistanceLevel` | Nível de suporte e desmame. | `LEVEL_1_ACTIVE`, `LEVEL_2_GUIDED_ANCHORS`, `LEVEL_3_ON_DEMAND` ou `LEVEL_4_AUTONOMOUS`. |
| `captionMode` | Apresentação das legendas. | `EN_WITH_PT_TRANSLATION`, `BILINGUAL_COMPACT`, `EN_ONLY_WITH_GLOSSARY` ou `ON_DEMAND_ONLY`. |
| `responseAidMode` | Formato de ajuda para formular respostas. | `TELEPROMPTER_HINTS`, `TEXT_DRAFT_ONLY` ou `AUDIO_GUIDE_OPTIONAL`. |
| `autoWeaningEnabled` | Permite sugerir a redução gradual do apoio conforme a autonomia. | Booleano: `true` ou `false`. |
| `accentAssistBoost` | Permite elevar o apoio visual quando sotaque, ruído ou baixa confiança dificultarem a transcrição. | Booleano: `true` ou `false`. |
| `streamInterimCaptions` | Permite exibir legendas parciais antes da transcrição final. | Booleano: `true` ou `false`. |

### Privacidade, áudio e latência

| Chave | Finalidade | Valores e observações |
|---|---|---|
| `callPrivacyMode` | Define onde a inferência de call pode ocorrer. | `LOCAL_ONLY` mantém o processamento local; `HYBRID_WITH_CONSENT` permite fallback externo com consentimento. |
| `voiceBridgeMode` | Ativa o roteamento/dublagem de voz. | `DISABLED`, `OUTBOUND_ONLY`, `INBOUND_ONLY` ou `BIDIRECTIONAL_FULL`. Deixe `DISABLED` até configurar e testar os dispositivos. |
| `physicalMicId` | Identificador do microfone físico de captura. | Preencher com o ID fornecido pelo sistema/módulo de áudio. |
| `virtualMicOutId` | Identificador do microfone virtual que envia a voz traduzida à call. | Necessário para o uplink de voz. |
| `virtualSpeakerInId` | Identificador do alto-falante virtual que recebe o áudio da call para processamento. | Necessário para o downlink de voz. |
| `physicalHeadsetId` | Identificador do fone físico de reprodução. | Usado como destino do áudio traduzido no downlink. |
| `vadSilenceMs` | Duração de silêncio que o VAD espera para fechar um trecho de fala. | Exemplo: `400` ms; aumente se pausas mais longas estiverem cortando frases. |
| `ttlMs` | Tempo máximo para considerar um trecho traduzido atual e reproduzível. | Exemplo: `2800` ms. Trechos que excederem o TTL devem ser descartados, não reproduzidos fora de contexto. |

Os IDs de dispositivo dependem do sistema operacional e dos dispositivos instalados; deixe-os vazios até a enumeração/seleção de áudio estar implementada. O modo de voz não deve ser ativado sem verificar o roteamento, o uso de fones e o bypass de emergência.

### Estado de implementação das chaves

`LinguaConfig` declara e carrega/grava todas as chaves mostradas no exemplo. Isso garante que a configuração seja armazenada, mas não que cada módulo de runtime ou a interface já aplique o valor. Em particular, privacidade, roteamento de voz, dispositivos, latência, nível de assistência, legendas, ajuda de resposta, desmame e reforço por sotaque ainda precisam ser conectados aos respectivos consumidores para surtirem efeito.

`saveConfig()` regrava os valores gerenciados por `LinguaConfig`; comentários explicativos do arquivo podem não ser preservados.

## Roteamento de inferência

| Camada | Uso | Execução | Saída |
|---|---|---|---|
| Tier 0 | Cache e glossário de frases recorrentes | SQLite/memória local | Resposta imediata |
| Tier 1 | Legenda contínua e tradução simples | Modelo compacto ou quantizado local | Tradução rápida |
| Tier 2 | Teleprompter, reescrita técnica e ambiguidades | LLM local maior ou híbrido consentido | Resposta estruturada |

A ordem padrão é **Cache → modelo local leve → modelo maior/híbrido**.

O escalonamento para o Tier 2 deve ocorrer apenas para pedido explícito de resposta ou reescrita, confiança inferior a `0.75`, sotaque forte ou ambiguidade, ou truncamento por termos técnicos compostos.

## Streaming de áudio e texto

O pipeline não deve esperar uma frase completa antes de atualizar a interface:

1. `monarch.audio` envia frames PCM curtos;
2. o STT produz `transcript.interim`;
3. a tradução leve atualiza a legenda;
4. o VAD confirma a pausa ou o teto da janela;
5. o STT produz `transcript.final`;
6. a HUD recebe legenda, termos e possível card de resposta;
7. o TTS inicia um fluxo de áudio somente para modos que realmente exigem voz.

Valores iniciais recomendados:

- frames PCM: 100–200 ms;
- janela STT: 300–500 ms;
- silêncio de VAD: 400 ms;
- silêncio adaptativo: 450–600 ms para ritmo mais lento;
- janela máxima contínua: 2,5 s;
- TTL de tradução/TTS: 2,8–3 s.

## Tratamento de sotaques

O sistema precisa lidar separadamente com erros de transcrição e ambiguidade semântica:

- injetar termos do projeto no STT;
- registrar correções recorrentes por participante ou perfil;
- ajustar o silêncio do VAD conforme a cadência;
- mostrar texto original e tradução quando a confiança estiver baixa;
- normalizar construções literais antes da tradução;
- usar `accent_hint` e `confidence` para aumentar o apoio visual;
- preferir voz neutra e clara a clonagem agressiva.

Exemplo de metadados finais:

```json
{
  "event": "transcript.final",
  "session_id": "call-2026-12-06-01",
  "direction": "DOWNLINK",
  "chunk_id": "chk_0108",
  "source_lang": "en",
  "accent_hint": "en-IN",
  "confidence": 0.68,
  "text": "Can we revert the deploy if latency spikes after rollout?",
  "glossary_matches": ["deploy", "latency", "rollout"],
  "timestamp_ms": 1796600000450
}
```

## Voice interpreter

### Fala traduzida com voz do usuário (planejada)

O fluxo desejado para o **uplink** é permitir que o usuário fale normalmente e que a call receba a tradução no idioma selecionado, sintetizada com características da voz de referência autorizada pelo próprio usuário:

```text
Microfone físico
  -> STT no idioma de origem
  -> tradução para targetLang
  -> TTS cross-lingual condicionado por referências de voz
  -> microfone virtual
  -> participantes da call
```

#### Modelo candidato

Para o protótipo em português/inglês, o candidato recomendado passa a ser **Qwen3-TTS-12Hz-0.6B-Base**. A família Qwen3-TTS documenta clonagem rápida com referência de 3 segundos, suporte a português e inglês, preservação de informação acústica e geração streaming. A equipe publica latência de síntese de até 97 ms; esse número é uma medição do modelo em condições específicas, não uma garantia da latência total do LinguaBridge.

- [Repositório oficial Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS): tabela de modelos, streaming e instruções.
- [Model card Qwen3-TTS-12Hz-0.6B-Base](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-0.6B-Base): clonagem por referência curta e idiomas suportados.
- O repositório declara licença **Apache-2.0**. Antes de distribuir, verificar também os termos específicos dos pesos, tokenizer e dependências.

O candidato atende melhor ao perfil pedido: clonagem rápida, geração streaming e recursos de controle de características vocais na família do modelo. Ainda assim, isso não garante que o modo Base preserve perfeitamente o timbre, a emoção ou o sotaque ao falar outro idioma. A decisão final depende de avaliação auditiva em hardware-alvo.

O modo Base usa uma referência de áudio e sua transcrição (`ref_text`) para criar o prompt de voz. Reutilizar o prompt/condicionamento do mesmo perfil entre chunks da sessão ajuda a evitar mudanças de timbre entre pedaços. O fluxo precisa manter sequência, idioma e ordem dos chunks, aplicar buffer/jitter controlado e descartar saída atrasada. Streaming do TTS não significa sincronização temporal perfeita com a fala original; a tradução pode mudar a duração e o ritmo da frase. O objetivo aqui é manter a identidade vocal consistente, não reproduzir cada inflexão ou a duração exata da fala de entrada.

O modelo de linguagem usado para entender ou traduzir texto e o modelo TTS são componentes diferentes: `provider`/`modelName` configuram o runtime de LLM; não devem ser reutilizados como configuração do sintetizador de voz.

Como alternativa para comparar qualidade e operação streaming, avaliar **Fun-CosyVoice 3.0**. A documentação oficial informa similaridade de speaker, prosódia natural, clonagem cross-lingual e streaming texto-entrada/áudio-saída, mas não lista português entre seus nove idiomas; por isso, Qwen3-TTS é o candidato mais adequado ao par português/inglês.

- [Repositório oficial CosyVoice](https://github.com/FunAudioLLM/CosyVoice)

#### Referências de voz e privacidade

- Usar apenas gravações da própria pessoa ou de alguém que tenha dado autorização explícita para criar e usar a voz sintética.
- Começar com poucas amostras curtas, limpas e com fala natural; evitar música, outras vozes, eco e dados privados no conteúdo gravado. Mais amostras podem ajudar a consistência, mas não garantem qualidade.
- Armazenar referências e embeddings de voz localmente por padrão, fora do repositório; oferecer exclusão do perfil e das amostras.
- Não habilitar clonagem nem enviar referências a serviços externos por padrão. Qualquer processamento remoto exige consentimento explícito e indicação do destino dos dados.
- Manter uma voz sintética padrão como alternativa e um controle para interromper a reprodução/voltar ao áudio original.
- Tratar voz clonada como saída gerada por IA; não usá-la para se passar pela pessoa sem sua autorização.

#### Configuração proposta (ainda não implementada)

O TTS deve ter configuração própria, separada do provider de LLM. Exemplo conceitual:

```ini
ttsProvider=qwen3-tts-12hz-0.6b-base
voiceProfileMode=REFERENCE_AUDIO
voiceReferencePath=<caminho-local-para-amostras-autorizadas>
voiceReferenceTextPath=<caminho-local-para-transcricao-da-amostra>
voiceCloningEnabled=false
ttsStreamingEnabled=true
```

Para o candidato escolhido, `ttsProvider` identifica `qwen3-tts` e `ttsModel` identifica `Qwen/Qwen3-TTS-12Hz-0.6B-Base`. Essas chaves já são declaradas por `LinguaConfig` e incluídas nos scripts de configuração; isso ainda não integra o modelo ao fluxo de inferência. `voiceCloningEnabled` permanece `false` por padrão. `targetLang` deve definir o idioma de síntese; o perfil de voz de referência deve ser aplicado ao texto já traduzido. Só habilitar a ponte após validar similaridade de voz, prosódia, latência de ponta a ponta, consentimento e encaminhamento para o microfone virtual.

### Roteamento bidirecional

```text
Uplink:
Microfone físico -> capture STT -> tradução -> TTS -> microfone virtual -> app da call

Downlink:
App da call -> alto-falante virtual -> capture STT -> tradução -> fone físico
```

Os aplicativos de call devem usar:

- o microfone virtual como entrada;
- o alto-falante virtual como saída;
- fones fechados para impedir vazamento acústico;
- bypass direto como retorno imediato em caso de falha.

### Estados

Cada direção possui uma máquina de estados independente:

```text
IDLE
  -> CAPTURING_SPEECH
  -> PROCESSING_CHUNK
  -> PLAYING_TRANSLATED
  -> IDLE

PLAYING_TRANSLATED
  -> BARGE_IN_ABORT
  -> IDLE
```

Regras principais:

- descartar chunks cuja tradução ultrapasse o TTL;
- interromper playback imediatamente em fala sobreposta;
- limpar a fila de chunks descartados;
- manter uplink e downlink independentes;
- oferecer um atalho para alternar entre tradução completa e áudio direto.

## Contratos de eventos

### áudio recebido

```json
{
  "event": "audio.speech_chunk.ready",
  "session_id": "call-2026-11-22-01",
  "direction": "UPLINK",
  "chunk_id": "chk_0042",
  "device_id": "physical_mic_id",
  "detected_lang": "pt-BR",
  "target_lang": "en-US",
  "privacy_mode": "LOCAL_ONLY",
  "audio_pcm_ref": "shm://monarch_audio/uplink_0042.pcm",
  "timestamp_ms": 1795386090123
}
```

### solicitação de tradução

```json
{
  "event": "inference.s2s_translate.request",
  "session_id": "call-2026-11-22-01",
  "direction": "UPLINK",
  "chunk_id": "chk_0042",
  "source_lang": "pt-BR",
  "target_lang": "en-US",
  "glossary_terms": ["Monarch OS", "pipeline", "latency", "deploy"],
  "audio_input_ref": "shm://monarch_audio/uplink_0042.pcm",
  "synthesize_speech": true,
  "voice_profile": "neutral_clear_en"
}
```

### início do TTS

```json
{
  "event": "audio.tts_stream.start",
  "session_id": "call-2026-11-22-01",
  "direction": "UPLINK",
  "chunk_id": "chk_0042",
  "target_device_id": "virtual_mic_out_id",
  "transcript_source": "A gente ajustou o cache de inferência para reduzir a latência.",
  "translated_text": "We tuned the inference cache to reduce latency.",
  "audio_stream_ref": "shm://monarch_audio/tts_out_0042.pcm"
}
```

### cancelamento por barge-in

```json
{
  "event": "audio.barge_in.cancel",
  "session_id": "call-2026-11-22-01",
  "direction": "DOWNLINK",
  "reason": "REMOTE_SPEAKER_INTERRUPTED",
  "discard_queued_chunks": true
}
```

### eventos de streaming

- `audio.frame.stream`;
- `transcript.interim`;
- `transcript.final`;
- `hud.assist.update`;
- `audio.tts_stream.chunk`;
- `audio.barge_in.cancel`.

## Uso diário recomendado

### Daily ou reunião técnica

1. iniciar em nível 2;
2. ouvir o inglês original;
3. usar legenda compacta;
4. revisar palavras-âncora em vez de ler frases completas;
5. responder com palavras próprias;
6. registrar somente vocabulário novo relevante.

### Escrita assíncrona

1. enviar um rascunho breve;
2. receber texto técnico natural;
3. revisar os ajustes mais importantes;
4. reutilizar padrões aprendidos.

### Pós-call

1. consolidar o resumo uma única vez;
2. listar decisões e pendências;
3. selecionar três a cinco expressões úteis;
4. sugerir avanço de nível somente com evidências de uso e confiança.

## Custos e desempenho

- reutilizar cache para frases comuns;
- usar transcrição e tradução leves por padrão;
- evitar chamadas externas para legendas simples;
- gerar resumos uma vez no fim da reunião;
- executar o Tier 2 apenas nas condições explicitadas;
- reduzir assistência em níveis 3 e 4;
- cancelar resultados atrasados ou inválidos;
- manter baixo consumo de CPU/GPU no uso contínuo.

## Limitações e riscos

- latência acumulada pode causar sobreposição em turnos rápidos;
- dublagem automática pode reduzir a prática auditiva e oral;
- eco pode ocorrer sem isolamento correto dos dispositivos;
- sotaques podem reduzir a precisão do STT;
- tradução em streaming pode sofrer correções enquanto as palavras mudam;
- APIs externas podem introduzir risco de privacidade;
- uma fila atrasada pode gerar reprodução fora de contexto.

Mitigação recomendada:

- preferir HUD e teleprompter a TTS durante reuniões;
- usar TTS apenas em estudo, ensaio ou emergência;
- manter TTL curto;
- implementar barge-in;
- usar `LOCAL_ONLY` por padrão;
- exigir consentimento para fallback híbrido;
- evitar ativar o nível 0 automaticamente.
