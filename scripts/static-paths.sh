# Sourced by the scripts that check the web image. Expects $base (the site's
# address) and $entries (a file to write).
# tool/version_web_build.dart moves the build's files to
# /static/<group>-<hash>/; only the pages and flutter_bootstrap.js know where.
read_entries() {
  curl -sSf "$base/login" "$base/" "$base/flutter_bootstrap.js" > "$entries"
}
folder() { # <group>
  grep -oh "/static/$1-[0-9a-f]\{12\}/" "$entries" | sort -u
}
at() { # <path in the build>: its address
  local group
  case "$1" in
    canvaskit/*) group=engine ;;
    assets/*) group=assets ;;
    main.dart.*) group=app ;;
    boot.js | splash*) group=shell ;;
    landing/*.js | landing/*.css) group=landing ;;
    *) echo "$base/$1"; return ;;
  esac
  echo "$base$(folder "$group")$1"
}
