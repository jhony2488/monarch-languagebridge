# Status de implementação

**Atualizado em:** 30/12/2026

Este checklist acompanha o progresso do código em relação à visão funcional descrita em [Monarch-LinguaBridge.md](./Monarch-LinguaBridge.md). Marque uma caixa somente quando houver implementação e evidência compatíveis. Uma opção existir no arquivo de configuração não significa que a feature esteja aplicada.

## Legenda

- `[x]` concluído e presente no código;
- `[ ]` ainda por fazer;
- itens parcialmente concluídos são divididos em passos menores para que o progresso possa ser marcado.

## Fundação e configuração

- [x] Manifesto Kof define o projeto e a raiz de fontes `src`.
- [x] Existe um ponto de entrada em `src/main.kf`.
- [ ] Fazer o ponto de entrada inicializar o LinguaBridge em vez de apenas imprimir uma mensagem.
- [x] Script gera `configs/lingua.cfg` com as opções iniciais e comentários de valores possíveis.
- [ ] Fazer o gerador preservar configuração existente ou pedir confirmação antes de sobrescrevê-la.
- [ ] Validar valores e intervalos das configurações antes de salvá-las.
- [ ] Usar o diretório de configuração calculado pelo sistema operacional; hoje o caminho efetivo ainda é relativo ao projeto.
- [ ] Remover dependência de `cmd.exe` da leitura e gravação da configuração.
- [ ] Conectar os valores carregados aos módulos que devem consumi-los.

## Preparação do modelo

- [x] Criar a pasta `models/` quando necessário.
- [x] Baixar o modelo para um arquivo temporário e movê-lo para o nome final após a cópia.
- [x] Ignorar o download quando o arquivo final já existe e ultrapassa o tamanho mínimo configurado no script.
- [ ] Validar o arquivo por checksum ou mecanismo equivalente.
- [ ] Tratar falhas de rede, download incompleto, retry e retomada.
- [ ] Adicionar teste automatizado do fluxo sem exigir baixar o modelo real.

## Runtime de modelos locais

- [x] Detectar instalações/endpoints de runtimes locais conhecidos.
- [x] Verificar disponibilidade de endpoints para providers suportados pelo gerenciador.
- [x] Iniciar ou conectar a servidores locais em caminhos implementados.
- [x] Implementar tentativas de warm-up para protocolos compatíveis.
- [x] Implementar encerramento do processo iniciado pelo gerenciador.
- [ ] Padronizar uma interface de inferência que envie prompts e devolva respostas ao chamador.
- [ ] Tratar erros e respostas HTTP sem reduzir todos os resultados a status genérico.
- [ ] Cobrir inicialização, warm-up, falhas e encerramento com testes de comportamento.
- [ ] Isolar as dependências Windows (`cmd.exe`, `where.exe`, `curl.exe`) para permitir suporte multiplataforma.

## Runtime em nuvem

- [ ] Implementar envio de inferência a um provider externo.
- [ ] Implementar autenticação e tratamento seguro de credenciais.
- [ ] Aplicar política de fallback e consentimento antes de enviar dados externos.
- [ ] Testar erros de autenticação, rede, limite e resposta inválida.

## Núcleo e funcionalidades de produto

- [ ] Implementar orquestração em `LinguaCore`.
- [ ] Implementar entrada de áudio e transcrição STT.
- [ ] Implementar tradução incremental e distinguir resultados parciais/finais.
- [ ] Exibir legendas nos modos configurados.
- [ ] Detectar perguntas e gerar ajuda curta para respostas/teleprompter.
- [ ] Implementar revisão de escrita técnica.
- [ ] Implementar níveis de assistência e lógica de desmame gradual.
- [ ] Implementar memória local de call, glossário e recuperação de termos.
- [ ] Aplicar `callPrivacyMode` ao roteamento de inferência.
- [ ] Implementar seleção e captura de dispositivos de áudio.
- [x] Declarar a configuração do TTS separada do provider de LLM, mantendo clonagem desativada por padrão.
- [x] Fazer `setup_models.kf` baixar o checkpoint Qwen3-TTS e seu tokenizer para uma pasta dedicada com revisão fixada.
- [ ] Prototipar Qwen3-TTS-12Hz-0.6B-Base para clonagem cross-lingual em português/inglês com referência curta.
- [ ] Verificar licenças de pesos, tokenizer e dependências Qwen3-TTS para o uso e distribuição pretendidos.
- [ ] Medir similaridade de timbre, consistência entre chunks, prosódia, sotaque e latência no hardware-alvo.
- [ ] Confirmar que o caminho de voice cloning funciona em streaming; a latência divulgada pelo modelo não é garantia end-to-end.
- [ ] Implementar cadastro consentido, armazenamento local e exclusão das amostras/perfil de voz.
- [ ] Sintetizar o texto traduzido em `targetLang` com o perfil de voz autorizado.
- [ ] Integrar TTS ao microfone virtual com barge-in, TTL de reprodução e bypass seguro.
- [ ] Adicionar uma voz sintética padrão como fallback e permitir desativar clonagem.
- [ ] Adicionar testes de integração para os fluxos de produto.

## Testes e validação

- [x] `kof check src --target jvm` executado em 30/12/2026 sem erros reportados.
- [ ] Substituir a asserção de igualdade trivial do teste local por testes do comportamento do runtime.
- [ ] Implementar testes para o runtime em nuvem.
- [ ] Definir um comando de validação automatizada que cubra os módulos relevantes.
- [ ] Validar os fluxos ponta a ponta sem depender de serviços ou dados reais não controlados.

## Marcos sugeridos

- [ ] **Fundação executável:** inicialização do núcleo, configuração segura e validada, caminhos portáveis.
- [ ] **Contrato de inferência:** interface comum e uma requisição/resposta real contra um runtime local suportado.
- [ ] **Call em texto:** idioma, tradução e legendas parciais/finais sem ponte de voz.
- [ ] **Assistência e escrita:** teleprompter, revisão de texto e níveis manuais.
- [ ] **Privacidade, memória e voz:** consentimento, persistência, dispositivos e barge-in, com testes ponta a ponta antes de habilitar voz.

Ao concluir um item, marque `[x]`, atualize a data e inclua no PR a evidência correspondente (código, teste ou comando executado).
