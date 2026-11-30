#!/usr/bin/env bash
# ubuntu-checkup.sh - menu de ajuda para sistemas baseados em Debian/Ubuntu
# Apenas consulta e exibe informações. Não usa sudo nem apaga nada.

set -u
set -o pipefail

# --- Funções de exibição ---

mostrar_uso() {
    echo "=== Uso de RAM, swap e disco ==="
    if command -v free >/dev/null 2>&1; then
        free -h
    else
        echo "comando 'free' indisponível"
    fi
    echo
    echo "=== Disco ==="
        df -h / /home 2>/dev/null | awk '!visto[$1]++'
}

mostrar_processos() {
    echo "=== 5 processos que mais usam memória ==="
    if command -v ps >/dev/null 2>&1; then
        ps -eo pid,comm,%mem --sort=-%mem | head -n 6 
    else
        echo "comando 'ps' indisponível"
    fi
}

mostrar_liberavel() {
    local apt_cache lixeira tamanho

    echo "=== Espaço potencialmente liberável (apenas cálculo) ==="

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
    echo "=== Comandos de limpeza sugeridos (copie e rode manualmente) ==="
    echo "sudo apt clean"
    echo "sudo journalctl --vacuum-time=7d"
    echo "sudo apt install trash-cli"
    echo "trash-list"
    echo "trash-empty"
    echo
    echo "Atenção: revise cada comando antes de executar."
}

menu() {
    echo
    echo "===== Ubuntu Checkup ====="
    echo "a) Mostrar uso de RAM, swap e disco"
    echo "b) Listar 5 processos que mais usam memória"
    echo "c) Calcular espaço liberável (cache apt, journal, lixeira)"
    echo "d) Mostrar comandos de limpeza sugeridos"
    echo "e) Sair"
    echo -n "Escolha uma opção: "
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
