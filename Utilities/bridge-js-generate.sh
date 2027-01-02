#!/usr/bin/env bash

set -euxo pipefail

swift build ${SWIFT_PACKAGE_FLAGS:-} --package-path ./Plugins/BridgeJS --product BridgeJSTool

./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name BridgeJSRuntimeTestSupport --target-dir ./Tests/BridgeJSRuntimeTestSupport --output-dir ./Tests/BridgeJSRuntimeTestSupport/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name BridgeJSRuntimeTests --target-dir ./Tests/BridgeJSRuntimeTests --output-dir ./Tests/BridgeJSRuntimeTests/Generated --dependency-skeleton BridgeJSRuntimeTestSupport=./Tests/BridgeJSRuntimeTestSupport/Generated/JavaScript/BridgeJS.json
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name BridgeJSGlobalTests --target-dir ./Tests/BridgeJSGlobalTests --output-dir ./Tests/BridgeJSGlobalTests/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name BridgeJSIdentityTests --target-dir ./Tests/BridgeJSIdentityTests --output-dir ./Tests/BridgeJSIdentityTests/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name JavaScriptKit --target-dir ./Sources/JavaScriptKit --output-dir ./Sources/JavaScriptKit/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name JavaScriptBigIntSupport --target-dir ./Sources/JavaScriptBigIntSupport --output-dir ./Sources/JavaScriptBigIntSupport/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name JavaScriptEventLoop --target-dir ./Sources/JavaScriptEventLoop --output-dir ./Sources/JavaScriptEventLoop/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name WASIShim --target-dir ./Sources/WASIShim --output-dir ./Sources/WASIShim/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name Benchmarks --target-dir ./Benchmarks/Sources --output-dir ./Benchmarks/Sources/Generated
./Plugins/BridgeJS/.build/debug/BridgeJSTool generate --project ./tsconfig.json --module-name PlayBridgeJS --target-dir ./Examples/PlayBridgeJS/Sources/PlayBridgeJS --output-dir ./Examples/PlayBridgeJS/Sources/PlayBridgeJS/Generated
