#!/bin/bash
# Dingo: analyze + build a signed Play Store bundle. Logs go to build_logs/.
cd "$(dirname "$0")/.." || exit 1
FLUTTER=$(command -v flutter || echo "$HOME/development/bin/flutter")
mkdir -p build_logs
DEFINES=""
[ -f "$HOME/Desktop/dingo-signing/dart_defines.json" ] && DEFINES="--dart-define-from-file=$HOME/Desktop/dingo-signing/dart_defines.json"
echo ">> 1/3 Getting packages..."
{
  echo "== $(date)"; "$FLUTTER" --version
  echo "== pub get"; "$FLUTTER" pub get
} > build_logs/1_setup.txt 2>&1
echo ">> 2/3 Checking code..."
"$FLUTTER" analyze --no-fatal-infos > build_logs/2_analyze.txt 2>&1; echo "exit=$?" >> build_logs/2_analyze.txt
grep -E "^ *error" build_logs/2_analyze.txt || echo "   no errors"
echo ">> 3/3 Building signed app bundle (first time can take 10+ min)..."
"$FLUTTER" build appbundle --release $DEFINES 2>&1 | tee build_logs/3_build.txt; echo "exit=${PIPESTATUS[0]}" >> build_logs/3_build.txt
ls -la build/app/outputs/bundle/release/ >> build_logs/3_build.txt 2>&1
echo; tail -5 build_logs/3_build.txt; echo; echo "DONE - tell Claude it's finished."
