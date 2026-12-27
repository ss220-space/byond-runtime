// refscanner_init_scan_only: scan_now works and BYOND's erase_ref is not hooked,
// so an arm never fires.

/datum/refscanner_test_scan_only_victim

/datum/refscanner_test_scan_only_holder
	var/held

/proc/refscanner_run_scan_only_tests()
	var/datum/refscanner_test_scan_only_victim/victim = new()
	var/datum/refscanner_test_scan_only_holder/holder = new()
	holder.held = victim

	var/error = refscanner_scan_now(victim)
	refscanner_assert(length(error), "scan_only: scan_now refuses before any init")
	error = refscanner_init_scan_only()
	refscanner_assert(!length(error), "scan_only: init succeeds ([error])")

	refscanner_clear()
	error = refscanner_scan_now(victim)
	refscanner_assert(!length(error), "scan_only: scan_now accepts a ref ([error])")
	var/json = call_ext(REFSCANNER_DLL, "refscanner_get_findings_json")()
	refscanner_expect(json ? json_decode(json) : list(), "scan_only: the holder of a live datum", list(
		"holder_kind" = "datum",
		"var_name" = "held",
	))

	refscanner_arm()
	del(victim)
	json = call_ext(REFSCANNER_DLL, "refscanner_get_findings_json")()
	refscanner_assert(!length(json ? json_decode(json) : null), "scan_only: an armed delete is not scanned")
	refscanner_disarm()
	del(holder)
