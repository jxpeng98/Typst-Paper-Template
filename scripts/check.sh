#!/usr/bin/env bash
set -euo pipefail

BUILD_DIR=".build"
CI_MODE=0
PNG_DIR=""
DIFF_REF=""

usage() {
  cat <<'EOF'
Usage: bash scripts/check.sh [--ci] [--png DIR] [--diff REF]

Options:
  --ci        Tolerate only Typst "unknown font family" warnings.
  --png DIR   Also render every page to DIR/<doc>-<page>.png at 144 ppi.
  --diff REF  Render REF (via git archive) and the working tree, compare pages
              with ImageMagick compare -metric AE, and write diffs to .build/diff/.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --ci)
      CI_MODE=1
      shift
      ;;
    --png)
      if [ $# -lt 2 ]; then
        printf 'error: --png requires a directory argument\n' >&2
        exit 2
      fi
      PNG_DIR="$2"
      shift 2
      ;;
    --diff)
      if [ $# -lt 2 ]; then
        printf 'error: --diff requires a git ref argument\n' >&2
        exit 2
      fi
      DIFF_REF="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'error: unknown argument: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ ! -f "typst.toml" ]; then
  printf 'error: scripts/check.sh must be run from the repository root\n' >&2
  exit 2
fi

if ! command -v typst >/dev/null 2>&1; then
  printf 'error: typst is not installed or not in PATH\n' >&2
  exit 1
fi

# Read a string field strictly from the [package] table (typst.toml also has [template].entrypoint).
toml_package_value() {
  local file="$1"
  local key="$2"
  awk -v k="$key" '
    /^\[package\][[:space:]]*$/ { in_pkg = 1; next }
    /^\[/ { in_pkg = 0 }
    in_pkg && $0 ~ "^[[:space:]]*" k "[[:space:]]*=" {
      val = $0
      sub(/^[^=]*=[[:space:]]*"/, "", val)
      sub(/".*$/, "", val)
      print val
      exit
    }
  ' "$file"
}

stage_local_package() {
  local tree_dir="$1"
  local pkg_dir="$2"
  local toml="$tree_dir/typst.toml"
  local pkg_name pkg_version pkg_entrypoint

  pkg_name=$(toml_package_value "$toml" "name")
  pkg_version=$(toml_package_value "$toml" "version")
  pkg_entrypoint=$(toml_package_value "$toml" "entrypoint")

  if [ -z "$pkg_name" ] || [ -z "$pkg_version" ] || [ -z "$pkg_entrypoint" ]; then
    printf 'error: failed to read name/version/entrypoint from %s\n' "$toml" >&2
    return 1
  fi

  local dest="$pkg_dir/preview/$pkg_name/$pkg_version"
  rm -rf "$pkg_dir"
  mkdir -p "$dest"
  cp "$tree_dir/$pkg_entrypoint" "$toml" "$dest/"
  cp -R "$tree_dir/template" "$dest/template"
}

# Variant specs for tests/options.typ: "<doc_name>|<key=val ...>"
OPTIONS_VARIANTS=(
  "options|"
  "options-inline|maketitle=false"
  "options-compact|preset=compact"
  "options-relaxed|preset=relaxed"
  "options-10pt|fontsize=10pt"
  "options-12pt|fontsize=12pt"
  "options-single|line-spacing=single"
  "options-onehalf|line-spacing=onehalf"
  "options-double|line-spacing=double"
  "options-letter|paper=us-letter"
  "options-draft|draft-note=true"
  "options-inline-draft|maketitle=false draft-note=true"
  "options-richmeta|rich-meta=true"
  "options-plain-table|table-style=plain"
  "options-bib-inline|bibliography-pagebreak=false"
  "options-inline-bib-break|maketitle=false bibliography-pagebreak=true"
  "options-linenumbers|line-numbers=true"
  "options-shorttitle|short-title=true"
  "options-inline-manuscript|maketitle=false line-numbers=true short-title=true"
  "options-noindent|first-line-indent=0em"
  "options-heading-none|heading-numbering=none"
  "options-heading-roman|heading-numbering=I.A"
  "options-custom-header|maketitle=false header=custom body-start-gap=0pt bibliography-pagebreak=true post-page=true"
  "options-header-none|short-title=true header=none"
  "options-region-narrow|lang=en region=GB narrow-table=true"
)

PASS_COUNT=0
FAIL_COUNT=0

run_typst_checked() {
  local label="$1"
  shift
  local err_log="$BUILD_DIR/typst-stderr.log"
  : > "$err_log"

  local rc=0
  NO_COLOR=1 typst "$@" 2>"$err_log" || rc=$?

  if [ "$rc" -ne 0 ]; then
    printf 'FAIL [%s]: typst exited with status %d\n' "$label" "$rc" >&2
    cat "$err_log" >&2
    FAIL_COUNT=$((FAIL_COUNT + 1))
    return 1
  fi

  if [ -s "$err_log" ]; then
    local total_warnings disallowed_warnings
    total_warnings=$(awk '/^warning:/ { n++ } END { print n + 0 }' "$err_log")
    disallowed_warnings=$(awk '/^warning:/ && $0 !~ /^warning: unknown font family:/ { n++ } END { print n + 0 }' "$err_log")

    if [ "$CI_MODE" -eq 1 ]; then
      if [ "$disallowed_warnings" -gt 0 ] || [ "$total_warnings" -eq 0 ]; then
        printf 'FAIL [%s]: disallowed warning or diagnostic\n' "$label" >&2
        cat "$err_log" >&2
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 1
      fi
      printf 'PASS [%s] (ci: ignored %d unknown-font warning(s))\n' "$label" "$total_warnings"
    else
      printf 'FAIL [%s]: warnings are not allowed without --ci\n' "$label" >&2
      cat "$err_log" >&2
      FAIL_COUNT=$((FAIL_COUNT + 1))
      return 1
    fi
  else
    printf 'PASS [%s]\n' "$label"
  fi

  PASS_COUNT=$((PASS_COUNT + 1))
  return 0
}

compile_one() {
  local mode="$1"      # pdf | png
  local doc_name="$2"
  local input_file="$3"
  local root_dir="$4"
  local out_dir="$5"
  local pkg_dir="$6"   # empty unless local package path is needed
  local inputs_str="$7"

  local args=("compile" "--root" "$root_dir")
  if [ -n "$pkg_dir" ]; then
    args+=("--package-path" "$pkg_dir")
  fi

  if [ -n "$inputs_str" ]; then
    local kv
    for kv in $inputs_str; do
      args+=("--input" "$kv")
    done
  fi

  local out_path label
  if [ "$mode" = "pdf" ]; then
    out_path="$out_dir/$doc_name.pdf"
    label="$doc_name (pdf)"
  else
    rm -f "$out_dir/$doc_name"-[0-9]*.png
    args+=("--format" "png" "--ppi" "144")
    out_path="$out_dir/$doc_name-{p}.png"
    label="$doc_name (png)"
  fi

  args+=("$input_file" "$out_path")
  run_typst_checked "$label" "${args[@]}" || true
}

compile_tree() {
  local tree_dir="$1"
  local mode="$2"
  local out_dir="$3"
  local pkg_dir="$4"

  mkdir -p "$out_dir"
  stage_local_package "$tree_dir" "$pkg_dir"

  local f base
  for f in "$tree_dir"/example*.typ; do
    [ -e "$f" ] || continue
    base=$(basename "$f" .typ)
    compile_one "$mode" "$base" "$f" "$tree_dir" "$out_dir" "" ""
  done

  if [ -f "$tree_dir/template/main.typ" ]; then
    compile_one "$mode" "template-main" "$tree_dir/template/main.typ" "$tree_dir/template" "$out_dir" "$pkg_dir" ""
  fi

  if [ -d "$tree_dir/tests" ]; then
    for f in "$tree_dir"/tests/*.typ; do
      [ -e "$f" ] || continue
      base=$(basename "$f" .typ)
      if [ "$base" = "options" ]; then
        local spec var_name var_inputs
        for spec in "${OPTIONS_VARIANTS[@]}"; do
          var_name="${spec%%|*}"
          var_inputs="${spec#*|}"
          compile_one "$mode" "$var_name" "$f" "$tree_dir" "$out_dir" "" "$var_inputs"
        done
      else
        compile_one "$mode" "$base" "$f" "$tree_dir" "$out_dir" "" ""
      fi
    done
  fi
}

compare_trees() {
  local ref_png_dir="$1"
  local cur_png_dir="$2"
  local diff_dir="$3"

  local magick_mode=""
  if command -v magick >/dev/null 2>&1; then
    magick_mode="im7"
  elif command -v compare >/dev/null 2>&1 && command -v identify >/dev/null 2>&1; then
    magick_mode="im6"
  else
    printf 'error: ImageMagick (magick) is required for --diff\n' >&2
    exit 1
  fi

  rm -rf "$diff_dir"
  mkdir -p "$diff_dir"

  local page_list="$BUILD_DIR/diff-pages.list"
  {
    (cd "$ref_png_dir" && for f in *.png; do [ -e "$f" ] && printf '%s\n' "$f"; done)
    (cd "$cur_png_dir" && for f in *.png; do [ -e "$f" ] && printf '%s\n' "$f"; done)
  } | LC_ALL=C sort -u > "$page_list"

  local changed_log="$BUILD_DIR/diff-changed.list"
  local added_log="$BUILD_DIR/diff-added.list"
  local removed_log="$BUILD_DIR/diff-removed.list"
  : > "$changed_log"
  : > "$added_log"
  : > "$removed_log"

  local unchanged_count=0 changed_count=0 added_count=0 removed_count=0
  local page ref_p cur_p diff_p ae_out ae_val cmp_rc dim_ref dim_cur

  while IFS= read -r page; do
    [ -n "$page" ] || continue
    ref_p="$ref_png_dir/$page"
    cur_p="$cur_png_dir/$page"
    diff_p="$diff_dir/$page"

    if [ ! -e "$ref_p" ]; then
      printf '%s\n' "$page" >> "$added_log"
      added_count=$((added_count + 1))
    elif [ ! -e "$cur_p" ]; then
      printf '%s\n' "$page" >> "$removed_log"
      removed_count=$((removed_count + 1))
    else
      if [ "$magick_mode" = "im7" ]; then
        ae_out=$(magick compare -metric AE "$ref_p" "$cur_p" "$diff_p" 2>&1) && cmp_rc=0 || cmp_rc=$?
        dim_ref=$(magick identify -format '%wx%h' "$ref_p")
        dim_cur=$(magick identify -format '%wx%h' "$cur_p")
      else
        ae_out=$(compare -metric AE "$ref_p" "$cur_p" "$diff_p" 2>&1) && cmp_rc=0 || cmp_rc=$?
        dim_ref=$(identify -format '%wx%h' "$ref_p")
        dim_cur=$(identify -format '%wx%h' "$cur_p")
      fi
      if [ "$cmp_rc" -gt 1 ]; then
        printf 'error: ImageMagick comparison failed for %s (exit %d): %s\n' "$page" "$cmp_rc" "$ae_out" >&2
        return 1
      fi
      ae_val="${ae_out%% *}"

      if [ "$cmp_rc" -eq 0 ] && [ "$ae_val" = "0" ] && [ "$dim_ref" = "$dim_cur" ]; then
        rm -f "$diff_p"
        unchanged_count=$((unchanged_count + 1))
      else
        if [ "$dim_ref" != "$dim_cur" ]; then
          printf '%s (dimensions %s -> %s, AE=%s)\n' "$page" "$dim_ref" "$dim_cur" "$ae_val" >> "$changed_log"
        else
          printf '%s (AE=%s)\n' "$page" "$ae_val" >> "$changed_log"
        fi
        changed_count=$((changed_count + 1))
      fi
    fi
  done < "$page_list"

  printf '\n=== Diff vs %s ===\n' "$DIFF_REF"
  printf 'Unchanged: %d | Changed: %d | Added: %d | Removed: %d\n' \
    "$unchanged_count" "$changed_count" "$added_count" "$removed_count"

  if [ "$changed_count" -gt 0 ]; then
    printf '\nChanged pages (diff images in %s):\n' "$diff_dir"
    sed 's/^/  - /' "$changed_log"
  fi
  if [ "$added_count" -gt 0 ]; then
    printf '\nAdded pages:\n'
    sed 's/^/  + /' "$added_log"
  fi
  if [ "$removed_count" -gt 0 ]; then
    printf '\nRemoved pages:\n'
    sed 's/^/  - /' "$removed_log"
  fi
}

mkdir -p "$BUILD_DIR"

if [ -n "$DIFF_REF" ]; then
  if ! git rev-parse --verify "${DIFF_REF}^{tree}" >/dev/null 2>&1; then
    printf 'error: invalid git ref: %s\n' "$DIFF_REF" >&2
    exit 1
  fi

  ref_tree="$BUILD_DIR/ref"
  ref_png="$BUILD_DIR/ref-png"
  cur_png="${PNG_DIR:-$BUILD_DIR/cur-png}"

  rm -rf "$ref_tree" "$ref_png"
  mkdir -p "$ref_tree" "$ref_png"
  if [ -z "$PNG_DIR" ]; then
    rm -rf "$cur_png"
  fi
  mkdir -p "$cur_png"

  git archive "$DIFF_REF" | tar -x -C "$ref_tree"

  printf 'Rendering ref %s...\n' "$DIFF_REF"
  compile_tree "$ref_tree" "png" "$ref_png" "$BUILD_DIR/ref-pkg"

  printf 'Rendering working tree...\n'
  compile_tree "." "png" "$cur_png" "$BUILD_DIR/pkg"

  if [ "$FAIL_COUNT" -gt 0 ]; then
    printf '\nSummary: %d passed, %d failed\n' "$PASS_COUNT" "$FAIL_COUNT" >&2
    exit 1
  fi

  compare_trees "$ref_png" "$cur_png" "$BUILD_DIR/diff"
  printf '\nSummary: %d passed, %d failed\n' "$PASS_COUNT" "$FAIL_COUNT"
  exit 0
fi

compile_tree "." "pdf" "$BUILD_DIR/pdf" "$BUILD_DIR/pkg"

if [ -n "$PNG_DIR" ]; then
  compile_tree "." "png" "$PNG_DIR" "$BUILD_DIR/pkg"
fi

printf '\nSummary: %d passed, %d failed\n' "$PASS_COUNT" "$FAIL_COUNT"
if [ "$FAIL_COUNT" -gt 0 ]; then
  exit 1
fi
