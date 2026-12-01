#!/bin/sh
# Runs overlays/base/usr/bin/avocado-grow-var against fake sgdisk, findmnt,
# lsblk, partx and btrfs binaries and asserts the exact sgdisk arguments of the
# partition recreate. Needs no root and touches nothing outside a temp dir.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
script=$here/../overlays/base/usr/bin/avocado-grow-var
work=$(mktemp -d "${TMPDIR:-/tmp}/grow-var-test.XXXXXX")
trap 'rm -rf "$work"' EXIT INT TERM

mkdir "$work/bin"
for tool in partx btrfs; do
    printf '#!/bin/sh\nexit 0\n' > "$work/bin/$tool"
done
printf '#!/bin/sh\necho /dev/sda3\n' > "$work/bin/findmnt"
cat > "$work/bin/lsblk" <<'FAKE'
#!/bin/sh
case "$*" in
*PKNAME*) echo sda ;;
*PTTYPE*) echo gpt ;;
*TYPE*)   echo disk ;;
esac
FAKE
cat > "$work/bin/sgdisk" <<'FAKE'
#!/bin/sh
case "$1" in
-i) cat "$FAKE_SGDISK_INFO" ;;
*)  echo "$*" >> "$FAKE_SGDISK_LOG" ;;
esac
FAKE
chmod +x "$work/bin/"*

# The marker path is hardcoded in the script; point a copy at the temp dir.
sed "s|/var/lib/avocado/.resized-var|$work/marker|" "$script" > "$work/grow-var"

fail=0
run_case() {
    name=$1 want=$2
    rm -f "$work/marker"
    : > "$work/log"
    if ! FAKE_SGDISK_INFO=$work/info FAKE_SGDISK_LOG=$work/log \
        PATH="$work/bin:$PATH" sh "$work/grow-var" > "$work/out" 2>&1; then
        echo "FAIL $name: script exited nonzero"
        cat "$work/out"
        fail=1
        return
    fi
    got=$(sed -n '2p' "$work/log")
    if [ "$got" != "$want" ]; then
        echo "FAIL $name"
        echo "  want: $want"
        echo "  got:  $got"
        fail=1
    else
        echo "ok   $name"
    fi
}

uuid=AAAAAAAA-1111-2222-3333-444444444444
vartype=4D21B016-0000-4000-8000-000000000001

cat > "$work/info" <<EOF
Partition GUID code: $vartype (Unknown)
Partition unique GUID: $uuid
First sector: 2048 (at 1024.0 KiB)
Attribute flags: 0100000000000000
Partition name: 'var'
EOF
run_case "type and attributes are preserved" \
    "-d 3 -n 3:2048:0 -t 3:$vartype -u 3:$uuid -c 3:var -A 3:=:0100000000000000 /dev/sda"

cat > "$work/info" <<EOF
Partition unique GUID: $uuid
First sector: 2048 (at 1024.0 KiB)
Partition name: 'var'
EOF
run_case "missing type and attributes keep 8300 and no -A" \
    "-d 3 -n 3:2048:0 -t 3:8300 -u 3:$uuid -c 3:var /dev/sda"

exit "$fail"
