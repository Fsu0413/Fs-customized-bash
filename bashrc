#!/usr/bin/env bash

if [ "${BASH_VERSION}" = "" ]; then
	echo "ERROR: BASH_VERSION not defined." >&2
	echo "This script must be run in Bash." >&2
	return 1 2> /dev/null || exit 1
fi

FS_CUSTOMIZED_BASH_VERSION_SUPPORTED=false

if [ "${BASH_VERSINFO[0]}" -eq 4 ]; then
	if [ "${BASH_VERSINFO[1]}" -ge 3 ]; then
		FS_CUSTOMIZED_BASH_VERSION_SUPPORTED=true
	fi
elif [ "${BASH_VERSINFO[0]}" -ge 5 ]; then
	FS_CUSTOMIZED_BASH_VERSION_SUPPORTED=true
fi

if ! $FS_CUSTOMIZED_BASH_VERSION_SUPPORTED; then
	echo "WARNING: Bash version not supported." >&2
	echo "This script requires Bash 4.3 or later." >&2
fi

# The StackOverflow-recommended way to detect whether this script is being sourced (requires Bash >= 4.3)
# if ! [ "x${FUNCNAME[0]}" = "xsource" ]; then

# MSYS2 way
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
	echo "ERROR: Directly running this script is not supported." >&2
	echo "Please source this file instead: \". $0\"" >&2
	unset FS_CUSTOMIZED_BASH_VERSION_SUPPORTED
	return 1 2> /dev/null || exit 1
fi

if ! $FS_CUSTOMIZED_BASH_VERSION_SUPPORTED; then
	unset FS_CUSTOMIZED_BASH_VERSION_SUPPORTED
	return 1 2> /dev/null || exit 1
fi

# From this point on, we know the script is being sourced.
unset FS_CUSTOMIZED_BASH_VERSION_SUPPORTED

FS_CUSTOMIZED_BASH_ROOT="$(dirname "${BASH_SOURCE[0]}")"

if [ -r "${FS_CUSTOMIZED_BASH_ROOT}/conf.fsbash" ]; then
	. "${FS_CUSTOMIZED_BASH_ROOT}/conf.fsbash"
else
	echo "${FS_CUSTOMIZED_BASH_ROOT}/conf.fsbash doesn't exist. This is the core configuration file of FsBash. Exiting." >&2
	return 1
fi

# utility logs

Fs_Customized_Bash_log()
{
	local color="$FS_CUSTOMIZED_BASH_COLOR_LOG"
	local tostderr=false
	case "$1" in
		"warn")
			color="$FS_CUSTOMIZED_BASH_COLOR_WARN"
			tostderr=true
			shift
			;;
		"error")
			color="$FS_CUSTOMIZED_BASH_COLOR_ERROR"
			tostderr=true
			shift
			;;
		*)
			;;
	esac

	# "`echo $@`" is preserved on purpose - word splitting and quote expansion are applied
	local contents="$(echo $@)"
	if $tostderr; then
		echo -e "$color""$contents""$FS_CUSTOMIZED_BASH_COLOR_CLEAR" >&2
	else
		echo -e "$color""$contents""$FS_CUSTOMIZED_BASH_COLOR_CLEAR"
	fi
}

Fs_Customized_Bash_log "${FS_CUSTOMIZED_BASH_MAGIC} ${FS_CUSTOMIZED_BASH_VERSION}"

# TODO: replace < <(some_process) with "$(some_process)": < <(some_process) seems too ugly

if [ -d "${FS_CUSTOMIZED_BASH_ROOT}/public" ]; then
	while IFS= read -d '' FS_CUSTOMIZED_BASH_PUBLIC; do
		Fs_Customized_Bash_log "Sourcing public file $(basename "${FS_CUSTOMIZED_BASH_PUBLIC}")"
		. "${FS_CUSTOMIZED_BASH_PUBLIC}"
	done < <(find "${FS_CUSTOMIZED_BASH_ROOT}/public" -type f -not -type d -name '[0-9]*' -print0 | sort -z)
	unset FS_CUSTOMIZED_BASH_PUBLIC
fi

if [ -d "${FS_CUSTOMIZED_BASH_ROOT}/private" ]; then
	while IFS= read -d '' FS_CUSTOMIZED_BASH_PRIVATE; do
		Fs_Customized_Bash_log "Sourcing private file $(basename "${FS_CUSTOMIZED_BASH_PRIVATE}")"
		. "${FS_CUSTOMIZED_BASH_PRIVATE}"
	done < <(find "${FS_CUSTOMIZED_BASH_ROOT}/private" -type f -not -type d -name '[0-9]*' -print0 | sort -z)
	unset FS_CUSTOMIZED_BASH_PRIVATE
fi

Fs_Customized_Bash_log "${FS_CUSTOMIZED_BASH_MAGIC} ${FS_CUSTOMIZED_BASH_VERSION} load complete!"

unset Fs_Customized_Bash_log
unset FS_CUSTOMIZED_BASH_ROOT

return 0
