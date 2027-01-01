SWIFT_SDK_ID ?=
BUILD_SYSTEM ?= swiftbuild
CONFIGURATION ?= debug
# Extra options of `swift package`, such as the location of prebuilt swift-syntax libraries.
SWIFT_PACKAGE_FLAGS ?=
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
	swift package $(SWIFT_PACKAGE_FLAGS) --build-system "$(BUILD_SYSTEM)" --swift-sdk "$(SWIFT_SDK_ID)" \
	    $(TRACING_ARGS) \
	    --disable-sandbox \
	    $(if $(filter release,$(CONFIGURATION)),-Xswiftc -enable-testing) \
	    js test -c "$(CONFIGURATION)" --prelude ./Tests/prelude.mjs -Xnode --expose-gc

.PHONY: test-generated
test-generated:
	node Tests/BridgeJSGeneratedTests/compile.mjs --swift-sdk "$(SWIFT_SDK_ID)"

.PHONY: regenerate_swiftpm_resources
regenerate_swiftpm_resources:
	npm run build
	cp Runtime/lib/index.mjs Plugins/PackageToJS/Templates/runtime.mjs
	cp Runtime/lib/index.d.ts Plugins/PackageToJS/Templates/runtime.d.ts
