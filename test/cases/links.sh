# A plugin "shelf" on Attic that lays one link, ~/Shelf, to a folder of films.
shelf() {
  fleet
  export SHELL=/bin/sh
  put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "plugins": { "shelf": {} } }
END
  put Plugins/shelf/plugin.json <<'END'
{ "plugin": 1, "looks": true, "what": "The films at hand" }
END
  echo 'up() { link "~/films/Shelf" Shelf; }' | put Plugins/shelf/linux.sh
}

films() { mkdir -p "$BED/attic/films/Shelf"; echo reel > "$BED/attic/films/Shelf/one"; }
shelf_off() { swap Computers/Attic.json '"shelf": {}' ''; dock up Attic; }
leads() { is "$(readlink "$BED/attic/$1")" "$BED/attic/films/Shelf" "where $1 leads"; }
untouched() { is "$(cd "$BED/attic/films/Shelf" && ls -A && cat one)" "one
reel" "the films"; }

a_link_is_laid_checked_and_taken_off() { # case
  shelf
  dock plan Attic
  has "new      link ~/Shelf"
  dock up Attic
  has "shelf: laid the link ~/Shelf to ~/films/Shelf"
  leads Shelf
  # The target was not there yet. Now it is.
  films
  dock up Attic
  hasnt "shelf: "
  dock plan Attic
  has "stays    shelf"
  rm "$BED/attic/Shelf"
  dock check Attic
  has "the link ~/Shelf is gone"
  dock up Attic
  leads Shelf
  rm "$BED/attic/Shelf"
  ln -s films "$BED/attic/Shelf"
  dock check Attic
  has "~/Shelf does not lead where Loading Dock laid it"
  dock plan Attic
  has "other    link ~/Shelf"
  shelf_off
  has "shelf: left ~/Shelf, because somebody has changed it"
  is "$(readlink "$BED/attic/Shelf")" films "their link"
  untouched
}

a_link_moves_with_its_target_and_off_takes_only_the_link() { # case
  shelf
  films
  mkdir -p "$BED/attic/films/Other"
  dock up Attic
  swap Plugins/shelf/linux.sh films/Shelf films/Other
  dock up Attic
  is "$(readlink "$BED/attic/Shelf")" "$BED/attic/films/Other" "the new target"
  gone "$BED/attic/films/Shelf/Other"
  swap Plugins/shelf/linux.sh films/Other films/Shelf
  dock up Attic
  leads Shelf
  shelf_off
  [ ! -L "$BED/attic/Shelf" ] || wrong "the link is still there"
  untouched
}

the_same_link_is_taken_over_and_named_by_takes() { # case
  shelf
  films
  ln -s "$BED/attic/films/Shelf" "$BED/attic/Shelf"
  dock plan Attic
  has "takes    shelf: 1 thing stands here already and is the same"
  dock takes Attic
  has "link"
  has "~/Shelf"
  dock up Attic
  has "works    shelf"
  hasnt "laid the link"
  shelf_off
  has "shelf: deleted the link ~/Shelf"
  untouched
}

what_stands_in_the_place_of_a_link_needs_a_sign_and_comes_back() { # case
  shelf
  films
  for kind in folder file link; do
    case $kind in
      folder) mkdir "$BED/attic/Shelf"; echo mine > "$BED/attic/Shelf/notes" ;;
      file) echo mine > "$BED/attic/Shelf" ;;
      link) mkdir -p "$BED/attic/mine"; echo mine > "$BED/attic/mine/notes"; ln -s "$BED/attic/mine" "$BED/attic/Shelf" ;;
    esac
    before=$(cd "$BED/attic" && ls -lR Shelf mine 2>/dev/null | awk '{ $6 = $7 = $8 = "" } 1')
    dock plan Attic
    sign=$(signs)
    dock up Attic
    has "waits    shelf: On Attic ~/Shelf is there already"
    [ -n "$sign" ] || wrong "no sign for a $kind"
    dock up Attic "$sign"
    has "works    shelf"
    leads Shelf
    untouched
    swap Computers/Attic.json '"shelf": {}' ''
    dock up Attic
    has "put ~/Shelf back as it was before"
    case $kind in
      folder) is "$(cat "$BED/attic/Shelf/notes")" mine "the folder" ;;
      file) is "$(cat "$BED/attic/Shelf")" mine "the file" ;;
      link) is "$(readlink "$BED/attic/Shelf")" "$BED/attic/mine" "their link"; is "$(cat "$BED/attic/mine/notes")" mine "behind their link" ;;
    esac
    untouched
    rm -rf "$BED/attic/Shelf"
    swap Computers/Attic.json '"plugins": {  }' '"plugins": { "shelf": {} }'
  done
}

a_link_behind_a_linked_folder_is_left() { # case
  shelf
  films
  swap Plugins/shelf/linux.sh '" Shelf;' '" desk/Shelf;'
  mkdir -p "$BED/attic/old"
  ln -s "$BED/attic/films/Shelf" "$BED/attic/old/Shelf"
  ln -s "$BED/attic/old" "$BED/attic/desk"
  dock up Attic
  has "is the same already, but lies behind the link ~/desk"
  rm "$BED/attic/desk"
  dock up Attic
  leads desk/Shelf
  mv "$BED/attic/desk" "$BED/attic/moved"
  ln -s "$BED/attic/moved" "$BED/attic/desk"
  shelf_off
  has "shelf: left ~/desk/Shelf, because a link that was not there before leads there now"
  [ -L "$BED/attic/moved/Shelf" ] || wrong "the link behind a link is gone"
  untouched
}

a_cut_while_a_link_is_laid_is_mended_by_up() { # case
  linking() { shelf; films; }
  cuts linking 3
}

shelf_makes() { echo "up() { $1; }" > Plugins/shelf/linux.sh; }
shelf_again() { swap Computers/Attic.json '"plugins": {[^}]*}*' '"plugins": { "shelf": {} }'; }
# plan, and up with a yes to all that it shows a sign for.
agreed() { dock plan Attic; typed up Attic $(signs); }
notes_of() { echo "$BED/attic/.oma/loading-dock/data/$1"; }

nothing_is_deleted_or_written_through_a_link_that_came_later() { # case
  shelf
  echo ours | tee Plugins/shelf/one > Plugins/shelf/two
  body='lay "$PLUGIN/one" Shelf/one; fields Shelf/tape.json level 4; block Shelf/rc "TAPE=1"; item Shelf/tape.json reels 7'
  for how in moved copied by-hand older; do
    shelf_makes "$body"
    dock up Attic
    has "works    shelf"
    mkdir -p "$BED/attic/films"
    [ $how != older ] || rm "$(notes_of shelf)/folders"
    if [ $how = copied ]; then cp -R "$BED/attic/Shelf" "$BED/attic/films/Shelf"; else mv "$BED/attic/Shelf" "$BED/attic/films/Shelf"; fi
    before=$(cd "$BED/attic/films/Shelf" && cksum *)
    if [ $how = by-hand ]; then
      ln -s films/Shelf "$BED/attic/Shelf"
      # Nor is a new version written there.
      echo newer > Plugins/shelf/one
      dock up Attic
      has "waits    shelf: On Attic somebody has changed ~/Shelf/one"
      echo ours > Plugins/shelf/one
      shelf_makes ':'
    else shelf_makes 'link "~/films/Shelf" Shelf'
    fi
    agreed
    has "works    shelf"
    has "shelf: left ~/Shelf/one, because a link that was not there before leads there now"
    # In a file only our own lines go, and the file stays, though it was made for them.
    same "$(printf '%s\n' "$before" | grep ' one$')" "$(cd "$BED/attic/films/Shelf" && cksum one)" "what was $how"
    is "$(cd "$BED/attic/films/Shelf" && cat rc tape.json)" "{}" "what is left in the files, $how"
    ! grep -q "Shelf/" "$(notes_of shelf)/made" || wrong "it is still on the list"
    shelf_off
    is "$(ls "$BED/attic/films/Shelf" | paste -s -d ' ' -)" "one rc tape.json" "what was $how, after off"
    rm -rf "$BED/attic/films" "$BED/attic/Shelf"
    shelf_again
  done
}

our_own_folder_may_lie_behind_a_link_that_came_later() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" .oma/shelf/program/one; launcher one sh "$PROGRAM/one"'
  dock up Attic
  has "works    shelf"
  # As 0.0.15 left it, no way is noted.
  rm "$(notes_of shelf)/folders"
  mkdir "$BED/attic/dots"
  mv "$BED/attic/.oma" "$BED/attic/dots/oma"
  ln -s dots/oma "$BED/attic/.oma"
  echo newer > Plugins/shelf/one
  dock up Attic
  has "works    shelf"
  is "$(cat "$BED/attic/dots/oma/shelf/program/one")" newer "the program behind the link"
  shelf_off
  gone "$BED/attic/dots/oma/shelf/program/one"
}

what_has_no_way_back_is_told_and_stays_kept() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  echo mine | put "$BED/attic/Shelf/one"
  dock plan Attic
  dock up Attic $(signs)
  has "works    shelf"
  rm -r "$BED/attic/Shelf"
  echo "a file by now" > "$BED/attic/Shelf"
  everything_goes
  dock plan Attic
  dock up Attic
  hasnt "parameter"
  is "$(cat "$BED/attic/Shelf")" "a file by now" "what stands there now"
  grep -rqx mine "$BED/attic/.oma" || wrong "the first file is nowhere"
}

a_link_of_another_plugin_leads_nothing_of_ours_astray() { # case
  shelf
  echo '{ "plugin": 1, "looks": true, "what": "Notes on the films" }' | put Plugins/notes/plugin.json
  echo ours > Plugins/notes/one
  echo 'up() { lay "$PLUGIN/one" Shelf/one; }' > Plugins/notes/linux.sh
  swap Computers/Attic.json '"shelf": {}' '"notes": {}'
  dock up Attic
  mkdir "$BED/attic/films"
  mv "$BED/attic/Shelf" "$BED/attic/films/Shelf"
  swap Computers/Attic.json '"notes": {}' '"shelf": {}, "notes": {}'
  dock up Attic
  has "works    shelf, notes"
  # Gone behind the link, it is written there only after a yes.
  rm "$BED/attic/films/Shelf/one"
  dock up Attic
  has "~/Shelf/one would now be written behind the link ~/Shelf, which was not there when Loading Dock laid it"
  gone "$BED/attic/films/Shelf/one"
  agreed
  has "works    shelf, notes"
  there "$BED/attic/films/Shelf/one"
  # That yes makes it ours there.
  swap Computers/Attic.json ', "notes": {}' ''
  dock up Attic
  gone "$BED/attic/films/Shelf/one"
  leads Shelf
}

a_folder_comes_back_whole_also_when_something_in_it_was_kept_before() { # case
  shelf
  films
  echo ours > Plugins/shelf/one
  echo mine | put "$BED/attic/Shelf/one"
  echo two > "$BED/attic/Shelf/two"
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  agreed
  has "works    shelf"
  shelf_makes 'link "~/films/Shelf" Shelf'
  agreed
  leads Shelf
  # A second yes: that one does not come back, and is laid where the person finds it.
  rm "$BED/attic/Shelf"
  mkdir "$BED/attic/Shelf"
  echo three > "$BED/attic/Shelf/three"
  dock plan Attic
  has "comes back, and not this. This is then laid into ~/.oma/shelf/data/before"
  typed up Attic $(signs)
  leads Shelf
  shelf_off
  is "$(cd "$BED/attic/Shelf" && cat *)" "mine
two" "the folder that came back"
  has "lies in ~/.oma/shelf/data/before$BED/attic/Shelf"
  is "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/Shelf/three")" three "what the second yes replaced"
  untouched
}

what_a_later_yes_replaced_is_never_deleted() { # case
  shelf
  body='lay "$PLUGIN/one" .one; fields .tape.json level 4; block .rc "TAPE=1"'
  echo ours > Plugins/shelf/one
  shelf_makes "$body"
  for turn in 1 2 3; do
    echo "mine $turn" > "$BED/attic/.one"
    echo "{ \"level\": 1$turn }" > "$BED/attic/.tape.json"
    printf '# >>> loading-dock: shelf >>>\nTAPE=1%s\n# <<< loading-dock: shelf <<<\n' $turn > "$BED/attic/.rc"
    dock plan Attic
    [ $turn = 1 ] || is "$(printf '%s\n' "$said" | grep -c 'and not this')" 3 "the words before yes $turn"
    typed up Attic $(signs)
    has "works    shelf"
  done
  # An older Loading Dock kept them so.
  mkdir -p "$(notes_of shelf)/before/later/files$BED/attic"
  echo older > "$(notes_of shelf)/before/later/files$BED/attic/.one"
  shelf_off
  is "$(cat "$BED/attic/.one")" "mine 1" "the first file"
  is "$(tr -d ' \n' < "$BED/attic/.tape.json")" '{"level":11}' "the first field"
  is "$(grep -c TAPE=11 "$BED/attic/.rc")" 1 "the first block"
  kept=$(cd "$BED/attic/.oma/shelf/data" && find . -type f -exec sh -c 'for one; do cat "$one"; echo; done' sh {} +)
  for one in "mine 2" "mine 3" 12 13 TAPE=12 TAPE=13 older; do
    case "
$kept
" in *"
$one
"*) ;; *) wrong "lost: $one" ;; esac
  done
  is "$(printf '%s\n' "$said" | grep -c 'what a yes replaced.* lies in ~/.oma/shelf/data/before')" 7 "how many off names"
}

a_place_moves_between_a_folder_and_something_in_it() { # case
  shelf
  films
  echo ours > Plugins/shelf/one
  for words in 'link "~/films/Shelf"' 'lay "$PLUGIN/one"'; do
    for round in 1 2; do
      shelf_makes "$words Shelf/deep/films"
      [ $round = 1 ] || rm -rf "$BED/attic/Shelf"
      agreed
      has "works    shelf"
      [ -e "$BED/attic/Shelf/deep/films" ] || wrong "$words does not stand in the folder"
      shelf_makes "$words Shelf"
      case $words in lay*) rm -rf "$BED/attic/Shelf" ;; esac
      agreed
      has "works    shelf"
      [ ! -d "$BED/attic/Shelf" ] || [ -L "$BED/attic/Shelf" ] || wrong "$words does not stand in the place of the folder"
      dock up Attic
      hasnt "shelf: "
    done
    # Back, with nothing moved by hand.
    shelf_makes "$words Shelf/deep/films"
    dock up Attic
    has "works    shelf"
    untouched
    shelf_off
    rm -rf "$BED/attic/Shelf"
    shelf_again
  done
}

from_a_link_to_files() {
  shelf
  films
  echo theirs > "$BED/attic/films/Shelf/notes"
  echo ours > Plugins/shelf/notes
  typed plan Attic
  typed up Attic
  shelf_makes 'lay "$PLUGIN/notes" Shelf/notes; fields Shelf/tape.json level 4'
}

what_a_link_led_to_is_not_written_when_files_take_its_place() { # case
  from_a_link_to_files
  dock plan Attic
  hasnt "other   "
  dock up Attic
  has "works    shelf"
  hasnt "somebody has changed"
  [ ! -L "$BED/attic/Shelf" ] || wrong "the link still stands"
  is "$(cat "$BED/attic/Shelf/notes")" ours "the new file"
  is "$(cd "$BED/attic/films/Shelf" && cat *)" "theirs
reel" "the films"
}

a_cut_while_files_take_the_place_of_a_link_is_mended() { # case
  cuts from_a_link_to_files 3
}

behind_a_link_from_before() {
  shelf
  echo ours > Plugins/shelf/one
  mkdir "$BED/attic/dots"
  ln -s dots "$BED/attic/desk"
  shelf_makes 'lay "$PLUGIN/one" desk/one; fields desk/new/tape.json level 4 speed 7; block desk/rc "TAPE=1"; item desk/more/tape.json reels 7; link films desk/films'
}

a_link_from_before_is_followed_also_after_a_cut() { # case
  cuts behind_a_link_from_before 6
  behind_a_link_from_before
  dock up Attic
  # An older Loading Dock has noted no way.
  rm "$(notes_of shelf)/folders"
  echo newer > Plugins/shelf/one
  swap Plugins/shelf/linux.sh 'level 4' 'level 5'
  dock up Attic
  has "works    shelf"
  is "$(cat "$BED/attic/dots/one")" newer "the file"
  shelf_off
  is "$(find "$BED/attic/dots" ! -type d)" "" "what stays"
}

odd_folder() {
  shelf
  films
  echo ours > Plugins/shelf/one
  mkdir -p "$BED/attic/Shelf/cache/mod"
  echo mine | tee "$BED/attic/Shelf/notes" > "$BED/attic/Shelf/cache/mod/code"
  ln -s ../films/Shelf/one "$BED/attic/Shelf/out"
  ln -s nowhere "$BED/attic/Shelf/broken"
  chmod 555 "$BED/attic/Shelf/cache/mod" "$BED/attic/Shelf/cache" "$BED/attic/Shelf"
}

a_folder_with_links_and_read_only_folders_makes_way_and_comes_back() { # case
  odd_folder
  before=$(cd "$BED/attic" && ls -lR Shelf)
  agreed
  has "works    shelf"
  leads Shelf
  shelf_off
  has "put ~/Shelf back as it was before"
  same "$before" "$(cd "$BED/attic" && ls -lR Shelf)" "the folder"
  gone "$(notes_of shelf)"
  untouched
  # What nobody can keep has no sign and a true reason.
  chmod -R u+w "$BED/attic/Shelf"
  mkfifo "$BED/attic/Shelf/pipe"
  shelf_again
  dock plan Attic
  has "~/Shelf/pipe is a socket, a pipe or a device, which nobody can keep"
  is "$(signs)" "" "the signs"
  rm "$BED/attic/Shelf/pipe"
  chmod -R u+w "$BED/attic"
}

a_link_never_leads_to_itself() { # case
  shelf
  ln -s . "$BED/attic/alias"
  mkdir -p "$BED/attic/Shelf"
  echo mine > "$BED/attic/Shelf/notes"
  for target in "~/alias/Shelf" "~/alias/Shelf/films" "~/Shelf"; do
    shelf_makes "link \"$target\" Shelf"
    agreed
    has "broken   shelf: no link can be laid from \"Shelf\" to \"$target\""
    is "$(cat "$BED/attic/Shelf/notes")" mine "the folder"
  done
  rm -r "$BED/attic/Shelf"
  shelf_makes 'link "~/alias/Shelf" Shelf'
  dock up Attic
  has "no link can be laid"
  [ ! -L "$BED/attic/Shelf" ] || wrong "it leads to itself"
  # On a Mac other capitals are the same name.
  swap Computers/Attic.json linux macos
  echo 'up() { link "~/alias/sHELF" Shelf; }' > Plugins/shelf/mac.sh
  dock up Attic
  has "no link can be laid"
}

in_place_of_a_folder() {
  one_agent
  shelf
  films
  echo ours > Plugins/shelf/one
  echo mine | put "$BED/attic/Shelf/one"
  echo two > "$BED/attic/Shelf/two"
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  typed plan Attic
  typed up Attic $(signs)
  shelf_makes 'link "~/films/Shelf" Shelf'
  [ -z "$1" ] || {
    typed plan Attic
    typed up Attic $(signs)
    rm "$BED/attic/Shelf"
    echo three > "$BED/attic/Shelf"
    typed plan Attic
    typed up Attic $(signs)
    swap Computers/Attic.json '"shelf": {}' ''
  }
  typed plan Attic
}

cut_in_place() {
  export CUT=$1
  typed up Attic $(signs)
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  agreed
  [ ! -d "$(notes_of shelf)" ] || leads Shelf
  untouched
  shelf_off
  is "$(cat "$BED/attic/Shelf/one" "$BED/attic/Shelf/two" | paste -s -d , -)" "mine,two" "the folder after a cut at $1"
  [ -z "$2" ] || is "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/Shelf")" three "what a later yes replaced, after a cut at $1"
  gone "$(notes_of shelf)"
}

cut_aside() { cut_in_place "$1" later; }

a_cut_while_a_link_takes_the_place_of_a_folder_loses_nothing() { # case
  moments in_place_of_a_folder cut_in_place 8
}

a_cut_while_what_a_later_yes_replaced_is_laid_aside_loses_nothing() { # case
  moments in_place_of_a_folder cut_aside 8 later
}

what_cannot_be_laid_aside_whole_stays_kept() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" .one'
  echo first > "$BED/attic/.one"
  agreed
  long_text > "$BED/attic/.one"
  agreed
  swap Computers/Attic.json '"shelf": {}' ''
  dock plan Attic
  limited up Attic
  has "could not lay what stood there before into"
  has "broken   shelf: it had to go, and is not taken off whole"
  dock up Attic
  has "shelf: gone"
  is "$(cat "$BED/attic/.one")" first "the first file"
  same "$(long_text)" "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/.one")" "the long file"
}
