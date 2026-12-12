#!/usr/bin/env bash
set -Eeuo pipefail

readonly APP_ID=245010
readonly EXPECTED_ENGLISH_DUNGEON_SHA256=95fe9ce0fff387f00704548f152e4340815213fcb3833dbe1b5c42871e7d2e56
readonly EXPECTED_FRENCH_GOG_DUNGEON_SHA256=ca58e0af445b1eb66b7b7653d71371d81e4b03dd5bdb2f82ae01c0a2e499c0fa
readonly EXPECTED_GERMAN_GOG_DUNGEON_SHA256=83f7e98973a497358eb8e51ea844a803f9afe3e255a3c680e12058e0679d1d3b
readonly EXPECTED_ITALIAN_GOG_DUNGEON_SHA256=1fbf70ab094c8e767fef5ede13ff1ff0d94d5e887645e5f9a401f84c1c228747
readonly EXPECTED_STANDARD_EXE_SHA256=0c644a00e62652e046c5dad2960f0f6c8c1998f4ca065780fbd7811d9908bf1f
readonly EXPECTED_GERMAN_GOG_EXE_SHA256=4cd498274d32392ea11864616c44241be3624748b3d16e88d6df9330a8c9497f

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
game_dir=""
game_selection=""
compat_data=""
display_width=""
display_height=""
reset_settings=0
skip_game_hash_check=0
skip_proton_setup=0

usage() {
    cat <<'EOF'
Usage: bash INSTALL-DECK.sh [GAME-DIRECTORY] [options]

Options:
  --game-dir PATH             Directory containing DD_CD.EXE
  --compat-data PATH          Steam compatdata/245010 directory
  --width PIXELS              Override detected display width
  --height PIXELS             Override detected display height
  --reset-settings            Restore default game and graphics preferences
  --skip-game-hash-check      Do not warn about untested game binaries
  --skip-proton-setup         Install files without configuring Proton DLLs
  -h, --help                  Show this help

With no path, the installer first checks whether it is already inside the game
directory, then locates the purchased Steam installation by App ID 245010.
GAME-DIRECTORY and --game-dir support custom locations and must name the
directory containing DD_CD.EXE. --compat-data must name the compatdata/245010
directory containing pfx. Launch the game through Steam once before installing
so that App ID 245010 has a Proton prefix.
EOF
}

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

while (($#)); do
    case "$1" in
        --game-dir)
            (($# >= 2)) || die '--game-dir requires a path.'
            game_dir="$2"
            game_selection="custom"
            shift 2
            ;;
        --compat-data)
            (($# >= 2)) || die '--compat-data requires a path.'
            compat_data="$2"
            shift 2
            ;;
        --width)
            (($# >= 2)) || die '--width requires a value.'
            display_width="$2"
            shift 2
            ;;
        --height)
            (($# >= 2)) || die '--height requires a value.'
            display_height="$2"
            shift 2
            ;;
        --reset-settings)
            reset_settings=1
            shift
            ;;
        --skip-game-hash-check)
            skip_game_hash_check=1
            shift
            ;;
        --skip-proton-setup)
            skip_proton_setup=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ "$1" == -* ]]; then
                die "Unknown option: $1"
            fi
            [[ -z "$game_dir" ]] ||
                die 'Specify the custom game directory only once.'
            game_dir="$1"
            game_selection="custom"
            shift
            ;;
    esac
done

if [[ -n "$display_width" || -n "$display_height" ]]; then
    [[ "$display_width" =~ ^[0-9]+$ && "$display_height" =~ ^[0-9]+$ ]] ||
        die '--width and --height must be positive integers supplied together.'
    ((display_width >= 640 && display_height >= 480)) ||
        die 'Display dimensions must be at least 640x480.'
fi

# Identify and validate the package before looking for a game or opening its
# Proton prefix. Only a real source checkout may use the developer layout.
if [[ -d "$script_dir/payload" ]]; then
    payload_root="$script_dir/payload"
    native_dll="$payload_root/DINPUT.dll"
    model_delta="$payload_root/native50-e3-model.n50p"
    native_ini="$payload_root/deathtrap_native.ini"
    keys_source="$payload_root/keys.cfg"
    dxwrapper_dir="$payload_root/dxwrapper"
    dxwrapper_ini="$payload_root/dxwrapper.ini"
elif [[ "${script_dir##*/}" == scripts &&
        -f "$script_dir/../CMakeLists.txt" ]]; then
    repo_root="$(cd -- "$script_dir/.." && pwd -P)"
    native_dll="$repo_root/dist/DINPUT.dll"
    model_delta="$repo_root/assets/models/e3-model.n50p"
    native_ini="$repo_root/config/deathtrap_native.ini"
    keys_source="$repo_root/config/keys.cfg"
    dxwrapper_dir="$repo_root/third_party/deathtrap-dxwrapper-release225/x86"
    dxwrapper_ini="$repo_root/config/dxwrapper-dgvoodoo.ini"
else
    die "Release payload folder was not found next to $script_dir/INSTALL-DECK.sh. Extract the complete release ZIP, keeping INSTALL-DECK.sh and the payload folder together, then try again."
fi

declare -A source_files=(
    [DINPUT.dll]="$native_dll"
    [deathtrap_native.ini]="$native_ini"
    [DDraw.dll]="$dxwrapper_dir/DDraw.dll"
    [dxwrapper.dll]="$dxwrapper_dir/dxwrapper.dll"
    [dxwrapper.ini]="$dxwrapper_ini"
)
if [[ -f "$model_delta" ]]; then
    source_files[native50-e3-model.n50p]="$model_delta"
fi
for destination in "${!source_files[@]}"; do
    [[ -f "${source_files[$destination]}" ]] ||
        die "Installer payload is missing: ${source_files[$destination]}. Extract the complete release ZIP and try again."
done
[[ -f "$keys_source" ]] ||
    die "Installer payload is missing: $keys_source. Extract the complete release ZIP and try again."

declare -a steamapps_roots=()

append_steamapps_root() {
    local candidate canonical existing
    candidate="$1"
    [[ -d "$candidate" ]] || return 0
    canonical="$(readlink -f -- "$candidate")"
    for existing in "${steamapps_roots[@]-}"; do
        [[ "$existing" == "$canonical" ]] && return 0
    done
    steamapps_roots+=("$canonical")
}

collect_steamapps_roots() {
    local vdf library candidate
    append_steamapps_root "$HOME/.steam/root/steamapps"
    append_steamapps_root "$HOME/.local/share/Steam/steamapps"

    for vdf in \
        "$HOME/.steam/root/steamapps/libraryfolders.vdf" \
        "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"; do
        [[ -f "$vdf" ]] || continue
        while IFS= read -r library; do
            library="${library//\\\\/\\}"
            append_steamapps_root "$library/steamapps"
        done < <(awk -F '"' '/"path"/ { print $4 }' "$vdf")
    done

    if [[ -d /run/media/deck ]]; then
        while IFS= read -r candidate; do
            append_steamapps_root "$candidate"
        done < <(find /run/media/deck -mindepth 2 -maxdepth 3 -type d \
            -name steamapps -print 2>/dev/null)
    fi
}

collect_steamapps_roots

find_compat_data() {
    local steamapps candidate
    steamapps="$(dirname -- "$(dirname -- "$game_dir")")"
    candidate="$steamapps/compatdata/$APP_ID"
    if [[ -d "$candidate/pfx" ]]; then
        printf '%s\n' "$(readlink -f -- "$candidate")"
        return
    fi
    for steamapps in "${steamapps_roots[@]-}"; do
        candidate="$steamapps/compatdata/$APP_ID"
        if [[ -d "$candidate/pfx" ]]; then
            printf '%s\n' "$(readlink -f -- "$candidate")"
            return
        fi
    done
    return 1
}

find_game_directory() {
    local steamapps manifest install_dir candidate canonical existing duplicate
    local -a matches=()

    for steamapps in "${steamapps_roots[@]-}"; do
        manifest="$steamapps/appmanifest_${APP_ID}.acf"
        [[ -f "$manifest" ]] || continue
        install_dir="$(awk -F '"' '/"installdir"/ { print $4; exit }' "$manifest")"
        [[ -n "$install_dir" ]] || continue
        candidate="$steamapps/common/$install_dir"
        [[ -d "$candidate" ]] || continue
        if ! find "$candidate" -mindepth 1 -maxdepth 1 -type f \
                -iname DD_CD.EXE -print -quit 2>/dev/null | grep -q .; then
            continue
        fi
        canonical="$(readlink -f -- "$candidate")"
        duplicate=0
        for existing in "${matches[@]-}"; do
            [[ "$existing" == "$canonical" ]] && duplicate=1
        done
        ((duplicate)) || matches+=("$canonical")
    done

    if ((${#matches[@]} == 0)); then
        die 'Deathtrap Dungeon was not found. Pass --game-dir PATH.'
    fi
    if ((${#matches[@]} > 1)); then
        printf 'More than one Deathtrap Dungeon installation was found:\n' >&2
        for existing in "${matches[@]}"; do
            printf '  %s\n' "$existing" >&2
        done
        die 'Choose one with --game-dir PATH.'
    fi
    printf '%s\n' "${matches[0]}"
}

if [[ -z "$game_dir" ]]; then
    if find "$script_dir" -mindepth 1 -maxdepth 1 -type f \
            -iname DD_CD.EXE -print -quit 2>/dev/null | grep -q .; then
        game_dir="$script_dir"
        game_selection="in-place"
    else
        game_dir="$(find_game_directory)"
        game_selection="Steam App ID $APP_ID"
    fi
fi
if [[ -f "$game_dir" && "${game_dir##*/}" =~ ^[Dd][Dd]_[Cc][Dd]\.[Ee][Xx][Ee]$ ]]; then
    game_dir="$(dirname -- "$game_dir")"
fi
game_dir="$(readlink -f -- "$game_dir")"
[[ -d "$game_dir" ]] || die "Game directory does not exist: $game_dir"

find_required_file() {
    local directory="$1" name="$2" result
    result="$(find "$directory" -mindepth 1 -maxdepth 1 -type f \
        -iname "$name" -print -quit 2>/dev/null)"
    [[ -n "$result" ]] || die "Required game file was not found: $directory/$name"
    printf '%s\n' "$result"
}

game_exe="$(find_required_file "$game_dir" DD_CD.EXE)"
dungeon_dll="$(find_required_file "$game_dir" Dungeon.dll)"
keys_destination="$(find_required_file "$game_dir/ASYLUM" keys.cfg)"
retail_config="$(find_required_file "$game_dir/ASYLUM" config.dat)"

if pgrep -af '[D]D_CD.EXE' >/dev/null 2>&1; then
    die 'Deathtrap Dungeon is running. Close it before installing.'
fi

prefix_lock_fd=""
if ((skip_proton_setup == 0)); then
    if [[ -n "$compat_data" ]]; then
        compat_data="$(readlink -f -- "$compat_data")"
        [[ -d "$compat_data/pfx" ]] ||
            die "Invalid Proton compatdata directory: $compat_data"
    else
        compat_data="$(find_compat_data)" ||
            die 'The Proton prefix is missing. Launch the game once and run the installer again.'
    fi
    [[ -f "$compat_data/pfx/user.reg" ]] ||
        die 'The Proton registry is missing. Launch the game once and run the installer again.'
    if command -v flock >/dev/null 2>&1; then
        exec {prefix_lock_fd}>>"$compat_data/pfx.lock"
        flock -n "$prefix_lock_fd" ||
            die 'The Proton prefix is still in use. Close the game and try again.'
    fi
fi

verify_payload_hash() {
    local path="$1" expected="$2" actual
    actual="$(sha256sum -- "$path" | awk '{ print $1 }')"
    [[ "$actual" == "$expected" ]] || die "Bundled runtime failed verification: $path"
}

verify_payload_hash "$dxwrapper_dir/DDraw.dll" \
    8bae794eb7506711f57b690cfb8660a5f008b0185e764f8cb56d5972e01a9f33
verify_payload_hash "$dxwrapper_dir/dxwrapper.dll" \
    2d9fabe6be522e653b0e02cbf27854af2701ff545e812e86263641f7274c0cc1

grep -Eq '^Dd7to9[[:space:]]*=[[:space:]]*1[[:space:]]*$' "$dxwrapper_ini" ||
    die 'Bundled dxwrapper configuration does not enable Dd7to9.'
grep -Eq '^DdrawUseExternalD3D9[[:space:]]*=[[:space:]]*1[[:space:]]*$' "$dxwrapper_ini" ||
    die 'Bundled dxwrapper configuration does not enable external D3D9.'
grep -Eq '^DdrawClearFlipBackBuffer[[:space:]]*=[[:space:]]*1[[:space:]]*$' "$dxwrapper_ini" ||
    die 'Bundled dxwrapper configuration does not contain the tested Windows clear-on-flip setting.'

if ((skip_game_hash_check == 0)); then
    actual_exe="$(sha256sum -- "$game_exe" | awk '{ print $1 }')"
    actual_dungeon="$(sha256sum -- "$dungeon_dll" | awk '{ print $1 }')"
    if [[ "$actual_exe" != "$EXPECTED_STANDARD_EXE_SHA256" &&
          "$actual_exe" != "$EXPECTED_GERMAN_GOG_EXE_SHA256" ]]; then
        printf 'Warning: DD_CD.EXE is not a tested build (%s).\n' "$actual_exe" >&2
    fi
    if [[ "$actual_dungeon" != "$EXPECTED_ENGLISH_DUNGEON_SHA256" &&
          "$actual_dungeon" != "$EXPECTED_FRENCH_GOG_DUNGEON_SHA256" &&
          "$actual_dungeon" != "$EXPECTED_GERMAN_GOG_DUNGEON_SHA256" &&
          "$actual_dungeon" != "$EXPECTED_ITALIAN_GOG_DUNGEON_SHA256" ]]; then
        printf 'Warning: Dungeon.dll is not a tested build (%s).\n' "$actual_dungeon" >&2
    fi
fi

detect_display_size() {
    local mode width height modes_file
    for modes_file in /sys/class/drm/*-eDP-*/modes; do
        [[ -f "$modes_file" ]] || continue
        mode="$(head -n 1 "$modes_file")"
        if [[ "$mode" =~ ^([0-9]+)x([0-9]+)$ ]]; then
            width="${BASH_REMATCH[1]}"
            height="${BASH_REMATCH[2]}"
            if ((height > width)); then
                printf '%s %s\n' "$height" "$width"
            else
                printf '%s %s\n' "$width" "$height"
            fi
            return
        fi
    done
    printf '1280 800\n'
}

explicit_size=1
if [[ -z "$display_width" ]]; then
    explicit_size=0
    read -r display_width display_height < <(detect_display_size)
fi

stamp="$(date +%Y%m%d-%H%M%S-%3N)"
mkdir -p -- "$game_dir/back"
backup_dir="$(mktemp -d "$game_dir/back/deathtrap-native50-steamdeck-$stamp-XXXXXX")"

backup_if_present() {
    local relative="$1" source backup_name
    source="$game_dir/$relative"
    [[ -e "$source" ]] || return 0
    backup_name="${relative//\//_}"
    cp -a -- "$source" "$backup_dir/$backup_name"
}

for existing in \
    DINPUT.dll native50-e3-model.n50p deathtrap_native.ini DDraw.dll dxwrapper.dll dxwrapper.ini \
    D3D9.dll D3DImm.dll dgVoodoo.conf deathtrap-native50-deck-launch.sh; do
    backup_if_present "$existing"
done
cp -a -- "$keys_destination" "$backup_dir/ASYLUM_keys.cfg"
cp -a -- "$retail_config" "$backup_dir/ASYLUM_config.dat"

mkdir -p -- "$game_dir/logs"
for legacy_log in deathtrap_native_render.log deathtrap_native_present.log; do
    if [[ -f "$game_dir/$legacy_log" ]]; then
        mv -- "$game_dir/$legacy_log" \
            "$game_dir/logs/${legacy_log%.log}-legacy-$stamp.log"
    fi
done

merge_ini() {
    local name="$1" previous=/dev/null temporary native=0
    if [[ "$name" == deathtrap_native.ini ]]; then native=1; fi
    if ((!reset_settings)) && [[ -f "$backup_dir/$name" ]]; then
        previous="$backup_dir/$name"
    fi
    temporary="$(mktemp "$game_dir/.ini-XXXXXX")"
    LC_ALL=C awk -v native="$native" -v width="$display_width" \
        -v height="$display_height" -v resize="$explicit_size" '
        function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
        # Do not import loader, plugin or compatibility switches.
        function preference(id, v) {
            if (id == "[dd7to9]ddrawinternalresolutionscale") return v ~ /^[234]$/
            if (id == "[d3d9]limitperframefps" || id == "[d3d9]forcevsyncmode")
                return v ~ /^[0-9]+$/ && length(v) <= 9
            return (id == "[general]disablelogging" || id == "[d3d9]enablevsync" ||
                    id == "[d3d9]showfpscounter") && v ~ /^[01]$/
        }
        FNR == 1 { section = "" }
        {
            sub(/\r$/, "")
            sub(/^\357\273\277/, "")
            clean = $0
            sub(/[;#].*$/, "", clean)
            clean = trim(clean)
            pos = index(clean, "=")
            if (substr(clean, 1, 1) == "[") {
                section = clean ~ /\]$/ ? tolower(clean) : ""
            } else if (pos && section != "") {
                id = section tolower(trim(substr(clean, 1, pos-1)))
                v = trim(substr(clean, pos+1))
                if (FILENAME == ARGV[1]) {
                    if (v != "" && !(id in saved) && (native || preference(id, v))) saved[id] = v
                    next
                }
                if (native && id == "[display]windowwidth") { v = width; widths++ }
                if (native && id == "[display]windowheight") { v = height; heights++ }
                if (native && id == "[xinput]vibrationoutputgainpercent") { v = 300; gains++ }
                if (id in saved && !(native && resize && id ~ /^\[display\]window(width|height)$/))
                    v = saved[id]
                match($0, /^[^=]*=[ \t]*/)
                $0 = substr($0, 1, RLENGTH) v
            }
            if (FILENAME == ARGV[2]) printf "%s\r\n", $0
        }
        END { if (native && (widths != 1 || heights != 1 || gains != 1)) exit 42 }
    ' "$previous" "${source_files[$name]}" >"$temporary" || {
        rm -f -- "$temporary"
        die "Could not merge settings for $name."
    }
    mv -- "$temporary" "$game_dir/$name"
}

merge_ini deathtrap_native.ini
merge_ini dxwrapper.ini
for destination in "${!source_files[@]}"; do
    [[ "$destination" == *.ini ]] && continue
    cp -- "${source_files[$destination]}" "$game_dir/$destination"
done

remove_local_final_backend() {
    local expected_name="$1" candidate backup_name
    while IFS= read -r candidate; do
        backup_name="removed_$(basename -- "$candidate")"
        cp -a -- "$candidate" "$backup_dir/$backup_name"
        rm -- "$candidate"
    done < <(find "$game_dir" -mindepth 1 -maxdepth 1 -type f \
        -iname "$expected_name" -print 2>/dev/null)
}

# dgVoodoo is the tested final D3D9 backend on Windows, but its extra
# D3D9 -> D3D11 translation hangs or flashes under Proton/DXVK. Keep the
# Deathtrap Dd7to9 layer and hand its D3D9 output directly to Proton instead.
remove_local_final_backend D3D9.dll
remove_local_final_backend D3DImm.dll
remove_local_final_backend dgVoodoo.conf

rewrite_retail_config() {
    local source="$1" split_file rewritten
    split_file="$(mktemp)"
    rewritten="$(mktemp)"
    sed -E \
        -e 's/([^[:space:]])(RENDERING_PLATFORM[[:space:]])/\1\n\2/g' \
        -e 's/([^[:space:]])(D3D_ALLOW_MIPMAP[[:space:]])/\1\n\2/g' \
        -e 's/([^[:space:]])(D3D_ALLOW_PALETTISED[[:space:]])/\1\n\2/g' \
        -e 's/([^[:space:]])(D3D_TYPE1_SHADOWS[[:space:]])/\1\n\2/g' \
        "$source" >"$split_file"
    awk '
        BEGIN {
            values["RENDERING_PLATFORM"] = "13"
            values["D3D_ALLOW_MIPMAP"] = "1"
            values["D3D_ALLOW_PALETTISED"] = "0"
            values["D3D_TYPE1_SHADOWS"] = "1"
            order[1] = "RENDERING_PLATFORM"
            order[2] = "D3D_ALLOW_MIPMAP"
            order[3] = "D3D_ALLOW_PALETTISED"
            order[4] = "D3D_TYPE1_SHADOWS"
        }
        { sub(/\r$/, "") }
        {
            for (i = 1; i <= 4; i++) {
                name = order[i]
                if ($0 ~ "^[[:space:]]*" name "([[:space:]]+.*)?[[:space:]]*$") {
                    if (!seen[name]++) lines[++count] = name " " values[name]
                    next
                }
            }
            lines[++count] = $0
        }
        END {
            for (i = 1; i <= 4; i++) {
                name = order[i]
                if (!seen[name]) lines[++count] = name " " values[name]
            }
            for (i = 1; i <= count; i++) printf "%s\r\n", lines[i]
        }
    ' "$split_file" >"$rewritten"
    mv -- "$rewritten" "$source"
    rm -f -- "$split_file"
}

awk '{ sub(/\r$/, ""); printf "%s\r\n", $0 }' \
    "$keys_source" >"$keys_destination"
rewrite_retail_config "$retail_config"

write_proton_overrides() {
    local registry="$1" temporary
    grep -q '^\[Software\\\\Wine\\\\DllOverrides\]' "$registry" ||
        die 'The Proton registry does not contain a Wine DLL override section.'
    sed -n '/^\[Software\\\\Wine\\\\DllOverrides\]/,/^$/p' "$registry" |
        grep -q '^#time=' ||
        die 'The Proton DLL override section is malformed.'

    temporary="$(mktemp "$compat_data/pfx/.user.reg.native50.XXXXXX")"
    sed -E '
        /^\[Software\\\\Wine\\\\DllOverrides\]/,/^$/ {
            /^"(dinput|ddraw|d3d9|d3dim)"=/d
            /^#time=/a\
"d3d9"="builtin"\
"d3dim"="builtin"\
"ddraw"="native,builtin"\
"dinput"="native,builtin"
        }
    ' "$registry" >"$temporary" || {
        rm -f -- "$temporary"
        die 'Could not update the Proton DLL overrides.'
    }
    chmod --reference="$registry" "$temporary"
    mv -- "$temporary" "$registry"
}

proton_configured=0
if ((skip_proton_setup == 0)); then
    cp -a -- "$compat_data/pfx/user.reg" "$backup_dir/proton-user.reg"
    write_proton_overrides "$compat_data/pfx/user.reg"
    for override in \
        'dinput|native,builtin' \
        'ddraw|native,builtin' \
        'd3d9|builtin' \
        'd3dim|builtin'; do
        dll="${override%%|*}"
        value="${override#*|}"
        grep -Fqx "\"$dll\"=\"$value\"" "$compat_data/pfx/user.reg" ||
            die "Proton did not persist the required $dll DLL override."
    done
    proton_configured=1
fi

if ((proton_configured)); then
    # A previous experimental install may have left this fallback behind.
    # Normal installs use per-game Proton overrides and do not alter launch.
    rm -f -- "$game_dir/deathtrap-native50-deck-launch.sh"
else
    cat >"$game_dir/deathtrap-native50-deck-launch.sh" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
export WINEDLLOVERRIDES="dinput,ddraw=n,b;d3d9,d3dim=b${WINEDLLOVERRIDES:+;$WINEDLLOVERRIDES}"
exec "$@"
EOF
    chmod 755 -- "$game_dir/deathtrap-native50-deck-launch.sh"
fi

printf 'Installed Deathtrap Native 50 into: %s\n' "$game_dir"
printf 'Game directory selection: %s\n' "$game_selection"
if ((reset_settings)); then
    printf 'Installed default INI settings.\n'
else
    printf 'Kept existing game and graphics preferences and added new defaults.\n'
fi
printf 'Rollback copy: %s\n' "$backup_dir"
if ((proton_configured)); then
    printf 'Configured Proton to load Native 50 and Dd7to9, with D3D9 rendered by Proton/DXVK.\n'
else
    printf '%s\n' 'Proton setup was skipped. Use this Steam Launch Option:'
    printf '%s\n' '"./deathtrap-native50-deck-launch.sh" %command%'
fi
