# Indicadores de Comprometimento (IOCs)

> [!info] 
> Esta lista contém os artefatos técnicos extraídos durante a análise estática do *Loader* (Stage 1) e da infraestrutura fornecida pelo atacante. Estes indicadores podem ser utilizados para regras de detecção em SIEM, EDR ou Firewalls.

## 📄 Arquivos e Hashes

| Nome do Arquivo                | Tipo   | SHA256                                                             | Observação                                     |
| :----------------------------- | :----- | :----------------------------------------------------------------- | :--------------------------------------------- |
| `shadowvale-1.0.0-release.jar` | `.jar` | `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` | Arquivo inicial enviado via Discord (Dropper). |
| `p.bin`                        | `.bin` | *(Criptografado)*                                                  | Payload interno (Tamanho: ~5.99 MB).           |
| `javaw.exe`                    | `.exe` | *(Desconhecido - Não executado)*                                   | Payload final (Stage 2) após descriptografia.  |

## 💻 Artefatos de Host (Sistema Operacional)

| Indicador | Tipo | Contexto |
| :--- | :--- | :--- |
| `.mc-cache` | Diretório | Pasta criada pelo malware para armazenar o payload final. |
| `.mc-cache\javaw.exe` | Caminho de Arquivo | Localização onde o Stage 2 é persistido no disco. |
| `powershell.exe -WindowStyle Hidden -Verb RunAs` | Linha de Comando | Comando utilizado pelo arquivo Java para executar o Stage 2 de forma invisível e com privilégios administrativos. |

## 🌐 Rede (Network)

| Indicador       | Tipo          | Contexto                                                                                                                     |
| :-------------- | :------------ | :--------------------------------------------------------------------------------------------------------------------------- |
| `163.5.102.220` | IPv4          | IP fornecido pelo atacante sob o pretexto de ser o servidor de Minecraft. Possível infraestrutura de C2 (Command & Control). |
| Indicador       | Tipo          | Contexto                                                                                                                     |
| `lexiqzk`       | Conta Discord | Handle utilizado para a abordagem de engenharia social (provável conta comprometida).                                        |

## 🛠️ Táticas MITRE ATT&CK Observadas

O comportamento do artefato mapeia para as seguintes táticas e técnicas do framework MITRE ATT&CK:

- **[T1566.001] Phishing: Spearphishing Attachment:** Envio direcionado do arquivo `.jar` via chat.
- **[T1140] Deobfuscate/Decode Files or Information:** Uso de AES/CBC para descriptografar strings e o payload `p.bin` em tempo de execução.
- **[T1027.002] Obfuscated Files or Information: Software Packing:** Ocultação de chamadas de API utilizando *Reflection* no Java.
- **[T1059.001] Command and Scripting Interpreter: PowerShell:** Uso do PowerShell para iniciar o Stage 2.
- **[T1564.003] Hide Artifacts: Hidden Window:** Uso do parâmetro `-WindowStyle Hidden` para ocultar a execução.
- **[T1548.002] Bypass User Account Control:** Uso do parâmetro `-Verb RunAs` para solicitar elevação de privilégios.
- **[T1036.005] Masquerading: Match Legitimate Name or Location:** Renomear o payload malicioso para `javaw.exe` para se misturar com processos legítimos do Java.
