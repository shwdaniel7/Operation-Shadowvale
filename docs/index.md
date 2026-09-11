---
layout: default
title: "Analyzing the Shadowvale Mod — a Minecraft Discord Malware Loader"
description: "Reverse engineering of a heavily obfuscated Java loader delivered as a fake Minecraft mod over Discord, with detection guidance, IOCs and MITRE ATT&CK mapping."
---

# DS-001 | Fake Minecraft Mod Loader

<p class="article-meta">
  Author: <strong>shwdaniel7</strong> · Incident: 28&nbsp;Jul&nbsp;2026 — 31&nbsp;Jul&nbsp;2026 · Report: 11&nbsp;Sep&nbsp;2026
</p>

<div class="badges">
  <span class="badge"><b>Detection:</b> VirusTotal 0/65</span>
  <span class="badge"><b>Downloads:</b> MalwareBazaar 41</span>
  <span class="badge"><b>Verdict:</b> <span class="verdict">MALWARE</span></span>
  <span class="badge"><b>Class:</b> Dropper / Loader</span>
  <span class="badge"><b>Platform:</b> Windows (Java)</span>
</div>

<div class="callout danger">
  <strong class="label">Warning</strong>
  <p>
    This document describes a real malware sample. The artifact and its indicators are
    dangerous. Everything in this report is based on <strong>static analysis</strong> only —
    no component was executed. Do not interact with the infrastructure described here.
  </p>
</div>

<div class="callout tip">
  <strong class="label">TL;DR</strong>
  <p>
    A stranger added me on Discord, built rapport over three days of Minecraft conversation,
    invited me to a private server that "required" a custom mod, and sent a
    <code>shadowvale-1.0.0-release.jar</code> to install. The JAR is not a mod: it is a heavily
    obfuscated <strong>Java dropper</strong>. It decrypts an internal AES-encrypted payload
    (<code>p.bin</code>), drops it to disk as <code>.mc-cache\javaw.exe</code> (masquerading),
    and launches it through PowerShell with <code>-WindowStyle Hidden -Verb RunAs</code>.
    Execution was interrupted at the delivery stage; the host was never compromised.
  </p>
</div>

<div class="kpi-grid">
  <div class="kpi"><div class="kpi-value">0/65</div><div class="kpi-label">VT detection</div></div>
  <div class="kpi"><div class="kpi-value">41</div><div class="kpi-label">MalwareBazaar downloads</div></div>
  <div class="kpi"><div class="kpi-value">4.87&nbsp;MB</div><div class="kpi-label">Sample size</div></div>
  <div class="kpi"><div class="kpi-value">3</div><div class="kpi-label">Java classes</div></div>
  <div class="kpi"><div class="kpi-value">5.99&nbsp;MB</div><div class="kpi-label">p.bin payload</div></div>
  <div class="kpi"><div class="kpi-value">~1&nbsp;MB</div><div class="kpi-label">Validation threshold</div></div>
</div>

## Table of Contents

<div class="toc">
  <h2>Contents</h2>
  <ul>
    <li><a href="#background">1. Background & threat context</a></li>
    <li><a href="#attack-narrative">2. Attack narrative</a></li>
    <li><a href="#artifact">3. Artifact examination</a></li>
    <li><a href="#static-analysis">4. Static analysis</a></li>
    <li><a href="#stage2">5. Stage 2 hypotheses</a></li>
    <li><a href="#detection">6. Detection & MITRE ATT&CK</a></li>
    <li><a href="#iocs">7. Indicators of compromise</a></li>
    <li><a href="#defense">8. Defensive guidance</a></li>
    <li><a href="#conclusion">9. Conclusion</a></li>
    <li><a href="#dossier">10. Full dossier & references</a></li>
  </ul>
</div>

---

## 1. Background & threat context {#background}

Videogame communities are a high-yield hunting ground for credential and session-token
theft. Minecraft — one of the largest gaming communities in the world — normalizes the
download and execution of third-party <code>.jar</code> files: mods, loaders and launchers
are an accepted part of the ecosystem. Attackers abuse exactly that trust.

Open-source intelligence (OSINT) shows this is a recurring campaign in the Minecraft
community. The known <em>modus operandi</em> escalates beyond simple credential theft into
severe extortion: after taking over a victim's accounts, attackers threaten to expose
planted or fabricated illegal content to family and friends unless the victim complies.

This report documents one of those attempts — a case I personally intercepted.

## 2. Attack narrative {#attack-narrative}

### 2.1 Timeline

| Date | Time | Event |
| :--- | :--- | :--- |
| 28/07/2026 | 12:05 | First contact: friend request from user `lexiqzk` on Discord |
| 28–31/07/2026 | — | Trust building: 3 days of casual conversation about Minecraft |
| 31/07/2026 | 00:07 | The lure: invitation to a private server that "requires" a custom mod |
| 31/07/2026 | 00:24 | Payload delivery: `shadowvale-1.0.0-release.jar` sent via chat |
| 31/07/2026 | 00:37 | Facilitation: instructions to install Fabric + TLauncher |
| 31/07/2026 | 00:45 | Infrastructure: fake server IP `163.5.102.220` provided |
| 31/07/2026 | 00:45 | **Interruption:** suspicious approach noticed, execution aborted |

### 2.2 The social engineering kill chain

![First contact](assets/images/Prova_1.png)
*Fig 1 — First approach: an unsolicited friend request.*

![Payload delivery](assets/images/Prova_2.png)
*Fig 2 — Delivery of the "mod" directly in the chat.*

![Facilitation](assets/images/Prova_3.png)
*Fig 3 — The attacker pushes Fabric + TLauncher as "required" steps.*

![Fake infrastructure](assets/images/Prova_4.png)
*Fig 4 — A server IP that, once tested, did not exist.*

```mermaid
graph TD
    A[1. Approach] -->|Friend Request| B(2. Trust Building)
    B -->|3 Days of Casual Chat| C{3. The Lure}
    C -->|Private Server Invite| D[4. Payload Delivery]
    D -->|JAR via Discord| E(5. Execution Facilitation)
    E -->|Fabric + TLauncher| F((6. Final Objective))
    F -.->|Arbitrary Code Execution| G[Compromise]
```

Every step is deliberate:

| Stage | Attacker action | Psychological / technical objective |
| :--- | :--- | :--- |
| **Approach** | Unsolicited friend request | Private communication channel, away from public servers where bans happen |
| **Trust** | Days of casual conversation | Lower the victim's guard; distinguish from bulk spam bots |
| **Lure** | Minecraft server invite | Weaponize a shared interest; modding normalizes `.jar` downloads |
| **Payload** | Direct JAR transfer | Avoid download links that filters/scanners might block |
| **Facilitators** | Fabric + TLauncher | Ensure a Java runtime exists, and add legitimacy with real community tools |

### 2.3 Red flags that stopped the attack

1. **Scarcity pressure** — *only* this specific file would allow joining the server.
2. **Out-of-band distribution** — legitimate mods ship through CurseForge/Modrinth, not Discord attachments.
3. **Fake infrastructure** — the provided IP was no valid Minecraft server; the entire point was getting the victim to execute a file locally.

## 3. Artifact examination {#artifact}

| Field | Value |
| :--- | :--- |
| File name | `shadowvale-1.0.0-release.jar` |
| File type | Java Archive (JAR / ZIP) |
| Size | 4.87 MB |
| SHA-256 | `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` |
| MD5 | `90a04a2d0584bb42f0ed59032ebb63ee` |
| VirusTotal | 0/65 (no engine flagged — consistent with a runtime-decrypted loader, which keeps most static surface limited to the dropper) |
| MalwareBazaar | [Sample page](https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172) |

Extracted JAR structure:

```text
shadowvale-1.0.0-release.jar
 ├── META-INF/
 │    └── MANIFEST.MF
 ├── com/example/trace/
 │    ├── ConfigProvider.class      (cryptography infrastructure)
 │    ├── EventDispatcher.class     (reflection-based obfuscation)
 │    └── TraceMod.class            (the loader)
 ├── fabric.mod.json
 ├── icon.png
 └── p.bin                          (AES-ENCRYPTED PAYLOAD, ~5.99 MB)
```

Only three Java classes, zero game functionality. Everything malicious is concentrated in
them.

## 4. Static analysis {#static-analysis}

### 4.1 `ConfigProvider` — cryptography

The class implements the crypto scaffolding of the loader. Almost every sensitive string is
stored Base64-encoded and decrypted at runtime:

- **Algorithm:** `AES/CBC/PKCS5Padding`
- **IV:** static, hardcoded
- **Key derivation:** the AES key is not stored directly. `deriveKey()` mixes internal
  constants (`K0`–`K3`) through **SHA-256** to produce the final key.

This is a common anti-static-analysis pattern: the strings are meaningless on disk and only
materialize in memory during execution.

### 4.2 `EventDispatcher` — reflection

API calls are hidden behind Java *Reflection* to break naive signatures and degrade the
legibility of the decompiled output.

- **APIs identified:** `MethodHandle`, `MutableCallSite`, `Lookup`, `invokeVirtual()`,
  `invokeStatic()`.
- **Obfuscation flow:** `String (Base64)` → `ConfigProvider.dec()` → `Class.forName()` →
  `MethodHandle` → `invoke`.

The combined effect maps to MITRE **T1027.002 (Obfuscated Files or Information: Software
Packing)**.

### 4.3 `TraceMod` — the loader

The operational logic lives here. The method `m3a()` handles the payload `p.bin`.

**Decrypt and drop:**

1. Decrypt `p.bin` in memory with AES.
2. Validate payload size (> ~1 MB, `payload.length < 1000000` check).
3. Create a hidden directory named `.mc-cache`.
4. Write the decrypted payload as `javaw.exe` — masquerading as the legitimate Java
   launcher executable (MITRE **T1036.005**).

**Execute invisibly and elevated:**

```powershell
powershell.exe Start-Process -WindowStyle Hidden -Verb RunAs [path]\.mc-cache\javaw.exe
```

- `-WindowStyle Hidden` — no console window visible to the victim (MITRE **T1564.003**).
- `-Verb RunAs` — triggers UAC to request Administrator privileges (MITRE **T1548.002** /
  **T1059.001** via PowerShell).

> The victim would have installed TLauncher and Fabric per the attacker's instructions —
> which is exactly why this JAR would execute on the target at all.

### 4.4 Technical verdict

The sample is a **Dropper/Loader**: it has no gameplay function and exists solely to decrypt
`p.bin`, persist it as `.mc-cache\javaw.exe`, and launch it silently with elevated
rights. What the dropped executable does (Stage 2) is beyond static scope and is treated as
a hypothesis below.

## 5. Stage 2 hypotheses {#stage2}

The dropped executable was never run, so everything below is **campaign-level context**, not
attributed behavior of this sample.

> **Observed (static):** decrypt and drop `p.bin` as `.mc-cache\javaw.exe`; attempt to
> launch it via PowerShell with a hidden window and UAC elevation.
>
> **Not observed:** any post-execution behavior (theft, persistence, exfiltration) — it
> could not be confirmed without executing or independently analyzing the dropped file.

The threat-intel picture, based on OSINT (community reports on Reddit/Discord) and the
loader's own behavior:

<div class="callout warn">
  <strong class="label">Hypothesis 1 — Info Stealer</strong>
  <p>
    Campaigns that originate in gaming communities have been associated with theft of
    Discord session tokens, saved browser passwords and cryptocurrency wallets. These
    behaviors cannot be attributed to this sample's payload without executing or
    independently analyzing the dropped executable.
  </p>
</div>

<div class="callout warn">
  <strong class="label">Hypothesis 2 — The shared IP is a decoy, not C2</strong>
  <p>
    The IP passed to the victim (<code>163.5.102.220</code>) was framed as a "Minecraft
    server". There was no evidence that it represented the malware's command-and-control
    infrastructure; a real C2 endpoint would not be revealed to the victim — it would be
    embedded/encrypted inside the payload or in the loader's AES strings and only resolved
    at runtime. The IP most likely just completes the social-engineering story.
  </p>
</div>

<div class="callout danger">
  <strong class="label">Hypothesis 3 — Final objective: extortion</strong>
  <p>
    Community reports describe the broader campaign pattern: steal tokens → take over
    accounts → <strong>psychological extortion</strong> (threaten to expose data or plant
    fabricated illegal content to family and friends). Because execution was aborted at
    delivery, this stage was never reached and is not attributed to this payload — it is the
    known threat context in which this sample was delivered.
  </p>
</div>

## 6. Detection & MITRE ATT&CK {#detection}

### 6.1 Example detection rule (YARA)

The following rule is a **post-investigation example** derived from the observed
indicators of this loader. It was **not part of the original analysis and was not validated**
against a sample corpus — treat it as a starting point and test it before deployment. The
full version is in [`yara/DS-001_loader.yar`](yara/DS-001_loader.yar).

```yara
// docs/yara/DS-001_loader.yar (abridged)
rule DS001_Fake_Minecraft_Mod_Loader
{
    meta:
        author      = "shwdaniel7"
        description = "Obfuscated Java dropper/loader disguised as a Minecraft mod (DS-001)"
        reference   = "https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172"
        sha256      = "88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172"
        license     = "MIT"

    strings:
        $a = "Start-Process" nocase
        $b = "-WindowStyle Hidden" nocase
        $c = "-Verb RunAs" nocase
        $mnf     = "META-INF/MANIFEST.MF"
        $fabric  = "fabric.mod.json"
        $payload = "p.bin"
        $trace   = "com/example/trace/"
        $cfg     = "ConfigProvider"
        $evt     = "EventDispatcher"

    condition:
        uint16(0) == 0x4B50
        and $mnf and $fabric and $payload
        and #trace >= 3 and $cfg and $evt
        and filesize < 10MB
}
```

### 6.2 MITRE ATT&CK mapping

| Technique | ID | Where it shows up |
| :--- | :--- | :--- |
| Spearphishing Attachment | T1566.001 | Targeted `.jar` attachment over Discord |
| Deobfuscate/Decode Files | T1140 | AES/CBC runtime decryption of strings & payload |
| Software Packing | T1027.002 | Reflection-hidden API calls |
| PowerShell | T1059.001 | Payload launch via `powershell.exe` |
| Hidden Window | T1564.003 | `-WindowStyle Hidden` |
| Bypass User Account Control | T1548.002 | `-Verb RunAs` |
| Masquerading | T1036.005 | Dropped file named `javaw.exe` |

### 6.3 Hunt / detection notes

- Monitor PowerShell executions of `Start-Process` with `-WindowStyle Hidden` **and**
  `-Verb RunAs` — the combination is rarely legitimate.
- Watch for the `.mc-cache` directory and suspicious `javaw.exe` outside the Java install
  path (e.g. in `%APPDATA%` or a dotfolder).
- Block direct `.jar` transfers over chat platforms at the perimeter; require out-of-band
  hash verification for gaming mods.

## 7. Indicators of compromise {#iocs}

### Files & hashes

| Name | Type | SHA-256 | Notes |
| :--- | :--- | :--- | :--- |
| `shadowvale-1.0.0-release.jar` | `.jar` | `88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` | Initial dropper sent over Discord |
| `p.bin` | `.bin` | *(not extracted)* | Encrypted Stage 2 payload (~5.99 MB) |
| `javaw.exe` | `.exe` | *(unknown)* | Decrypted Stage 2, never executed |

### Host artifacts

| Indicator | Notes |
| :--- | :--- |
| `.mc-cache` | Hidden directory created by the loader |
| `.mc-cache\javaw.exe` | Persisted Stage 2 path |
| `powershell.exe -WindowStyle Hidden -Verb RunAs` | Launch command line |

### Network & identity

| Indicator | Notes |
| :--- | :--- |
| `163.5.102.220` | Fake "Minecraft server" — likely social-engineering decoy |
| `lexiqzk` | Discord account used (likely previously compromised) |

## 8. Defensive guidance {#defense}

1. **Zero-trust humans.** Never run files sent directly by strangers, regardless of the
   rapport built in chat.
2. **Official sources only.** Minecraft mods ship via CurseForge, Modrinth or the mod
   author's official GitHub. A Discord attachment is an immediate red flag.
3. **Analyze before executing.** On doubt, submit the file to VirusTotal,
   MalwareBazaar, Any.Run, or a sandbox — never run it on your host.
4. **Separate facts from hypotheses.** During an investigation, don't upgrade a suspicion
   into a fact without technical evidence.
5. **Documentation wins.** A timestamped timeline and screenshots made reconstructing the
   kill chain and the attacker's TTPs straightforward.
6. **Least privilege + visibility.** Minimal users, EDR visibility on PowerShell and
   scheduled tasks, and strict UAC defaults reduce the blast radius if a payload does land.

## 9. Conclusion {#conclusion}

The `shadowvale-1.0.0-release.jar` sample is confirmed malicious: a heavily obfuscated
**Dropper/Loader** with no game functionality, engineered to:

1. Decrypt an internal payload (`p.bin`) at runtime,
2. Persist it as `.mc-cache\javaw.exe` (masquerading),
3. Launch it invisibly with Administrator privileges via PowerShell.

Correlated with open-source intelligence, the campaign's final objective goes beyond
financial theft — it targets **account takeover and severe psychological extortion**.
The attack was contained at the delivery stage: the host was never compromised and no data
was exfiltrated.

The case was fully documented, IOCs extracted, and the sample shared with the global
community through **MalwareBazaar** to support detection and blocking by the security
community.

[![MalwareBazaar Downloads](https://img.shields.io/badge/MalwareBazaar_Downloads-41-red)](https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)

## 10. Full dossier & references {#dossier}

This writeup is the long-form companion to a structured investigation dossier maintained as
an Obsidian vault in this repository. For the complete, section-by-section record (timeline,
evidences, analysis, IOCs, hypotheses, lessons learned), open the vault:

| Document | Contents |
| :--- | :--- |
| [`00 - Overview.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/00%20-%20Overview.md) | Executive summary and scope |
| [`01 - Timeline.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/01%20-%20Timeline.md) | Full attack timeline |
| [`02 - Social Engineering.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/02%20-%20Social%20Engineering.md) | Attacker TTPs |
| [`03 - Evidences.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/03%20-%20Evidences.md) | Screenshots and artifacts |
| [`04 - Malware Analysis.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/04%20-%20Malware%20Analysis.md) | Static reverse engineering (Stage 1) |
| [`05 - IOCs.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/05%20-%20IOCs.md) | Indicators + MITRE mapping |
| [`06 - Hypotheses.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/06%20-%20Hypotheses.md) | Facts vs. Stage 2 hypotheses |
| [`07 - Conclusion.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/07%20-%20Conclusion.md) | Technical verdict |
| [`08 - Lessons Learned.md`](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis/blob/main/08%20-%20Lessons%20Learned.md) | Key takeaways |

**External references**

- [VirusTotal report (SHA-256)](https://www.virustotal.com/gui/file/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)
- [MalwareBazaar sample](https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172)
- MITRE ATT&CK® — Enterprise techniques referenced in [section 6.2](#detection)