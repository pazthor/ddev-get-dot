#!/usr/bin/env bats

# Runs commands/web/dot directly (no DDEV project needed) against a
# temporary tools/scripts tree.

setup() {
	export DOT="${BATS_TEST_DIRNAME}/../commands/web/dot"
	export DDEV_DOT_ROOT_PATH="${BATS_TEST_TMPDIR}/project"
	export DDEV_DOT_SCRIPT_PATH="tools/scripts"
	unset DDEV_DOT_DEBUG DDEV_DOT_DEFAULT_CONTEXT DDEV_DOT_ARTISAN_PATH

	local scripts="${DDEV_DOT_ROOT_PATH}/${DDEV_DOT_SCRIPT_PATH}"
	mkdir -p "${scripts}/proxy" "${BATS_TEST_TMPDIR}/bin"
	printf '#!/usr/bin/env bash\necho "setup:$*"\n' >"${scripts}/proxy/setup"
	chmod +x "${scripts}/proxy/setup"

	# validate_environment only checks that fzf exists; these tests never open it
	printf '#!/usr/bin/env bash\nexit 1\n' >"${BATS_TEST_TMPDIR}/bin/fzf"
	chmod +x "${BATS_TEST_TMPDIR}/bin/fzf"
	export PATH="${BATS_TEST_TMPDIR}/bin:${PATH}"
}

@test "dot <context> <script> [args] runs the script with debug off" {
	run "$DOT" proxy setup a b
	[ "$status" -eq 0 ]
	[ "$output" = "setup:a b" ]
}

@test "dot <context>/<script> runs the script" {
	run "$DOT" proxy/setup
	[ "$status" -eq 0 ]
	[ "$output" = "setup:" ]
}

@test "dot <context>/<script> [args] passes the arguments" {
	run "$DOT" proxy/setup a b
	[ "$status" -eq 0 ]
	[ "$output" = "setup:a b" ]
}

@test "dot <script> [args] uses DDEV_DOT_DEFAULT_CONTEXT" {
	DDEV_DOT_DEFAULT_CONTEXT=proxy run "$DOT" setup a b
	[ "$status" -eq 0 ]
	[ "$output" = "setup:a b" ]
}

@test "dot --list lists contexts and scripts" {
	run "$DOT" --list
	[ "$status" -eq 0 ]
	[[ "$output" == *"proxy:"* ]]
	[[ "$output" == *"  setup"* ]]
}

@test "dot with an unknown script fails with exit code 6" {
	run "$DOT" nope
	[ "$status" -eq 6 ]
}

@test "dot with DDEV_DOT_DEBUG=true still runs the script" {
	DDEV_DOT_DEBUG=true run "$DOT" proxy setup a b
	[ "$status" -eq 0 ]
	[[ "$output" == *"setup:a b"* ]]
}
