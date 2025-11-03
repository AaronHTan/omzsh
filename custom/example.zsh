# Put files in this folder to add your own custom functionality.
# See: https://github.com/ohmyzsh/ohmyzsh/wiki/Customization
#
# Files in the custom/ directory will be:
# - loaded automatically by the init script, in alphabetical order
# - loaded last, after all built-ins in the lib/ directory, to override them
# - ignored by git by default
#
# Example: add custom/shortcuts.zsh for shortcuts to your local projects
#
# brainstormr=~/Projects/development/planetargon/brainstormr
# cd $brainstorm
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

unset __conda_setup
# <<< conda initialize <<<
echo -n -e "\033]0;Default Terminal\007"

# Some more setup for zsh and to quickly edit and source .zshrc
alias sz="source ~/.zshrc; echo '~/.zshrc sourced'"
alias vz="nvim ~/.zshrc"
alias vc="nvim ~/.claude/CLAUDE.md"
alias vm="nvim"
alias vp="nvim ~/.config/nvim/lua/custom/plugins/init.lua"
alias vv="nvim ~/.config/nvim/"
alias va="nvim ~/.config/alacritty/"
alias vo="nvim $HOME/.config/ohmyzsh-config/"

# Some other useful aliases

alias grep='grep --color'
alias c="clear"
alias ll="ls -lah"
alias lh="ls -a | egrep '^\.'"
alias copy="cp"
alias f='find . | grep'

#use yellow for directories"
export CLICOLOR=1
export LSCOLORS=dxfxcxdxbxegedabagacad

# IP alias and functions
alias myip="curl -s http://checkip.dyndns.org/ | sed 's/[a-zA-Z<>/ :]//g'"

# Custom clear function with system info
function clear_with_info() {
    clear
    
    # Get terminal width and create dynamic separator
    local width=${COLUMNS:-$(tput cols)}
    local separator=$(printf "%*s" $width | tr ' ' '═')
    
    # Center the title based on terminal width
    local title="SYSTEM STATUS"
    local title_length=${#title}
    local padding=$(( (width - title_length) / 2 ))
    local centered_title=$(printf "%*s%s%*s" $padding "" "$title" $padding "")
    
    print -P "%F{cyan}${separator}%f"
    print -P "%F{white}${centered_title}%f"
    print -P "%F{cyan}${separator}%f"
    
    # Time and Date
    print -P "%F{yellow}⏰ Time:%f $(date '+%Y/%m/%d, %A at %I:%M:%S %p')"
    
    # Current Directory
    print -P "%F{blue}📁 Directory:%f $(pwd)"
    
    # Git Information
    if git rev-parse --git-dir > /dev/null 2>&1; then
        local branch=$(git branch --show-current 2>/dev/null)
        local repo=$(basename $(git rev-parse --show-toplevel 2>/dev/null))
       
       # Show commits ahead/behind
        local upstream=$(git rev-parse --abbrev-ref @{upstream} 2>/dev/null)
        if [[ -n $upstream ]]; then
            local ahead_behind=$(git rev-list --count --left-right @{upstream}...HEAD 2>/dev/null)
            if [[ -n $ahead_behind ]]; then
                local behind=$(echo $ahead_behind | cut -f1)
                local ahead=$(echo $ahead_behind | cut -f2)
                if [[ $ahead -gt 0 ]] || [[ $behind -gt 0 ]]; then
                    print -P "   %F{yellow}↑${ahead} ↓${behind}%f"
                fi
            fi
        fi
    fi
    
    # Battery Level (macOS)
    if command -v pmset >/dev/null; then
        local battery=$(pmset -g batt | grep -Eo "\d+%" | head -1)
        local charging=$(pmset -g batt | grep -o "AC Power\|Battery Power")
        local charge_icon="🔋"
        [[ $charging == "AC Power" ]] && charge_icon="⚡"
        print -P "%F{green}${charge_icon} Battery:%f ${battery} (${charging})"
    fi
    
    # CPU Usage
    if command -v top >/dev/null; then
        local cpu=$(top -l 1 -s 0 | grep "CPU usage" | awk '{print $3}' | sed 's/%//')
        print -P "%F{red}🖥️  CPU:%f ${cpu}%"
    fi
    
    # Memory Usage
    local memory=$(vm_stat | awk '
        /Pages free/ { free = $3 }
        /Pages active/ { active = $3 }
        /Pages inactive/ { inactive = $3 }
        /Pages speculative/ { speculative = $3 }
        /Pages wired/ { wired = $3 }
        END {
            total = (free + active + inactive + speculative + wired) * 4096 / 1024 / 1024 / 1024
            used = (active + inactive + speculative + wired) * 4096 / 1024 / 1024 / 1024
            printf "%.1fGB / %.1fGB (%.0f%%)", used, total, (used/total)*100
        }')
    print -P "%F{magenta}💾 Memory:%f ${memory}"
    
    # Disk Usage for current directory
    local disk=$(df -h . | tail -1 | awk '{print $5 " of " $2 " used"}')
    print -P "%F{cyan}💿 Disk:%f ${disk}"
    
    # IP Information
    local internal_ip=$(ifconfig | grep -Eo 'inet (addr:)?([0-9]*\.){3}[0-9]*' | grep -Eo '([0-9]*\.){3}[0-9]*' | grep -v '127.0.0.1' | head -1)
    local external_ip=$(curl -s --max-time 3 http://checkip.dyndns.org/ | sed 's/[a-zA-Z<>/ :]//g' 2>/dev/null || echo "Unavailable")
    print -P "%F{yellow}🌍 IP:%f Internal: ${internal_ip:-Unavailable} | External: ${external_ip}"
    
    # Network throughput (basic - shows interface status)
    if command -v netstat >/dev/null; then
        local network=$(netstat -rn | grep default | head -1 | awk '{print $4}')
        if [[ -n $network ]]; then
            print -P "%F{yellow}🌐 Network:%f Connected via ${network}"
        fi
    fi
    
    print -P "%F{cyan}${separator}%f"
    echo
}

# Set up the alias
alias s='clear_with_info'
source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
export PATH="$HOME/bin:$PATH"

alias vl='nvim ~/.config/nvim/init.lua'

export PATH="$HOME/tools/node-v14.15.4-linux-x64/bin:$PATH"
eval "$(~/.local/bin/mise activate)"
export PATH="/opt/homebrew/bin:$PATH"
export NVM_DIR="$HOME/.nvm"
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm:
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion

# Set an advanced terminal title
precmd() {
  print -Pn "\e]0;%n@%m: %~\a"
}

# API Keys for CodeCompanion.nvim
export DEEPSEEK_API_KEY='sk-170737154aa0409d89259c4fca0b5d0d'
export ANTHROPIC_API_KEY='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'
