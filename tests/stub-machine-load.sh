# Sourced by .before.sh files: puts fake `uname`, `sysctl` and an instant `sleep` first on PATH.
# Usage: source "$REPO_ROOT/tests/stub-machine-load.sh" <uname> <1-minute load average on 10 cores> <memory free percent>
stubbed_uname=$1
stubbed_load_average=$2
stubbed_memory_free_percent=$3

export CLAUDE_PLUGIN_ROOT=/plugin-root
mkdir -p stub-bin
export PATH="$PWD/stub-bin:$PATH"

printf '#!/bin/bash\necho %s\n' "$stubbed_uname" > stub-bin/uname
cat > stub-bin/sysctl <<STUB
#!/bin/bash
case "\$2" in
  vm.loadavg) echo '{ $stubbed_load_average 4.00 3.00 }' ;;
  hw.ncpu) echo 10 ;;
  kern.memorystatus_level) echo $stubbed_memory_free_percent ;;
  *) echo "stub-machine-load: unexpected sysctl \$*" >&2; exit 1 ;;
esac
STUB
printf '#!/bin/bash\n' > stub-bin/sleep
chmod +x stub-bin/uname stub-bin/sysctl stub-bin/sleep
