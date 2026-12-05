FLUTTER := $(shell command -v fvm >/dev/null 2>&1 && echo "fvm flutter" || echo "flutter")
DART := $(shell command -v fvm >/dev/null 2>&1 && echo "fvm dart" || echo "dart")
COVERAGE_EXCLUSIONS := \
	lib/di/config/** \
	lib/di/modules/** \
	lib/di/di.dart \
	lib/generated/** \
	lib/**/*.g.dart \
	lib/**/*.gen.dart \
	lib/**/firebase_options_*.dart \
	lib/main_*.dart \
	lib/**/models/** \
	lib/**/constants \
	lib/**/presentation/widgets/** \
	lib/**/bloc/*_event.dart \
	lib/**/bloc/*_state.dart \
	lib/features/app/infrastructure/config/**


# Checks the line coverage of the app and of each package under packages/:
# 100% unless a coverage.yaml says otherwise. Needs lcov.
.PHONY: coverage
coverage:
	@$(DART) pub global list | grep -q '^coverage ' || $(DART) pub global activate coverage
	@for dir in . packages/*; do \
		echo "== $$dir"; \
		(cd "$$dir" && $(FLUTTER) pub get >/dev/null && $(DART) run "$(CURDIR)/tool/coverage.dart") || exit 1; \
	done

.PHONY: test
test:
	$(FLUTTER) test --no-test-assets

.PHONY: build-runner
build-runner:
	$(DART) run build_runner build --delete-conflicting-outputs

.PHONY: generate-strings
generate-strings:
	$(DART) run intl_utils:generate

.PHONY: run-tests-with-coverage
run-tests-with-coverage:
	$(FLUTTER) test --no-test-assets --coverage --coverage-path coverage/lcov.info
	@echo "Coverage data generated at coverage/lcov.info."

.PHONY: process-coverage-data
process-coverage-data:
	@lcov --remove coverage/lcov.info --output-file coverage/lcov.info $(COVERAGE_EXCLUSIONS) --ignore-errors unused,empty >/dev/null 2>&1 || true
	@genhtml coverage/lcov.info -o coverage/html >/dev/null 2>&1 || true
	@echo "HTML report available at coverage/html/index.html."
	@echo "Coverage report generated at coverage/lcov.info."

.PHONY: view-coverage
view-coverage: run-tests-with-coverage process-coverage-data
	@if [[ "$$OSTYPE" == "darwin"* ]]; then \
		open coverage/html/index.html; \
	else \
		echo "Coverage report at coverage/html/index.html."; \
	fi

# Copies this template into a new project and runs setup on it.
# Change the path below to create it somewhere else, e.g.: whitelabel setup ../my-new-app.
.PHONY: whitelabel-setup
whitelabel-setup:
	$(DART) run dev_tools:dev_tools whitelabel setup ../whitelabeled_app
