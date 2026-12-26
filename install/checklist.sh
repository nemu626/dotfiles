# Bash 3.2 compatible, including the system Bash on macOS.
checklist() {
    local title=$1 count=${#packages[@]} cursor=0 total=${#packages[@]}
    local i key seq rows size first last mark pointer value
    local checked=()
    for ((i=0; i<count; i++)); do
        checked[i]=1
        if [[ -n ${2:-} && -f $2 ]] && ! grep -Fxq "${packages[i]%%=*}" "$2"; then
            checked[i]=0
            total=$((total-1))
        fi
    done

    while :; do
        rows=$(stty size 2>/dev/null || echo '24 80')
        size=$(( ${rows%% *} - 6 ))
        if (( size < 1 )); then size=10; fi
        first=$(( cursor / size * size ))
        last=$(( first + size ))
        if (( last > count )); then last=$count; fi

        printf '\033[H\033[2J\033[1;36mDotfiles  /  %s  /  %s\033[0m    %d/%d selected\n' "$platform" "$title" "$total" "$count"
        printf '  ↑↓ move   Space toggle   a all/none   Enter next   q cancel\n\n'
        for ((i=first; i<last; i++)); do
            pointer=' '
            mark='[ ]'
            if (( i == cursor )); then pointer='>'; printf '\033[7m'; fi
            if (( checked[i] )); then mark='[x]'; fi
            printf ' %s %s %-30s\033[0m\n' "$pointer" "$mark" "${packages[i]}"
        done
        printf '\n  %d–%d of %d\n' "$((first+1))" "$last" "$count"
        IFS= read -rsn1 key || exit 130
        if [[ $key == $'\033' ]]; then
            IFS= read -rsn2 -t 1 seq || exit 130
            case $seq in '[A'|OA) key=k ;; '[B'|OB) key=j ;; *) continue ;; esac
        fi
        case $key in
            k) cursor=$(( (cursor+count-1)%count )) ;;
            j) cursor=$(( (cursor+1)%count )) ;;
            ' ') checked[cursor]=$((1-checked[cursor]))
                 total=$((total+2*checked[cursor]-1)) ;;
            a|A) value=$((total != count))
                 for ((i=0; i<count; i++)); do checked[i]=$value; done
                 total=$((value*count)) ;;
            q|Q) exit 130 ;;
            '') break ;;
        esac
    done
    for ((i=0; i<count; i++)); do
        if (( !checked[i] )); then unset 'packages[i]'; fi
    done
}
