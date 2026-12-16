source "$REPO_ROOT/tests/stub-machine-load.sh" Darwin 2.00 50
# One load average per check, 15s apart: low for the 1-minute hold (start, 0s..60s),
# then high when re-checked after the random delay, which restarts the hold.
# Without that re-check it would return after 1 min.
printf '2.00\n2.00\n2.00\n2.00\n2.00\n2.00\n9.50\n' > load-averages-to-report
cat > stub-bin/sysctl <<'STUB'
#!/bin/bash
case "$2" in
  vm.loadavg)
    next=$(head -1 load-averages-to-report)
    sed -i '' 1d load-averages-to-report
    echo "{ ${next:-2.00} 4.00 3.00 }"
    ;;
  hw.ncpu) echo 10 ;;
  kern.memorystatus_level) echo 50 ;;
  *) echo "unexpected sysctl $*" >&2; exit 1 ;;
esac
STUB
