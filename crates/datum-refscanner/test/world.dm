/world/New()
	. = ..()

	refscanner_test_reset()
	// Before refscanner_init, which installs the hook for good. Left out in a
	// second run, which checks refscanner_init without the scan-only start.
	if(!world.GetConfig("env", "REFSCANNER_SKIP_SCAN_ONLY"))
		refscanner_run_scan_only_tests()

	var/err = refscanner_init()
	if(err)
		world.log << "refscanner_init failed: [err]"
		world.log << "REFSCANNER_TEST_RESULT: FAIL 1"
		del(src)
		return

	// Both catalogs are complete on Windows 516.1669..=1694 and Linux
	// 516.1659..=1694 (crates/datum-refscanner/README.md), so incomplete
	// coverage here means a real regression, not an expected partial build.
	var/list/coverage = refscanner_coverage()
	if(!coverage || !coverage["complete"])
		var/list/unavailable = coverage ? coverage["unavailable"] : null
		var/skipped = islist(unavailable) ? jointext(unavailable, ", ") : "?"
		world.log << "refscanner coverage incomplete on build [coverage ? coverage["build"] : "?"] - unavailable: [skipped]"
		world.log << "REFSCANNER_TEST_RESULT: FAIL 1"
		del(src)
		return

	// Turf scenario needs a real map cell to hang a var on.
	world.maxx = 2
	world.maxy = 2
	world.maxz = 1

	run_tests()

	del(src)
