#!/usr/bin/env bash
# Live: real session-lock lib against this host's real process ancestry (Git Bash under claude.exe)
set -u
. "$1/bin/fm-session-lock-lib.sh"
echo "host: $(uname -s) bash $BASH_VERSION pid $$"
t0=$(date +%s%N)
w1=$(_fm_harness_ancestry_pids_walk); r1=$?
t1=$(date +%s%N)
u1=$(fm_harness_ancestry_pids); ru=$?
t2=$(date +%s%N)
anchor_unprimed=$(fm_session_lock_anchor_pid); ra=$?
t3=$(date +%s%N)
fm_harness_ancestry_cache_prime
t4=$(date +%s%N)
p1=$(fm_harness_ancestry_pids); rp1=$?
p2=$(fm_harness_ancestry_pids); rp2=$?
anchor_primed=$(fm_session_lock_anchor_pid); rap=$?
t5=$(date +%s%N)
ms(){ echo $(( ($2-$1)/1000000 )); }
echo "unprimed walk:     rc=$r1 pids=[$(echo $w1)] $(ms $t0 $t1) ms"
echo "unprimed public:   rc=$ru pids=[$(echo $u1)] $(ms $t1 $t2) ms"
echo "unprimed anchor:   rc=$ra anchor=$anchor_unprimed $(ms $t2 $t3) ms"
echo "prime:             $(ms $t3 $t4) ms"
echo "primed x2+anchor:  rc=$rp1/$rp2/$rap pids=[$(echo $p1)] anchor=$anchor_primed $(ms $t4 $t5) ms total"
[ "$w1" = "$p1" ] && [ "$p1" = "$p2" ] && [ "$anchor_unprimed" = "$anchor_primed" ] && echo "RESULT: primed answers identical to unprimed walk" || echo "RESULT: MISMATCH"
# adversarial: a child process must not reuse the memo even if cache vars leak into its env
export _FM_ANCESTRY_CACHE=99999 _FM_ANCESTRY_CACHE_OWNER=$$ _FM_ANCESTRY_CACHE_RC=0
child=$(bash -c '. "$1/bin/fm-session-lock-lib.sh"; _FM_ANCESTRY_CACHE=99999; _FM_ANCESTRY_CACHE_OWNER='"$$"'; _FM_ANCESTRY_CACHE_RC=0; fm_harness_ancestry_pids' _ "$1"); rc=$?
echo "child with forged memo owned by parent pid: rc=$rc pids=[$(echo $child)]"
case " $(echo $child) " in *" 99999 "*) echo "ADVERSARIAL: FAIL child answered from parent memo";; *) echo "ADVERSARIAL: child re-walked its own ancestry (no 99999)";; esac
