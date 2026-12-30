#!/bin/sh
# link.sh <from> <to> <address of to>...   makes or renews one link of T3: agents on <from> reach the threads of <to>
#
# <from> and <to> are the words by which ssh gets there from here, or "here" for this computer. With more than one address T3
# tries them in their order. A link that is good for 10 more days stays as it is. The code that T3 gives for it goes from one
# computer to the other through a pipe, and is neither printed nor written to a file. T3 reads it from a pipe too, but not for a
# link that has not ended yet, nor with more than one address: there it stands among the words of the command t3 on <from>, which
# the other users of that computer can read for the seconds in which it runs. It is good once, and for 5 minutes.

dir=$(cd "$(dirname "$0")" && pwd) || exit 1
. "$dir/read-links.sh"
. "$dir/../../programs/machines.sh"
stop() { echo "$1" >&2; exit 1; }

[ $# -ge 3 ] || stop 'Type: sh link.sh <from> <to> <address of to>. <from> and <to> are the words by which ssh gets there, or "here"'
from=$1 to=$2 address=$3
for word in "$from" "$to"; do
  case $word in '' | -* | *[!A-Za-z0-9._@-]*) stop "\"$word\" is no word for ssh" ;; esac
done
[ "$from" != "$to" ] || stop "$from needs no link to itself"
near=$from there=$to
[ "$from" != here ] || near="this computer"
[ "$to" != here ] || there="this computer"
shift 2
for word; do
  case $word in
    *[!A-Za-z0-9.:/_-]*) stop "\"$word\" is no address" ;;
    http://?* | https://?*) ;;
    *) stop "\"$word\" is no address. Write it with https://" ;;
  esac
done
shift
others=
for word; do others="$others --url $word"; done

# Inside a git copy T3 looks for the server of that copy. On a Mac the app keeps the command that fits it.
t3='cd ~ || exit 1; t=$HOME/.t3/bin/t3; [ "$(uname -s)" = Darwin ] && [ -x "$t" ] || t=$HOME/.local/bin/t3; [ -x "$t" ] || t=t3; '

# ask <seconds> <computer> <what it runs behind $t3>. Ends with 143 when it had to be stopped. All of it is "exec", or what is
# stopped would leave the program behind, and that keeps the pipe open. Ends with 111 when ssh would start a virtual machine.
ask() {
  if [ "$2" != here ]; then
    state=$(machine "$2")
    case $state in
      off) printf '%s is off, and nothing here starts it' "$2"; return 111 ;;
      unclear) printf 'nobody can tell whether %s runs, so it counts as off, and nothing here starts it' "$2"; return 111 ;;
    esac
  fi
  {
    if [ "$2" = here ]; then exec sh -c "$t3$3"; else exec ssh -o BatchMode=yes -o ConnectTimeout=10 "$2" "sh -c '$t3$3'"; fi <&3 &
    asked=$!
    (
      trap 'kill $sleeps; exit 0' TERM
      sleep "$1" &
      sleeps=$!
      wait $sleeps
      kill $asked
    ) >/dev/null 2>&1 3<&- &
    watches=$!
    wait $asked 2>/dev/null
    ended=$?
    kill $watches 2>/dev/null
    wait $watches 2>/dev/null
    return $ended
  } 3<&0
}

code=
# why <how it ended> <computer> <what it was asked for>, out of $said
why() {
  if [ "$2" = here ]; then set -- "$1" "this computer" "$3"; fi
  case $1 in
    111) stop "Nothing was linked: $said. When it runs, type this again" ;;
    143) stop "$2 has not answered in time, when asked $3. Nothing was linked" ;;
    255) stop "ssh does not reach $2: $(printf '%s\n' "$said" | tail -n 1). Nothing was linked" ;;
    127) stop "There is no T3 on $2. Nothing was linked" ;;
  esac
  case $said in *"No running T3"*) stop "T3 does not run on $2. Start it there, then type this again" ;; esac
  # An answer that repeats the code stays untold.
  [ -z "$code" ] || case $said in *"$code"*) said= ;; esac
  # What it says stands under the word ERROR, and its log may come before that.
  stop "T3 on $2 refused, when asked $3. It says: $(printf '%s\n' "$said" | awk '
    { sub(/^[ \t]+/, "") }
    # With --from the reason stands behind the address.
    sub(/^https?:\/\/[^ ]*: /, "") { sub(/^failed: /, ""); of_link = $0 }
    $0 == "ERROR" { told = ""; next }
    told == "" { told = $0 }
    END { print (of_link == "" ? told : of_link) }')"
}

work=$(mktemp -d) || exit 1
trap 'rm -rf "${work:?}"' EXIT
trap 'exit 1' HUP INT TERM

# T3 itself waits up to 10 seconds there for a linked computer that is off.
said=$(ask 20 "$from" 'exec "$t" environment list --json' 2>&1 </dev/null) || why $? "$from" "for its links"
# ssh and the files that a shell reads may say something before it.
printf '%s\n' "$said" | sed -n '/^\[/,$p' > "$work/links.json"
row=$(links_of "$dir/../../programs/json.awk" "$work/links.json" "$to=$address" "" 10)
tab=$(printf '\t')
IFS=$tab read -r state _ _ ends _ access <<END
$row
END
case $state in
  good) echo "The link from $near to $there is good until $ends, so nothing was changed"; exit 0 ;;
  missing | expired | ends | unreachable) ;;
  *) stop "T3 on $near lists its links in a form that is not known here. Nothing was linked" ;;
esac
# A renewed link may do no more than before.
case $access in [a-z]*) ;; *) access=full-access ;; esac
case $access in *[!a-z-]*) access=full-access ;; esac

label=$from
[ "$from" != here ] || label=$(uname -n | sed 's/[^A-Za-z0-9._-]//g')
said=$(ask 10 "$to" "exec \"\$t\" pair --label \"$label\" --ttl 5m" 2>&1 </dev/null) || why $? "$to" "for a code"
code=$(printf '%s\n' "$said" | sed -n 's/^Token: //p' | tr -d '\r')
[ -n "$code" ] || stop "T3 on $there gave no code in a form that is known here. Nothing was linked"
if [ -z "$others" ] && { [ "$state" = missing ] || [ "$state" = expired ]; }; then
  said=$(printf '%s %s\n' "$address" "$code" | ask 20 "$from" "exec \"\$t\" environment link --from - --access $access" 2>&1) ||
    why $? "$from" "to link $address"
  case $said in *": already linked as "*)
    stop "T3 on $near is linked to $there already, at another address, so nothing was changed. t3 environment list there shows it. Write that address into links, or have the person end that link first" ;;
  esac
else
  said=$(printf '%s\n' "$code" | ask 20 "$from" "read -r code; exec \"\$t\" environment link $address$others --pairing-code \"\$code\" --access $access" 2>&1) ||
    why $? "$from" "to link $address"
fi
echo "Linked: agents on $near reach $there with $access$(printf '%s\n' "$said" | sed -n 's/^Linked .*\(, until [0-9-]*\).*/\1/p')"
