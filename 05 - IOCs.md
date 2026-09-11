# Indicadores de comprometimento (IOCs)

> [!info] Finalidade
> Esta lista contém os artefatos técnicos extraídos durante a análise estática do *Loader* (Stage 1) e da infraestrutura fornecida pelo atacante. Estes indicadores podem ser utilizados para regras de detecção em SIEM, EDR ou Firewalls.

## Arquivos e hashes

| Nome do Arquivo                | Tipo   | SHA256                                                             | Observação                                     |
| :----------------------------- | :----- | :----------------------------------------------------------------- | :--------------------------------------------- |
| `shadowvale-1.0.0-release.jar` | `.jar` | `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` | Arquivo inicial enviado via Discord (Dropper). |
| `p.bin`                        | `.bin` | *(Hash não extraído)*                                             | Payload interno (Tamanho: ~5.99 MB). Hash não computado pois o arquivo é armazenado criptografado e a amostra não foi detonada. |
| `javaw.exe`                    | `.exe` | *(Desconhecido - Não executado)*                                   | Payload final (Stage 2) após descriptografia.  |

## Artefatos de host | Sistema operacional

| Indicador | Tipo | Contexto |
| :--- | :--- | :--- |
| `.mc-cache` | Diretório | Pasta criada pelo malware para armazenar o payload final. |
| `.mc-cache\javaw.exe` | Caminho de Arquivo | Localização onde o Stage 2 é persistido no disco. |
| `powershell.exe -WindowStyle Hidden -Verb RunAs` | Linha de Comando | Comando utilizado pelo arquivo Java para executar o Stage 2 de forma invisível e com privilégios administrativos. |

## Rede

| Indicador       | Tipo          | Contexto                                                                                                                     |
| :-------------- | :------------ | :--------------------------------------------------------------------------------------------------------------------------- |
| `163.5.102.220` | IPv4          | IP fornecido pelo atacante sob o pretexto de ser o servidor de Minecraft. Provável *decoy* de engenharia social (C2 real embutido/cifrado no payload). |
| `lexiqzk`       | Conta Discord | Handle utilizado para a abordagem de engenharia social (provável conta comprometida).                                        |

## Táticas MITRE ATT&CK observadas

O comportamento do artefato mapeia para as seguintes táticas e técnicas do framework MITRE ATT&CK:

- **[T1566.001] Phishing: Spearphishing Attachment:** Envio direcionado do arquivo `.jar` via chat.
- **[T1140] Deobfuscate/Decode Files or Information:** Uso de AES/CBC para descriptografar strings e o payload `p.bin` em tempo de execução.
- **[T1027.002] Obfuscated Files or Information: Software Packing:** Ocultação de chamadas de API utilizando *Reflection* no Java.
- **[T1059.001] Command and Scripting Interpreter: PowerShell:** Uso do PowerShell para iniciar o Stage 2.
- **[T1564.003] Hide Artifacts: Hidden Window:** Uso do parâmetro `-WindowStyle Hidden` para ocultar a execução.
- **[T1548.002] Bypass User Account Control:** Uso do parâmetro `-Verb RunAs` para solicitar elevação de privilégios.
- **[T1036.005] Masquerading: Match Legitimate Name or Location:** Renomear o payload malicioso para `javaw.exe` para se misturar com processos legítimos do Java.
