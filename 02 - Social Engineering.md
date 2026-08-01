# Cadeia de Engenharia Social

> [!abstract] Resumo da Tática
> O atacante utilizou uma abordagem de longo prazo (construção de relacionamento) em vez de um ataque de *phishing* em massa. A isca foi altamente segmentada, utilizando o ecossistema de mods do jogo Minecraft para mascarar a entrega e execução de um artefato suspeito.

## 🔗 Fluxo do Ataque (Kill Chain)

Abaixo está o mapeamento das fases da engenharia social utilizadas pelo atacante:

```mermaid
graph TD
    A[1. Aproximação] -->|Pedido de Amizade| B(2. Ganho de Confiança)
    B -->|Conversa Casual| C{3. A Isca}
    C -->|Convite para Jogar| D[4. Entrega do Payload]
    D -->|Envio do Shadowvale.jar| E(5. Facilitação de Execução)
    E -->|Pedido de TLauncher/Fabric| F((6. Objetivo Final))
    F -.->|Execução de Código Arbitrário| G[Comprometimento]
    
    style A fill:#2d3748,stroke:#4a5568,stroke-width:2px,color:#fff
    style B fill:#2d3748,stroke:#4a5568,stroke-width:2px,color:#fff
    style C fill:#2b6cb0,stroke:#2c5282,stroke-width:2px,color:#fff
    style D fill:#c53030,stroke:#9b2c2c,stroke-width:2px,color:#fff
    style E fill:#dd6b20,stroke:#c05621,stroke-width:2px,color:#fff
    style F fill:#742a2a,stroke:#4a148c,stroke-width:2px,color:#fff
```

---

## 🧠 Análise Tática (TTPs)

Por que o atacante tomou essas decisões? Aqui está a análise do comportamento:

| Etapa             | Ação do Atacante                                    | Objetivo Psicológico / Técnico                                                                                                                                                            |
| :---------------- | :-------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Aproximação**   | Pedido de amizade do nada.                          | Criar um canal de comunicação direto, fora de servidores públicos onde poderia ser banido.                                                                                                |
| **Confiança**     | Conversar por dias antes de enviar o link.          | Baixar a guarda da vítima. Diferenciar-se de *bots* de spam tradicionais.                                                                                                                 |
| **A Isca**        | Convite para jogar Minecraft.                       | Usar um interesse compartilhado. O ecossistema do Minecraft normaliza o download e execução de arquivos `.jar` de terceiros.                                                              |
| **O Payload**     | Envio direto do `[[shadowvale-1.0.0-release.jar]]`. | Evitar links de download que poderiam ser bloqueados por filtros de segurança do Discord ou navegadores.                                                                                  |
| **Facilitadores** | Exigir `Fabric` e `TLauncher`.                      | **Técnico:** Garantir que o ambiente da vítima tenha o Java configurado para rodar o `.jar`. <br>**Psicológico:** Dar legitimidade ao processo, pois são ferramentas reais da comunidade. |

---

## 🚩 Red Flags (Sinais de Alerta)
Durante a interação, alguns comportamentos levantaram suspeitas e levaram à interrupção do ataque:

1. **Urgência/Necessidade:** A insistência de que *apenas* com aquele arquivo específico seria possível jogar.
2. **Distribuição Fora de Padrão:** Mods legítimos de Minecraft geralmente são hospedados em plataformas como *CurseForge* ou *Modrinth*, não enviados diretamente via chat do Discord.
3. **Infraestrutura Falsa:** O IP fornecido (`163.5.102.220`) não respondia como um servidor válido de Minecraft, indicando que o objetivo real era apenas fazer a vítima rodar o arquivo localmente.