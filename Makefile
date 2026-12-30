SWIFT_SDK_ID ?=
BUILD_SYSTEM ?= swiftbuild
CONFIGURATION ?= debug
ifeq ($(JAVASCRIPTKIT_DISABLE_TRACING_TRAIT),1)
	TRACING_ARGS :=
else
	TRACING_ARGS := --traits Tracing
endif

.PHONY: bootstrap
bootstrap:
	npm ci

.PHONY: unittest
unittest:
	@echo Running unit tests
	@test -n "$(SWIFT_SDK_ID)" || { \
		echo "SWIFT_SDK_ID is not set. Run 'swift sdk list' and pass a matching SDK, e.g. 'make unittest SWIFT_SDK_ID=<id>'."; \
		exit 2; \
	}
	swift package --build-system "$(BUILD_SYSTEM)" --swift-sdk "$(SWIFT_SDK_ID)" \
	    $(TRACING_ARGS) \
	    --disable-sandbox \
	    $(if $(filter release,$(CONFIGURATION)),-Xswiftc -enable-testing) \
	    js test -c "$(CONFIGURATION)" --prelude ./Tests/prelude.mjs -Xnode --expose-gc

.PHONY: regenerate_swiftpm_resources
regenerate_swiftpm_resources:
	npm run build
	cp Runtime/lib/index.mjs Plugins/PackageToJS/Templates/runtime.mjs
	cp Runtime/lib/index.d.ts Plugins/PackageToJS/Templates/runtime.d.ts

.PHONY: regenerate_core
regenerate_core:
	swift run BridgeJSTool generate-core
	npx prettier --write Runtime/src/core-imports.ts Runtime/src/dynamic-calls.ts Runtime/src/value-kinds.ts
	$(MAKE) regenerate_swiftpm_resources
