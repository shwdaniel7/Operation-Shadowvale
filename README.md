# DS-001 | Fake Minecraft Mod Loader

[![Português](https://img.shields.io/badge/Language-Português-green)](README-pt.md)
[![English](https://img.shields.io/badge/Language-English-blue)](README.md)
[![Live Writeup](https://img.shields.io/badge/GitHub_Pages-Live_Writeup-2ea44f)](https://shwdaniel7.github.io/minecraft-mod-java-loader-analysis/)
[![VirusTotal](https://img.shields.io/badge/VirusTotal-0%2F65-orange)](https://www.virustotal.com/gui/file/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)
[![MalwareBazaar](https://img.shields.io/badge/MalwareBazaar-41_downloads-red)](https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)

> An end-to-end case study of a social engineering campaign targeting Minecraft players
> through Discord — and the static reverse engineering of the obfuscated Java malware
> loader it tried to deliver.

## 📌 Read it

| Where | What |
| :--- | :--- |
| 🌐 [**Live writeup (GitHub Pages)**](https://shwdaniel7.github.io/minecraft-mod-java-loader-analysis/) | Long-form, styled article with detection guidance and an example YARA rule |
| ✍️ [**Medium article**](https://shwdaniel.medium.com/i-almost-installed-a-minecraft-mod-it-was-a-malware-loader-e07756e2d4cf) | Condensed storytelling version (~6 min read) |
| 📁 [**Investigation dossier (Obsidian vault)**](00%20-%20Overview.md) | The full, section-by-section record of the case |

## 🎯 The case in a nutshell

A stranger added me on Discord, built rapport over three days of Minecraft conversation,
then invited me to a private server that "required" a custom mod. The delivered
`shadowvale-1.0.0-release.jar` is **not** a mod. Static analysis confirmed a heavily
obfuscated **Dropper/Loader**:

1. Decrypts an internal AES-encrypted payload (`p.bin`, ~5.99 MB) at runtime
2. Persists it to a hidden folder as **`.mc-cache\javaw.exe`** (masquerading)
3. Launches it via `powershell.exe Start-Process -WindowStyle Hidden -Verb RunAs`
   (hidden window **and** UAC elevation)

The attack was **interrupted at delivery**: the file was never executed, the host was never
compromised, and the sample was shared with the security community for detection.

| Verdict | Detection | Sample |
| :--- | :--- | :--- |
| 🚨 **Malware** (Dropper) | VirusTotal **0/65** at analysis | SHA-256 `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` |

## 📂 Repository structure

```
.
├── docs/                          → Jekyll site served by GitHub Pages
│   ├── _config.yml
│   ├── _layouts/default.html
│   ├── assets/css/main.css
│   ├── assets/images/             → writeup screenshots
│   ├── yara/DS-001_loader.yar     → example YARA rule (post-investigation)
│   └── index.md                   → the long-form writeup
├── Medium-DS-001.md               → condensed Medium draft + publishing guide
├── _assets/images/                → original evidence screenshots (Obsidian vault)
├── DS-001 - Fake Minecraft Mod Loader.canvas
├── 00 - Overview.md … 08 - Lessons Learned.md   → investigation dossier
├── README.md / README-pt.md
```

## 🧩 Investigation dossier

| Document | Contents |
| :--- | :--- |
| [00 - Overview](00%20-%20Overview.md) | Executive summary and scope |
| [01 - Timeline](01%20-%20Timeline.md) | Attack chain and timeline |
| [02 - Social Engineering](02%20-%20Social%20Engineering.md) | Attacker TTPs |
| [03 - Evidences](03%20-%20Evidences.md) | Screenshots and visual artifacts |
| [04 - Malware Analysis](04%20-%20Malware%20Analysis.md) | Static reverse engineering (Stage 1) |
| [05 - IOCs](05%20-%20IOCs.md) | Indicators of compromise + MITRE ATT&CK |
| [06 - Hypotheses](06%20-%20Hypotheses.md) | Confirmed facts vs. Stage 2 hypotheses |
| [07 - Conclusion](07%20-%20Conclusion.md) | Technical verdict and threat impact |
| [08 - Lessons Learned](08%20-%20Lessons%20Learned.md) | Key takeaways and defensive measures |

> [!tip] Recommended viewing
> For the best reading experience and resource rendering, download the repository and open
> the files in [Obsidian](https://obsidian.md/). The dossier is the source of truth; the
> `docs/` writeup is the long-form companion.

## ⚠️ Security notice

> The artifacts and IOCs analyzed in this project are dangerous. This project is strictly
> for educational and *Threat Intelligence* research purposes. Do not interact with the
> provided infrastructure.

## 🛠️ Tools & methods

Static analysis (no detonation): VirusTotal, MalwareBazaar (abuse.ch), JAR/ZIP inspection,
Java decompilation, MITRE ATT&CK mapping.