# Sourced by the scripts that check the web image. Expects $base (the site's
# address) and $entries (a file to write).
# tool/version_web_build.dart moves the build's files to
# /static/<group>-<hash>/; only the pages and flutter_bootstrap.js know where.
read_entries() {
  curl -sSf "$base/login" "$base/" "$base/flutter_bootstrap.js" > "$entries"
}
folder() { # <group>
  local group=$1
  grep -oh "/static/$group-[0-9a-f]\{12\}/" "$entries" | sort -u
}
at() { # <path in the build>: its address
  local path=$1 group
  case "$path" in
    canvaskit/*) group=engine ;;
    assets/*) group=assets ;;
    main.dart.*) group=app ;;
    boot.js | splash*) group=shell ;;
    landing/*.js | landing/*.css) group=landing ;;
    *) echo "$base/$path"; return ;;
  esac
  echo "$base$(folder "$group")$path"
}
