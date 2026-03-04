default: run

run:
    /opt/homebrew/opt/swift/bin/swift build && .build/debug/mac-which-key config.yaml

release:
    /opt/homebrew/opt/swift/bin/swift build -c release
