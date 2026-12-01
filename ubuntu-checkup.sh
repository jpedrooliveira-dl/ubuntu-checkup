#!/usr/bin/env bash
# ubuntu-checkup.sh - menu de ajuda para sistemas baseados em Debian/Ubuntu
# Apenas consulta e exibe informações. Não usa sudo nem apaga nada.

set -u
set -o pipefail

# Cores são usadas apenas quando a saída vai para um terminal.
if [[ -t 1 ]]; then
    AZUL=$'\033[1;34m'
    VERDE=$'\033[1;32m'
    CINZA=$'\033[0;90m'
    RESET=$'\033[0m'
else
    AZUL=''
    VERDE=''
    CINZA=''
    RESET=''
fi

titulo_secao() {
    printf '\n%s%s%s\n' "$AZUL" "$1" "$RESET"
    printf '%s────────────────────────────────────────%s\n\n' "$CINZA" "$RESET"
}

# --- Funções de exibição ---

mostrar_uso() {
    titulo_secao "MEMÓRIA E ARMAZENAMENTO"
    if command -v free >/dev/null 2>&1; then
        free -h
    else
        echo "comando 'free' indisponível"
    fi
    echo
    echo "Disco (raiz e /home, quando disponível):"
    df -h / /home 2>/dev/null | awk '!visto[$1]++'
}

mostrar_processos() {
    titulo_secao "PROCESSOS COM MAIOR USO DE MEMÓRIA"
    if command -v ps >/dev/null 2>&1; then
        ps -eo pid,comm,%mem --sort=-%mem | head -n 6 
    else
        echo "comando 'ps' indisponível"
    fi
}

mostrar_liberavel() {
    local apt_cache lixeira tamanho

    titulo_secao "ESPAÇO POTENCIALMENTE LIBERÁVEL"
    echo "Estimativas apenas; nenhum arquivo será removido."
    echo

    apt_cache="/var/cache/apt/archives"
    if [ -d "$apt_cache" ]; then
        tamanho=$(du -sh "$apt_cache" 2>/dev/null | cut -f1)
        echo "Cache do apt ($apt_cache): ${tamanho:-indisponível}"
    else
        echo "Cache do apt: diretório não encontrado"
    fi

    echo -n "Journal do systemd: "
    if command -v journalctl >/dev/null 2>&1; then
        journalctl --disk-usage 2>/dev/null || echo "indisponível (pode exigir privilégios)"
    else
        echo "comando 'journalctl' indisponível"
    fi

    lixeira="$HOME/.local/share/Trash"
    if [ -d "$lixeira" ]; then
        tamanho=$(du -sh "$lixeira" 2>/dev/null | cut -f1)
        echo "Lixeira ($lixeira): ${tamanho:-indisponível}"
    else
        echo "Lixeira: não encontrada"
    fi
}

mostrar_comandos() {
    titulo_secao "COMANDOS DE LIMPEZA SUGERIDOS"
    echo "Revise e execute manualmente apenas se fizer sentido para você:"
    echo
    echo "sudo apt clean"
    echo "sudo journalctl --vacuum-time=7d"
    echo "sudo apt install trash-cli"
    echo "trash-list"
    echo "trash-empty"
    echo
    echo "Atenção: revise cada comando antes de executar."
}

menu() {
    printf '\n%s╭──────────────────────────────────────────╮%s\n' "$VERDE" "$RESET"
    printf '%s│              UBUNTU CHECKUP              │%s\n' "$VERDE" "$RESET"
    printf '%s╰──────────────────────────────────────────╯%s\n\n' "$VERDE" "$RESET"
    printf '  %s[a]%s  Uso de RAM, swap e disco\n\n' "$VERDE" "$RESET"
    printf '  %s[b]%s  Processos que mais usam memória\n\n' "$VERDE" "$RESET"
    printf '  %s[c]%s  Estimativa de espaço liberável\n\n' "$VERDE" "$RESET"
    printf '  %s[d]%s  Comandos de limpeza sugeridos\n\n' "$VERDE" "$RESET"
    printf '  %s[e]%s  Sair\n\n' "$VERDE" "$RESET"
    printf '  Escolha uma opção: '
}

# --- Loop principal ---

while true; do
    menu
    read -r opcao || break

    # Normaliza para minuscula
    opcao="${opcao,,}"

    case "$opcao" in
        a) mostrar_uso ;;
        b) mostrar_processos ;;
        c) mostrar_liberavel ;;
        d) mostrar_comandos ;;
        e) echo "Saindo."; break ;;
        "") echo "Entrada vazia. Tente novamente." ;;
        *) echo "Opção inválida: '$opcao'. Tente novamente." ;;
    esac
done
