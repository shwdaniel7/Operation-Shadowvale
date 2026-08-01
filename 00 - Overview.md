---
id: DS-001
title: Operation Shadowvale
status: 🟡 Em análise
date: 2024-05-20
incident_date:
  - 28/07/2026 até 31/07/2026
tags:
  - case-study
  - social-engineering
  - malware-analysis
  - discord
---
# Incident DS-001: Operation Shadowvale

> [!info] Resumo Executivo
> Este documento detalha a investigação de uma tentativa de ataque via engenharia social ocorrida na plataforma Discord. O atacante utilizou a confiança construída através de interações sobre jogos (Minecraft) para tentar induzir a execução de um arquivo possivelmente malicioso, disfarçado de modificação (mod).

## 🌍 Contexto de Ameaça (Threat Intel)
Pesquisas em fontes abertas (OSINT) indicam que este é um golpe recorrente na comunidade. O *modus operandi* visa a **extorsão severa** da vítima (chantagem e ameaças de exposição para familiares) após o comprometimento inicial do sistema.
## 🎯 Objetivo da Investigação
Documentar a cadeia de ataque (Kill Chain), preservar evidências ([[03 - Evidences]]), realizar análise estática do artefato suspeito (`[[shadowvale-1.0.0-release.jar]]`) e extrair Indicadores de Comprometimento ([[05 - IOCs]]) sem a necessidade de execução dinâmica (detonação).

## 👤 Atores Envolvidos
- **Vítima:** [shwdaniel(eu mesmo)]
- **Conta Utilizada pelo Atacante:** `lexiqzk` 
*(Nota de Threat Intel: Devido à natureza do malware - roubo de tokens - é altamente provável que esta conta pertença a uma vítima anterior cujo acesso foi sequestrado pelo verdadeiro ator da ameaça para propagação lateral).*


## 📂 Navegação do Caso
- 📅 [[01 - Timeline]]
- 🎣 [[02 - Social Engineering]]
- 📸 [[03 - Evidences]]
- 🔬 [[04 - Malware Analysis]]
- 🎯 [[05 - IOCs]]
- 🤔 [[06 - Hypotheses]]
- 📝 [[07 - Conclusion]]
- 💡 [[08 - Lessons Learned]]