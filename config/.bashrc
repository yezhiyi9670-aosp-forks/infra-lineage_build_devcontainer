# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# Prepare time-to-first-prompt measurement if interactive
if [[ $- == *i* ]]; then
    __ttfp_start_ms=$(lsclocks -o time -r -t monotonic | awk -F. '{printf "%d%03d\n", $1, substr($2,1,3)}')
    __ttfp_finish() {
        __ttfp_end_ms=$(lsclocks -o time -r -t monotonic | awk -F. '{printf "%d%03d\n", $1, substr($2,1,3)}')
        echo "Time to before-first-prompt is $((__ttfp_end_ms - __ttfp_start_ms))ms.">&2
        unset __ttfp_start_ms
        unset __ttfp_end_ms
        if [[ -v __ttfp_prompt_command ]]; then
            PROMPT_COMMAND=$__ttfp_prompt_command
            unset __ttfp_prompt_command
        fi
        unset -f __ttfp_finish
    }
fi

# If not running interactively, skip built-in part
if [[ $- == *i* ]]; then

    # don't put duplicate lines or lines starting with space in the history.
    # See bash(1) for more options
    HISTCONTROL=ignoreboth

    # append to the history file, don't overwrite it
    shopt -s histappend

    # for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
    HISTSIZE=1000
    HISTFILESIZE=2000

    # check the window size after each command and, if necessary,
    # update the values of LINES and COLUMNS.
    shopt -s checkwinsize

    # If set, the pattern "**" used in a pathname expansion context will
    # match all files and zero or more directories and subdirectories.
    #shopt -s globstar

    # make less more friendly for non-text input files, see lesspipe(1)
    [ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

    # set variable identifying the chroot you work in (used in the prompt below)
    if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
            debian_chroot=$(cat /etc/debian_chroot)
    fi

    # set a fancy prompt (non-color, unless we know we "want" color)
    case "$TERM" in
            xterm-color|*-256color) color_prompt=yes;;
    esac

    # uncomment for a colored prompt, if the terminal has the capability; turned
    # off by default to not distract the user: the focus in a terminal window
    # should be on the output of commands, not on the prompt
    #force_color_prompt=yes

    if [ -n "$force_color_prompt" ]; then
            if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
            else
        color_prompt=
            fi
    fi

    if [ "$color_prompt" = yes ]; then
            PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
    else
            PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
    fi
    unset color_prompt force_color_prompt

    # If this is an xterm set the title to user@host:dir
    case "$TERM" in
    xterm*|rxvt*)
            PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
            ;;
    *)
            ;;
    esac

    # enable color support of ls and also add handy aliases
    if [ -x /usr/bin/dircolors ]; then
            test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
            alias ls='ls --color=auto'
            #alias dir='dir --color=auto'
            #alias vdir='vdir --color=auto'

            alias grep='grep --color=auto'
            alias fgrep='fgrep --color=auto'
            alias egrep='egrep --color=auto'
    fi

    # colored GCC warnings and errors
    #export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

    # some more ls aliases
    alias ll='ls -alF'
    alias la='ls -A'
    alias l='ls -CF'

    # Add an "alert" alias for long running commands.  Use like so:
    #   sleep 10; alert
    alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

    # Alias definitions.
    # You may want to put all your additions into a separate file like
    # ~/.bash_aliases, instead of adding them here directly.
    # See /usr/share/doc/bash-doc/examples in the bash-doc package.

    if [ -f ~/.bash_aliases ]; then
            . ~/.bash_aliases
    fi

    # enable programmable completion features (you don't need to enable
    # this, if it's already enabled in /etc/bash.bashrc and /etc/profile
    # sources /etc/bash.bashrc).
    if ! shopt -oq posix; then
        if [ -f /usr/share/bash-completion/bash_completion ]; then
            . /usr/share/bash-completion/bash_completion
        elif [ -f /etc/bash_completion ]; then
            . /etc/bash_completion
        fi
    fi
fi

## ============ Common stuff ============
# The stuff are both GitBash- and Ubuntu-compatible.
# Can be copied into a Ubuntu .bashrc to enhance experience.

## Inputrc settings
if [[ $- == *i* ]]; then
	# No screen flicker
	bind 'set bell-style audible'
	
	# History search
	bind '"\e[A": history-search-backward'
	bind '"\e[B": history-search-forward'
	
	# Autocomplete
	bind 'set show-all-if-ambiguous off'
	bind 'set show-all-if-unmodified on'
	bind 'set menu-complete-display-prefix on'
	bind '"\t": menu-complete'
	bind '"\e[Z": menu-complete-backward'
fi

## Mkdir+CD shortcut
mkcd() {
	for lastarg in "$@"; do :; done
	mkdir "$@" && cd "$lastarg"
}

## ls or edit?
cancan() {
	for lastarg in "$@"; do :; done
	if [[ -d "$lastarg" ]]; then
		ls -alF "$@"
	else
		"${EDITOR:-nano}" "$@"
	fi
}
cancanneed() {
	for lastarg in "$@"; do :; done
	if [[ -d "$lastarg" ]]; then
		sudo ls -alF "$@"
	else
		sudo "${EDITOR:-nano}" "$@"
	fi
}

## Move away and link
linkaway() {
	if (( $# < 2 )); then
		echo "Usage: linkaway <source> <destination>" >&2
		return 1
	fi
	source=$1
	dest=$2
	if [[ ! -d "$source" ]]; then
		echo "Source folder not found: $source" >&2
		return 3
	fi
	if [[ ! -d "$(dirname "$dest")" ]]; then
		echo "Parent folder of destination not found: $(dirname "$dest")" >&2
		return 3
	fi
	if [[ -e "$dest" ]]; then
		echo "Destination already exists: $dest" >&2
		return 3
	fi
	echo "Copying..." >&2
	if ! cp -r "$source" "$dest"; then
		echo "Failed to copy. Deleting." >&2
		rm -rf "$dest"
		return 4
	fi
	echo "Deleting source..." >&2
	if ! rm -rf "$source"; then
		echo "Failed to delete source." >&2
		return 4
	fi
	echo "Linking..." >&2
	if ! ln -s "$dest" "${source%/}"; then
		echo "Failed to create link." >&2
		return 4
	fi
	return 0
}

## Notify (VSCode)
notify() {
	local title=${1:-"Terminal notification"}
	local content=${@:2}
	echo $'\e'"]777;notify;$title;$content"$'\e\\'"$content"
}

## Auto activate environments
# Activating by default is considered insecure in untrusted folders.
# Allow only manual activation therefore.
if [[ $- == *i* ]]; then
	__envsetup_base=$(pwd)
	__envsetup_entries=( )
	
	# .bashrc is special: Do not treat ~/.bashrc as envsetup.
	if [[ -f .bashrc ]] && [[ "$(pwd)" != ~ ]]; then
		__envsetup_entries+=( .bashrc )
	fi
	
	# Other envsetup candidates
	__envsetup_candidates=(
		.venv/bin/activate
		.venv/Scripts/activate
		build/envsetup.sh
	)
	for __envsetup_f in ${__envsetup_candidates[@]}; do
		if [[ -f "$__envsetup_f" ]]; then
			__envsetup_entries+=( "$__envsetup_f" )
		fi
	done

	if (( ${#__envsetup_entries[@]} != 0 )); then
		envsetup() {
			# Remove shim
			unset -f envsetup
			
			# Perform setup
			echo "+ pushd ..." >&2
			pushd "$__envsetup_base" >/dev/null
			for __envsetup_f in ${__envsetup_entries[@]}; do
				echo "+ source ${__envsetup_f@Q}" >&2
				source "$__envsetup_base/$__envsetup_f"
			done
			echo "+ popd" >&2
			popd >/dev/null
		}
		
		echo 'envsetup() {' >&2
		echo '    # Quick env setup available in '"${__envsetup_base@Q}"'.' >&2
		echo '    # DO NOT do this if this folder is untrusted. Does arbitrary code execution!' >&2
		for __envsetup_f in ${__envsetup_entries[@]}; do
			echo "    source ${__envsetup_f@Q}" >&2
		done
		echo '}' >&2
	fi
fi

## Set title
set-title() {
	title=$*
	echo -n $'\e'"]0;$title"$'\a'
}

## https://programmerhumor.io/programming-memes/please
alias please='sudo'

## ============ / Common stuff ============

# Use host proxy
export HTTPS_PROXY=http://host.containers.internal:10808
export HTTP_PROXY=http://host.containers.internal:10808
export NO_PROXY=127.0.0.1,::1,localhost
export https_proxy=http://host.containers.internal:10808
export http_proxy=http://host.containers.internal:10808
export no_proxy=127.0.0.1,::1,localhost

# Hook time-to-first-prompt measurement if interactive
if [[ $- == *i* ]]; then
    __ttfp_prompt_command=$PROMPT_COMMAND
    PROMPT_COMMAND="__ttfp_finish;$__ttfp_prompt_command"
fi
