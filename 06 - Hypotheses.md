# Fatos vs. Hipóteses

> [!info] Metodologia
> Para evitar viés de confirmação durante a investigação, este documento separa estritamente os artefatos e comportamentos comprovados (via análise estática) das suposições sobre o comportamento final do malware (Stage 2).

## ✅ Fatos Confirmados (Evidências e Análise)
O que sabemos com 100% de certeza após a conclusão da análise estática (Stage 1):

- **Vetor de Entrada:** O arquivo foi entregue diretamente via chat do Discord sob o pretexto de ser um mod de Minecraft.
- **Inconsistência:** O nome interno do mod no arquivo `fabric.mod.json` diverge do nome do arquivo `.jar` enviado.
- **Comportamento Loader/Dropper:** O arquivo Java não possui funções de jogo. Sua única finalidade é carregar um payload secundário.
- **Criptografia em Runtime:** O código utiliza AES/CBC para descriptografar strings internas e o arquivo `p.bin` diretamente na memória durante a execução.
- **Persistência e Masquerading:** O payload descriptografado é salvo no disco no diretório oculto `.mc-cache` com o nome falso de `javaw.exe`.
- **Execução Oculta e Privilegiada:** O malware utiliza o PowerShell (`-WindowStyle Hidden`) para rodar o artefato de forma invisível e aciona o UAC (`-Verb RunAs`) para obter privilégios de Administrador.

---

## 🕵️ Hipóteses (Stage 2 e Objetivo Final)
O que suspeitamos que o payload final (`javaw.exe`) faça, pendente de análise dinâmica ou engenharia reversa profunda, apoiado por inteligência de fontes abertas (OSINT):

> [!warning] Hipótese 1: O payload final é um Info Stealer
> Devido ao vetor de ataque (Discord/Jogos) e ao comportamento do *Loader*, é altamente provável que o objetivo do `javaw.exe` seja roubar tokens de sessão do Discord, senhas salvas no navegador e carteiras de criptomoedas.

> [!warning] Hipótese 2: Comunicação Externa (C2)
> O IP fornecido pelo atacante (`193.5.102.220`) sob a desculpa de ser um "servidor de Minecraft" é, muito provavelmente, o endereço do servidor de Comando e Controle (C2) para onde os dados roubados seriam exfiltrados.

> [!danger] Hipótese 3: Objetivo Final (Extorsão e Doxxing)
> Com base em inteligência de fontes abertas (OSINT - relatos no Reddit e Discord) e testemunhos de outras vítimas, o objetivo final desta campanha não é apenas o roubo financeiro direto. O *modus operandi* conhecido deste grupo envolve:
> 1. Roubo de tokens via o payload oculto.
> 2. Sequestro das contas da vítima (Account Takeover).
> 3. **Extorsão Psicológica (Blackmail):** Ameaça de plantar conteúdos ilegais (como CP - *Child Pornography*) no dispositivo ou expor dados sensíveis para familiares e amigos caso a vítima não ceda às exigências.
> 
> *Nota: Como a execução foi abortada na fase de entrega, esta etapa foi evitada, mas o perfil do ataque (TTPs) coincide perfeitamente com os relatos da comunidade.*