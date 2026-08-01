# Lições Aprendidas (Lessons Learned)

> [!quote] 
> "A melhor defesa contra a engenharia social é a conscientização e a verificação metódica."

Abaixo estão as principais lições extraídas deste estudo de caso, que servem como diretrizes de segurança pessoal e corporativa:

1. **Desconfiança por Padrão (Zero Trust Humano):**
   - Nunca executar arquivos enviados diretamente por contatos desconhecidos ou recentes, independentemente do nível de confiança aparente construído em chats.

2. **Verificação de Fontes Oficiais:**
   - Softwares, mods e extensões devem ser baixados exclusivamente de repositórios oficiais (ex: CurseForge, Modrinth, GitHub oficial). A distribuição via anexos de chat é uma *Red Flag* imediata.

3. **Analisar Antes de Executar:**
   - Na dúvida, submeter o arquivo a ferramentas de análise estática (VirusTotal, Any.Run) antes de qualquer interação com o sistema operacional.

4. **Isolamento de Fatos e Hipóteses:**
   - Durante uma investigação, é crucial manter a clareza mental para não assumir que uma suspeita é um fato consumado até que haja evidências técnicas (como feito na separação do `p.bin` vs. o que ele realmente faz).

5. **O Valor da Documentação:**
   - Registrar a linha do tempo e tirar capturas de tela durante o incidente foi fundamental para reconstruir a cadeia de ataque e entender as Táticas, Técnicas e Procedimentos (TTPs) do atacante.