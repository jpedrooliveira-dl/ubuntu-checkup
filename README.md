# ubuntu-checkup

Script de menu em português para consultar informações do sistema.

## O que é

`ubuntu-checkup.sh` exibe um menu interativo para consultar uso de recursos e espaço potencialmente liberável. Apenas consulta e exibe informações: não usa `sudo` nem apaga nada.

## Como usar

```bash
chmod +x ubuntu-checkup.sh
./ubuntu-checkup.sh
```

## Opções do menu

- **a** — Mostra uso de RAM, swap e disco.
- **b** — Lista os 5 processos que mais usam memória.
- **c** — Calcula espaço potencialmente liberável (cache do apt, journal do systemd, lixeira). Apenas calcula.
- **d** — Exibe comandos de limpeza sugeridos (apenas exibidos, não executados).
- **e** — Sai do script.

## Segurança

- O script não usa `sudo` e não apaga nada.
- Os comandos de limpeza da opção (d) são apenas exibidos; nenhum é executado.
- A lixeira é esvaziada apenas com `trash-empty` (pacote `trash-cli`), que o usuário roda manualmente.

## Compatibilidade

- Feito para sistemas baseados em Debian/Ubuntu com `apt` e `systemd`.
- Testado apenas em Zorin OS; em outras distros pode funcionar, mas não foi testado.
- Não funciona em distros sem `apt` (Fedora, Arch).
- Requer Bash 4 ou superior.

## Como foi feito

Este projeto foi criado por uma equipe de agentes de IA (Dev, Revisor e Testador) no OpenBot, usando o modelo gratuito Beam Free via OpenCode, com revisão e aprovação humana do autor.
