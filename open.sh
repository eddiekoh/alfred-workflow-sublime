#!/bin/bash
# usage: open.sh clipboard | front
export LANG=en_US.UTF-8
app="${sublime_app:-Sublime Text}"

# The workflow icon is taken from the installed Sublime Text the first time a command opens it
set_icon() {
	[ -f icon.png ] && return
	for base in /Applications "$HOME/Applications"; do
		contents="$base/$app.app/Contents"
		[ -d "$contents" ] || continue
		icns=$(defaults read "$contents/Info" CFBundleIconFile 2>/dev/null) || return
		sips -s format png -Z 256 "$contents/Resources/${icns%.icns}.icns" --out icon.png >/dev/null 2>&1
		return
	done
}

sublime() { set_icon; open -a "$app" "$@" || echo "Could not open $app"; }

open_clipboard() {
	dir="${alfred_workflow_cache:-${TMPDIR:-/tmp}/alfred-sublime}"
	umask 077
	mkdir -p "$dir"
	# Clipboard copies older than a day are removed, so they don't pile up
	find "$dir" -name 'clipboard-*.txt' -mtime +0 -delete 2>/dev/null
	file="$dir/clipboard-$(date +%Y%m%d-%H%M%S)-$$.txt"
	pbpaste > "$file"
	if [ ! -s "$file" ]; then
		rm -f "$file"
		echo "Clipboard has no text"
		return
	fi
	sublime "$file"
}

# Selected items, one per line. With no selection: the folder shown in the front window
finder_paths() {
	osascript <<'OSA'
tell application "Finder"
	set sel to selection as alias list
	if sel is {} then
		if (count of Finder windows) is 0 then
			set sel to {desktop as alias}
		else
			set sel to {(target of front Finder window) as alias}
		end if
	end if
end tell
set out to ""
repeat with p in sel
	set out to out & POSIX path of p & linefeed
end repeat
return out
OSA
}

bloom_paths() {
	osascript <<'OSA'
tell application "Bloom"
	set sel to selection of front window
	set hfs to {}
	repeat with i from 1 to (length of sel)
		set end of hfs to (item i of sel) as text
	end repeat
	if hfs is {} then return rootPath of front window as text
end tell
set out to ""
repeat with p in hfs
	set out to out & POSIX path of (contents of p) & linefeed
end repeat
return out
OSA
}

open_front() {
	# Ask AppKit for the front app's bundle id (needs no extra permission)
	id=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier.js')

	# An unticked app is ignored: nothing happens
	case "$id" in
	com.apple.finder)
		[ "${use_finder:-1}" = "1" ] || return 0
		source=Finder; out=$(finder_paths) ;;
	com.asiafu.Bloom)
		[ "${use_bloom:-1}" = "1" ] || return 0
		source=Bloom; out=$(bloom_paths) ;;
	*)
		echo "Front app is ${id:-unknown}, not Finder or Bloom"
		return ;;
	esac || { echo "Could not read from $source. Check Privacy & Security > Automation"; return; }

	paths=()
	while IFS= read -r p; do
		[ -n "$p" ] && paths+=("$p")
	done <<< "$out"
	if [ ${#paths[@]} -eq 0 ]; then
		echo "Nothing to open from $source"
		return
	fi
	sublime "${paths[@]}"
}

case "$1" in
clipboard) open_clipboard ;;
front) open_front ;;
esac
