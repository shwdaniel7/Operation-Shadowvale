---
id: DS-001
title: Fake Minecraft Mod Loader
status: 🟡 Em análise
date: 2026-07-31
incident_date:
  - 28/07/2026 até 31/07/2026
tags:
  - case-study
  - social-engineering
  - malware-analysis
  - discord
---
# DS-001 | Fake Minecraft Mod Loader

> [!info] Resumo Executivo
> Este documento detalha a investigação de uma tentativa de ataque via engenharia social ocorrida na plataforma Discord. O atacante utilizou a confiança construída através de interações sobre jogos (Minecraft) para tentar induzir a execução de um arquivo possivelmente malicioso, disfarçado de modificação (mod).

## Contexto de ameaça
Pesquisas em fontes abertas (OSINT) indicam que este é um golpe recorrente na comunidade. O *modus operandi* visa a **extorsão severa** da vítima (chantagem e ameaças de exposição para familiares) após o comprometimento inicial do sistema.

## Objetivo da investigação
Documentar a cadeia de ataque (*Kill Chain*), preservar evidências ([[03 - Evidences]]), realizar a análise estática do artefato suspeito ([[shadowvale-1.0.0-release.jar]]) e extrair indicadores de comprometimento ([[05 - IOCs]]) sem execução dinâmica (detonação).

## Atores envolvidos
- **Vítima:** shwdaniel (eu mesmo)
- **Conta utilizada pelo atacante:** `lexiqzk`

> [!note] Nota de Threat Intel
> Devido à natureza do malware (roubo de tokens), é altamente provável que esta conta pertença a uma vítima anterior cujo acesso foi sequestrado pelo verdadeiro ator da ameaça para propagação lateral.


## Navegação do caso
- 📅 [[01 - Timeline]]
- 🎣 [[02 - Social Engineering]]
- 📸 [[03 - Evidences]]
- 🔬 [[04 - Malware Analysis]]
- 🎯 [[05 - IOCs]]
- 🤔 [[06 - Hypotheses]]
- 📝 [[07 - Conclusion]]
- 💡 [[08 - Lessons Learned]]