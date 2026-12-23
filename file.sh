# ==========================================
# PART 1: File Permissions, Ownership & umask
# ==========================================
mkdir -p ~/os-lab/s2 && cd ~/os-lab/s2
printf "Permission demo\n" > access.txt
ls -l access.txt

# Symbolic chmod
chmod u=rw,g=r,o= access.txt
ls -l access.txt
chmod u+x access.txt
chmod go-w access.txt
ls -l access.txt

# Octal chmod
chmod 640 access.txt
ls -l access.txt
chmod 600 access.txt
ls -l access.txt

# Ownership (chown)
id
chown "$(id -un):$(id -gn)" access.txt
ls -l access.txt

# Default permissions (umask)
(umask 022; mkdir -p mask022; touch mask022/new.txt; ls -ld mask022; ls -l mask022/new.txt)
(umask 077; mkdir -p mask077; touch mask077/new.txt; ls -ld mask077; ls -l mask077/new.txt)


# ==========================================
# PART 2A: Process Monitoring & Job Control
# ==========================================
ps
ps -f
# top   # (Run interactively and press 'q' to quit)

sleep 120 &
jobpid=$!
ps -p "$jobpid"
jobs -l

# Run fg, press Ctrl+Z to suspend, then run:
# fg
# jobs
# bg
# jobs

kill "$jobpid"
wait "$jobpid"
jobs


# ==========================================
# PART 2B: Automated File Backup Script
# ==========================================
mkdir -p ~/os-lab/s2/script-lab && cd ~/os-lab/s2/script-lab
touch a.txt b.txt

cat << 'EOF' > backup.sh
#!/usr/bin/env bash
set -u

mkdir -p backup || exit 1
count=0

for file in *.txt; do
    [ -f "$file" ] || continue
    if [ -e "backup/$file" ]; then
        printf 'Skipped: %s (exists)\n' "$file"
    elif cp -- "$file" backup/; then
        printf 'Copied: %s\n' "$file"
        count=$((count + 1))
    else
        printf 'Copy failed: %s\n' "$file" >&2
        exit 1
    fi
done

printf 'Files copied: %d\n' "$count"
EOF

chmod u+x backup.sh
./backup.sh
ls backup
./backup.sh