<!--
PUBLISHING GUIDE (delete before pasting into Medium)
===================================================
1. Copy everything from the first title below down to the end.
2. In the Medium editor, paste as plain text, then re-apply headers/bold manually,
   OR paste into a Markdown-friendly tool first. Medium does not render Markdown.
3. Images: upload them manually into the editor at the [INSERT IMAGE ...] markers
   (Medium can't hotlink external files). The images are in _assets/images/ in the
   repository root.
4. Add your tags (e.g. cybersecurity, malwareanalysis, threatintel, minecraft).
5. Publish. Recommended title below.
-->

# I Almost Installed a Minecraft Mod. It Was a Malware Loader.

### A three-day Discord "friendship," a fake server, and a JAR file that wanted to run its own executable with admin rights.

*By shwdaniel7 · Threat Research · ~6 min read*

A stranger added me on Discord on a Monday afternoon. He wanted to talk about Minecraft.
We chatted for three days — servers, mods, the usual. On the third night, he invited me to
play on a private server with friends. There was just one catch: the server "required" a
custom mod to join.

He sent the file directly in chat: `shadowvale-1.0.0-release.jar`.

Nothing about this was normal, but almost nothing about it *looked* wrong either — which is
precisely how it works. The file was never executed, the conversation was cut short, and the
JAR ended up in a malware lab instead of on my machine. Here is the full breakdown of what
that file was actually designed to do.

---

## The setup

The attacker's playbook was patient, not the usual message blast. The timeline:

- **Day 1:** unsolicited friend request.
- **Days 1–3:** casual, low-pressure conversation around a shared interest (Minecraft).
- **Day 3:** invitation to a private server + the "it requires a custom mod" hook.
- **Minutes later:** the `.jar` lands in the chat, with careful instructions to install
  *TLauncher* and *Fabric* first.

Every step had a purpose. The friend request created a private channel away from public
servers where scammers get banned. The three days of chat lowered my guard. The Minecraft
hook worked because modding *normalizes* downloading and running third-party Java files.
And the TLauncher/Fabric instructions weren't necessary for gameplay — they existed to make
sure a Java runtime was installed so the JAR would actually *execute*.

The one thing he never provided was a real server. The IP he shared (`163.5.102.220`)
didn't resolve to any Minecraft server at all. There was no server. There was only the file.

[INSERT IMAGE: screenshot of the Discord chat showing the friend request / conversation]
[INSERT IMAGE: screenshot of the JAR being sent in chat]
[INSERT IMAGE: screenshot of the instruction message asking for TLauncher/Fabric]
[INSERT IMAGE: screenshot of the fake server IP]

---

## A "mod" with no game code

A JAR file is just a ZIP with a Java structure. Unzipping the sample tells a fast story:

- `com/example/trace/ConfigProvider.class` — cryptography
- `com/example/trace/EventDispatcher.class` — reflection
- `com/example/trace/TraceMod.class` — the loader
- `fabric.mod.json`, `icon.png` — the "mod" disguise
- `p.bin` — a ~6 MB file, **encrypted**

There were three Java classes and zero game mechanics. The mod identity lived only in the
metadata that makes Minecraft's launchers recognize a loadable jar.

The file is a **Dropper**: a program whose only job is to deliver a second program.

## Hiding from antivirus

The sample scored **0/65 on VirusTotal** at analysis time. That doesn't mean it was clean —
it means the author invested in evasion:

- **Encrypted strings.** Sensitive strings are stored Base64-encoded and decoded only in
  memory with **AES/CBC**. The key isn't stored either; it's derived at runtime by mixing
  constants through SHA-256.
- **Reflection.** Java API calls go through `MethodHandle` and friends, so decompilers and
  signature-based scanners see little that is concrete.

In short: nothing incriminating exists on disk. The file quietly decrypts itself at runtime.

## What it did after decryption

Static analysis of the loader's logic showed a precise sequence:

1. Decrypt `p.bin` in memory.
2. Create a hidden folder called `.mc-cache`.
3. Write the decrypted payload to disk as **`javaw.exe`** — the name of the legitimate Java
   executable that players already trust in their Task Manager.
4. Launch it with:
   `powershell.exe Start-Process -WindowStyle Hidden -Verb RunAs`

Read that command line again — it's the whole story. `-WindowStyle Hidden` keeps the window
away from the victim's eyes. `-Verb RunAs` triggers Windows UAC to request **Administrator
privileges**. If it had run, a second, unknown executable would have been running with full
control of the machine — presented as "just another Java process."

## What the payload probably was

The final payload was never executed, so anything about its behavior is a hypothesis. But
the profile is consistent across the Minecraft-mod scam community:

- **A token/credential stealer** — Discord session tokens, saved browser passwords,
  cryptocurrency wallets.
- **Account takeover** — stolen tokens are used to hijack accounts and keep the scam
  spreading to the victim's friend list (a very likely explanation for the attacker's
  account reaching me in the first place).
- **A nasty, personal payoff** — community reports describe the campaign escalating into
  extortion: threats to expose personal data, or plant fabricated illegal content, to
  family and friends unless the victim complies.

The IP handed to me as a "server" probably wasn't a command-and-control address either.
Attackers don't hand victims their C2. It was part of the story.

## Red flags that stopped this one

If any of these shows up in your DMs, walk away:

1. **Scarcity pressure** — "You can only play if you install this specific file."
2. **Files over chat** — legit mods live on CurseForge, Modrinth, and official GitHub.
   Discord attachments from strangers are not distribution channels.
3. **Too much setup assistance** — a helpful stranger walking you through launchers and
   runtimes is a nice person, or a person making sure your machine is ready to run their
   binary.
4. **Infrastructure that doesn't exist** — the promised server never responds.
5. **Zero detection ≠ harmless** — a brand-new, runtime-decrypted loader can quietly sit at
   **0/65** on VirusTotal.

## Staying safe

- **Never execute files strangers send you**, no matter how friendly the chat has been.
- **Download mods only from official platforms.** Verify hashes when the author provides
  them.
- **When in doubt, analyze, don't run** — VirusTotal, MalwareBazaar, Any.Run, a fresh VM.
- **Watch your own telemetry.** On Windows, monitor PowerShell for
  `Start-Process ... -WindowStyle Hidden -Verb RunAs` and keep an eye on hidden dot-folders
  like `.mc-cache`.

## What happened next

The file went to VirusTotal (0/65) and **MalwareBazaar**, where it's been publicly shared so
defenders can build detections. The user was reported. The host was never compromised, and
nothing was exfiltrated. The full technical dossier — including the YARA detection rule and
MITRE ATT&CK mapping — is in the [repository](https://github.com/shwdaniel7/minecraft-mod-java-loader-analysis).

The takeaway is boring on purpose: in communities that share and run code casually, the
mundane DM with a helpful stranger is a real attack surface. Three days of friendly chat and
a `.jar` is all a campaign needs.

*— shwdaniel7*

---

*This case study (DS-001) is documented in full, in both English and Portuguese, in the
associated GitHub repository. IOCs: SHA-256
`88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172` · IP `163.5.102.220`.
Do not interact with these indicators.*