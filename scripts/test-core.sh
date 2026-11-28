#!/bin/sh
# Run the same optimized, bounded core-test stages locally, in CI and in exports.
set -eu
cd "$(dirname "$0")/../macos"
models='^(NemotronRecognizerTests|ParakeetRecognizerTests)\.|CallDiarizerBindingTests'
case "${1:-all}" in
  setup)
    sh ../scripts/swift-test-bounded.sh 900 -Xswiftc -O --filter 'ParakeetContractTests|CallDiarizerBindingTests'
    ;;
  ordinary)
    sh ../scripts/swift-test-bounded.sh 180 -Xswiftc -O --skip "$models"
    ;;
  models)
    sh ../scripts/swift-test-bounded.sh 180 -Xswiftc -O --filter "$models"
    ;;
  all)
    swift build --build-tests -Xswiftc -O
    sh ../scripts/test-core.sh setup
    sh ../scripts/test-core.sh ordinary
    sh ../scripts/test-core.sh models
    ;;
  *) echo "usage: $0 [all|setup|ordinary|models]" >&2; exit 2 ;;
esac
