# DS-001 | Fake Minecraft Mod Loader

[![Português](https://img.shields.io/badge/Language-Português-green)](README-pt.md)
[![English](https://img.shields.io/badge/Language-English-blue)](README.md)
[![Live Writeup](https://img.shields.io/badge/GitHub_Pages-Live_Writeup-2ea44f)](https://shwdaniel7.github.io/minecraft-mod-java-loader-analysis/)
[![VirusTotal](https://img.shields.io/badge/VirusTotal-0%2F65-orange)](https://www.virustotal.com/gui/file/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)
[![MalwareBazaar](https://img.shields.io/badge/MalwareBazaar-41_downloads-red)](https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)

> Um estudo de caso completo de uma campanha de engenharia social direcionada a jogadores
> de Minecraft via Discord — e a engenharia reversa estática do *malware loader* Java
> ofuscado que ela tentou entregar.

## 📌 Onde ler

| Onde | O quê |
| :--- | :--- |
| 🌐 [**Writeup (GitHub Pages)**](https://shwdaniel7.github.io/minecraft-mod-java-loader-analysis/) | Artigo completo e estilizado, com guia de detecção e exemplo de regra YARA |
| ✍️ [**Artigo no Medium**](https://shwdaniel.medium.com/i-almost-installed-a-minecraft-mod-it-was-a-malware-loader-e07756e2d4cf) | Versão condensada em narrativa (~6 min de leitura) |
| 📁 [**Dossiê de investigação (vault Obsidian)**](00%20-%20Overview.md) | O registro completo, seção por seção, do caso |

## 🎯 O caso em resumo

Um estranho me adicionou no Discord, construiu confiança ao longo de três dias de conversas
sobre Minecraft e depois me convidou para um servidor privado que "exigia" um mod
customizado. O `shadowvale-1.0.0-release.jar` enviado **não é um mod**. A análise estática
confirmou um **Dropper/Loader** altamente ofuscado:

1. Descriptografa um payload interno cifrado em AES (`p.bin`, ~5.99 MB) em tempo de execução
2. Persiste em uma pasta oculta como **`.mc-cache\javaw.exe`** (*masquerading*)
3. Executa via `powershell.exe Start-Process -WindowStyle Hidden -Verb RunAs`
   (janela oculta **e** elevação via UAC)

O ataque foi **interrompido na entrega**: o arquivo nunca foi executado, o host nunca foi
comprometido e a amostra foi compartilhada com a comunidade de segurança para detecção.

| Veredito | Detecção | Amostra |
| :--- | :--- | :--- |
| 🚨 **Malware** (Dropper) | VirusTotal **0/65** na análise | SHA-256 `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` |

## 📂 Estrutura do repositório

```
.
├── docs/                          → site Jekyll servido pelo GitHub Pages
│   ├── _config.yml
│   ├── _layouts/default.html
│   ├── assets/css/main.css
│   ├── assets/images/             → screenshots do writeup
│   ├── yara/DS-001_loader.yar     → exemplo de regra YARA (pós-investigação)
│   └── index.md                   → o writeup completo
├── Medium-DS-001.md               → draft condensado do Medium + guia de publicação
├── _assets/images/                → evidências originais (vault Obsidian)
├── DS-001 - Fake Minecraft Mod Loader.canvas
├── 00 - Overview.md … 08 - Lessons Learned.md   → dossiê da investigação
├── README.md / README-pt.md
```

## 🧩 Dossiê da investigação

| Documento | Conteúdo |
| :--- | :--- |
| [00 - Overview](00%20-%20Overview.md) | Resumo executivo e escopo |
| [01 - Timeline](01%20-%20Timeline.md) | Cadeia de ataque e linha do tempo |
| [02 - Social Engineering](02%20-%20Social%20Engineering.md) | TTPs do atacante |
| [03 - Evidences](03%20-%20Evidences.md) | Capturas de tela e artefatos visuais |
| [04 - Malware Analysis](04%20-%20Malware%20Analysis.md) | Engenharia reversa estática (Stage 1) |
| [05 - IOCs](05%20-%20IOCs.md) | Indicadores de comprometimento + MITRE ATT&CK |
| [06 - Hypotheses](06%20-%20Hypotheses.md) | Fatos confirmados vs. hipóteses do Stage 2 |
| [07 - Conclusion](07%20-%20Conclusion.md) | Veredito técnico e impacto da ameaça |
| [08 - Lessons Learned](08%20-%20Lessons%20Learned.md) | Lições aprendidas e medidas defensivas |

> [!note] Visualização recomendada
> Para a melhor experiência de leitura, baixe o repositório e abra os arquivos no
> [Obsidian](https://obsidian.md/). O dossiê é a fonte primária; o conteúdo em `docs/` é o
> artigo de longa duração derivado dele.

## ⚠️ Aviso de segurança

> Os artefatos e IOCs analisados neste projeto são perigosos. O conteúdo tem fins
> estritamente educacionais e de pesquisa em cibersegurança (*Threat Intelligence*). Não
> interaja com a infraestrutura fornecida.

## 🛠️ Ferramentas e métodos

Análise estática (sem detonação): VirusTotal, MalwareBazaar (abuse.ch), inspeção de
JAR/ZIP, descompilação Java, mapeamento MITRE ATT&CK.