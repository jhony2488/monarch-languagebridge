# Status de implementação

**Atualizado em:** 01/01/2027

Este checklist acompanha o progresso do código em relação à visão funcional descrita em [Monarch-LinguaBridge.md](./Monarch-LinguaBridge.md). Marque uma caixa somente quando houver implementação e evidência compatíveis. Uma opção existir no arquivo de configuração não significa que a feature esteja aplicada.

## Legenda

- `[x]` concluído e presente no código;
- `[ ]` ainda por fazer;
- itens parcialmente concluídos são divididos em passos menores para que o progresso possa ser marcado.

## Fundação e configuração

- [x] Manifesto Kof define o projeto e a raiz de fontes `src`.
- [x] Existe um ponto de entrada em `src/main.kf`.
- [x] Fazer o ponto de entrada inicializar o LinguaBridge em vez de apenas imprimir uma mensagem.
- [x] Script gera `configs/lingua.cfg` com as opções iniciais e comentários de valores possíveis.
- [x] Fazer o gerador preservar configuração existente e/ou pedir confirmação antes de sobrescrevê-la.
- [x] Validar valores e intervalos das configurações antes de salvá-las.
- [x] Resolver os diretórios de configuração e modelos por ambiente: raiz do projeto em `development` e diretórios do usuário em `production`.
- [x] Localizar a raiz do projeto automaticamente, procurando `kof.toml` ou `.git` no diretório atual e nos diretórios ancestrais.
- [x] Permitir sobrescrever a detecção da raiz com a variável de ambiente `LINGUABRIDGE_PROJECT_ROOT`; se definida, ela deve apontar para a raiz do repositório.
- [x] Gravar caminhos absolutos dos modelos na configuração de `development`, evitando dependência do diretório atual ao iniciar o app.
- [x] Remover dependência de `cmd.exe` da leitura e gravação da configuração.
- [ ] Conectar os valores carregados aos módulos que devem consumi-los.

> `System.getenv("LINGUABRIDGE_PROJECT_ROOT")` lê uma variável de ambiente do sistema; não é uma chave de `lingua.cfg`. Normalmente a detecção automática basta. Se o app ou um script for iniciado fora do repositório, defina-a com o caminho absoluto da raiz, por exemplo no PowerShell: `$env:LINGUABRIDGE_PROJECT_ROOT = "C:\caminho\para\monarch-linguabridge"`.

## Preparação do modelo

- [x] Criar a pasta `models/` quando necessário.
- [x] Baixar o modelo para um arquivo temporário e movê-lo para o nome final após a cópia.
- [x] Ignorar o download quando o arquivo final já existe e ultrapassa o tamanho mínimo configurado no script.
- [x] Baixar `multilingual-e5-small` em GGUF Q8_0, `Qwen3-TTS-12Hz-0.6B-Base` e `Qwen2.5-3B-Instruct-Q4_K_M` usando Java/Kof, revisões fixadas e conferência de tamanho/checksum.
- [x] Usar `models/` na raiz do projeto em `development` e o diretório de dados do usuário apropriado ao sistema operacional em `production`.
- [x] Validar o arquivo por checksum ou mecanismo equivalente.
- [x] Repetir tentativas de download quando as verificações de integridade/tamanho falham.
- [ ] Retomar downloads interrompidos a partir dos bytes já baixados, sem reiniciar o arquivo.

## Fronteira de dependências e runtime local

Regra do projeto: o código Kof usa somente recursos nativos do Kof e da biblioteca padrão Java; não adiciona bibliotecas de terceiros. Pesos de modelos são arquivos de dados, não dependências de código. A inferência desses pesos deve ocorrer em um runtime local separado, acessado pela aplicação por uma API local.

- [ ] Definir um contrato HTTP local para enviar entrada e receber resultados dos serviços externos de inferência; usar APIs HTTP padrão do Java no cliente Kof.
- [ ] Definir configuração/endpoints independentes para LLM, embeddings e TTS, incluindo validação de disponibilidade e mensagens de erro.
- [ ] Executar embeddings por um runtime local externo compatível com GGUF (por exemplo, CrispEmbed ou uma versão do Ollama cuja compatibilidade com este modelo tenha sido validada); não carregar os pesos GGUF dentro do Kof.
- [ ] Executar Qwen3-TTS por um runtime/serviço local externo que suporte o modelo e seu streaming; não presumir compatibilidade com Ollama nem carregar os pesos dentro do Kof.
- [ ] Documentar instalação, inicialização, versão, API e ciclo de vida dos runtimes externos sem incorporá-los como dependências do projeto.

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
- [x] Fazer `setup_models.kf` baixar os pesos do Qwen3-TTS e do tokenizer para uma pasta dedicada com revisão fixada; esses arquivos são destinados a um runtime externo, não são executados pelo Kof.
- [ ] Prototipar Qwen3-TTS-12Hz-0.6B-Base para clonagem cross-lingual em português/inglês com referência curta.
- [ ] Validar um runtime local externo que aceite Qwen3-TTS-12Hz-0.6B-Base e forneça uma API utilizável pela aplicação.
- [ ] Verificar licenças de pesos, tokenizer e dependências Qwen3-TTS para o uso e distribuição pretendidos.
- [ ] Medir similaridade de timbre, consistência entre chunks, prosódia, sotaque e latência no hardware-alvo.
- [ ] Confirmar que o caminho de voice cloning funciona em streaming; a latência divulgada pelo modelo não é garantia end-to-end.
- [ ] Implementar cadastro consentido, armazenamento local e exclusão das amostras/perfil de voz.
- [ ] Sintetizar o texto traduzido em `targetLang` com o perfil de voz autorizado.
- [ ] Integrar TTS ao microfone virtual com barge-in, TTL de reprodução e bypass seguro.
- [ ] Adicionar uma voz sintética padrão como fallback e permitir desativar clonagem.
- [ ] Adicionar testes de integração para os fluxos de produto.

## Persistência, exportação e busca vetorial

### Configuração `lingua.cfg`

- [ ] Exportar a configuração para um destino escolhido pelo usuário, preservando as chaves suportadas.
- [ ] Importar uma configuração com validação de chaves, tipos, valores e versão do formato.
- [ ] Criar backup da configuração atual antes de importar e substituir o arquivo de forma segura.
- [ ] Definir como `apiKey` e outros segredos são protegidos: omitir por padrão ou exigir exportação protegida; nunca incluir segredos silenciosamente em backups.
- [ ] Testar importação/exportação de valores vazios, caminhos com espaços, caracteres especiais e chaves desconhecidas.

### Banco SQLite

- [x] Definir o esquema local para histórico de calls, vocabulário, correções e metadados; manter configurações/preferências no `lingua.cfg` e não persistir áudio bruto de calls por padrão.
- [ ] Confirmar em execução se `kof.db` disponibiliza o driver SQLite/JDBC necessário sem adicionar dependência externa.
- [x] Implementar `DatabaseConfig` e `DatabaseService` para conexão, fechamento e coordenação da migração.
- [ ] Resolver o caminho do arquivo SQLite de `development` com base na raiz do projeto; atualmente `./configs/lingua.sqlite` ainda depende do diretório de trabalho.
- [x] Implementar o controle da migração versão 1: criar `schema_migrations`, ignorar versão já aplicada, executar comandos delimitados por `-- @statement` em transação e registrar a versão somente após sucesso.
- [ ] Integrar `DatabaseService` à inicialização da aplicação e interromper o startup se a migração falhar; atualmente `main.kf` ainda não inicia o serviço.
- [ ] Validar o fluxo com o driver SQLite real, incluindo primeira execução, execução repetida e rollback após falha.
- [ ] Corrigir os tipos `Callback<...>` usados pelos métodos assíncronos de `DatabaseConfig`; a checagem isolada do arquivo ainda acusa tipos não definidos.
- [ ] Exportar e importar um backup consistente do banco, incluindo versão do esquema e validação antes de substituir dados.
- [ ] Proteger dados pessoais no banco e nos backups; documentar retenção, exclusão e restauração.
- [ ] Testar backup/restore com operações concorrentes e bancos de versões anteriores.

### Busca semântica com vetores

- [ ] Usar o modelo `multilingual-e5-small` por um serviço local externo compatível com GGUF; o Kof envia texto pela API local e recebe vetores, sem carregar o modelo nem instalar bibliotecas de inferência.
- [ ] Confirmar que o runtime escolhido preserva o contrato do modelo, inclusive os prefixos `query:` e `passage:`, e suporta português e inglês.
- [ ] Armazenar e comparar vetores somente com recursos permitidos pela implementação de persistência escolhida; não adicionar extensão SQLite vetorial ou driver JDBC sem aprovação explícita.
- [ ] Medir tamanho, latência, memória e qualidade da recuperação em dados representativos antes de escolher o modelo.
- [ ] Versionar o modelo e a dimensão dos embeddings no banco; reconstruir embeddings quando modelo, normalização ou dimensão mudarem.
- [ ] Testar busca semântica, filtragem por usuário/call, exclusão de registros e reindexação.

## Testes e validação

- [x] `kof check` passou para `src/main.kf`, `src/lingua_bridge/lingua_config.kf`, `scripts/setup_config_file.kf` e `scripts/setup_models.kf` em 01/01/2027.
- [ ] Validar `scripts/setup_all.kf` de ponta a ponta; a checagem isolada ainda não resolve `setup_config_file` e `setup_models`.
- [ ] Validar a checagem do pacote de banco em conjunto; além dos tipos `Callback` pendentes, a checagem isolada de `database_service.kf` não resolve `DatabaseConfig`.
- [ ] Substituir a asserção de igualdade trivial do teste local por testes do comportamento do runtime.
- [ ] Implementar testes para o runtime em nuvem.
- [ ] Definir um comando de validação automatizada que cubra os módulos relevantes.
- [ ] Validar os fluxos ponta a ponta sem depender de serviços ou dados reais não controlados.

## Interface e temas

- [ ] Projetar a tela de call internacional com idiomas, estado de conexão/captura e legenda original/traduzida, distinguindo resultados parciais e finais.
- [ ] Adicionar controles visíveis para iniciar/encerrar a call, escolher idiomas e dispositivos de áudio e acompanhar o estado da captura.
- [ ] Exibir sugestões curtas de resposta como texto opcional editável, que o usuário possa copiar ou descartar; nunca falar automaticamente em nome do usuário.
- [ ] Projetar o fluxo de revisão de escrita técnica para Slack, Teams, PRs, issues e e-mails, mostrando texto original, sugestão e explicação antes de o usuário copiar ou aplicar.
- [ ] Exibir o nível de assistência ativo e permitir alterá-lo manualmente, sem forçar o desmame.
- [ ] Informar claramente quando o processamento é local ou externo e solicitar consentimento explícito antes de enviar conteúdo a um provider externo.
- [ ] Quando a síntese de voz traduzida for implementada, oferecer controles para consentir, selecionar/remover a referência de voz e iniciar/interromper a reprodução; não habilitar clonagem por padrão.
- [ ] Criar versões clara e escura do design da interface, mantendo componentes e hierarquia visual consistentes entre os temas.
- [ ] Permitir que o usuário alterne entre os temas pela interface.
- [ ] Persistir a preferência escolhida e restaurá-la ao iniciar a aplicação.
- [ ] Verificar legibilidade, contraste e estados dos componentes nos dois temas.

## Marcos sugeridos

- [ ] **Fundação executável:** inicialização do núcleo, configuração segura e validada, caminhos portáveis.
- [ ] **Contrato de inferência:** interface comum e uma requisição/resposta real contra um runtime local suportado.
- [ ] **Call em texto:** idioma, tradução e legendas parciais/finais sem ponte de voz.
- [ ] **Assistência e escrita:** teleprompter, revisão de texto e níveis manuais.
- [ ] **Dados locais:** SQLite versionado, importação/exportação segura de configuração e backup/restore do banco.
- [ ] **Memória semântica:** embeddings locais, busca vetorial validada e reindexação versionada.
- [ ] **Privacidade, memória e voz:** consentimento, persistência, dispositivos e barge-in, com testes ponta a ponta antes de habilitar voz.

Ao concluir um item, marque `[x]`, atualize a data e inclua no PR a evidência correspondente (código, teste ou comando executado).
