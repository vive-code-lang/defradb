PYTHON ?= python3

.PHONY: test
test: test-defradb-unit test-defradb-bindings

.PHONY: test-defradb-unit test-defradb-bindings test-defradb-upstream

test-defradb-unit:
	$(PYTHON) -m unittest discover -s ports/defradb/tests/unit

test-defradb-bindings: export PYTHONPATH := $(CURDIR)
test-defradb-bindings: core-native-c
	$(PYTHON) -m ports.defradb.tests.bindings.borrowed_query core
	$(PYTHON) -m ports.defradb.tests.bindings.native_limit core
	$(PYTHON) -m ports.defradb.tests.bindings.native_cursor core

test-defradb-upstream:
	@test -n "$(DEFRA_ORIGINAL)" && test -n "$(DEFRA_CANDIDATE)" || { echo "Set DEFRA_ORIGINAL and DEFRA_CANDIDATE to the matched defra binaries." >&2; exit 2; }
	PYTHONPATH=ports/defradb/tests/upstream $(PYTHON) ports/defradb/tests/upstream/cursor_pages.py "$(DEFRA_ORIGINAL)" "$(DEFRA_CANDIDATE)"

.PHONY: core-native-c
core-native-c:
	$(PYTHON) dev build nativeC
