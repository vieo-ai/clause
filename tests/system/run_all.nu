# tests/system/run_all.nu
use test_stage0.nu
use test_hermeticity.nu
use test_bootloader.nu
use test_cli.nu
use test_pkg.nu

def main [] {
    print "\n========================================================"
    print "         ClauseOS Systems Verification Suite            "
    print "========================================================\n"

    test_stage0
    test_hermeticity
    test_bootloader
    test_cli
    test_pkg

    print "\n========================================================"
    print "  ALL SYSTEM ASSERTIONS PASSED SUCCESSFULLY             "
    print "========================================================\n"
}
