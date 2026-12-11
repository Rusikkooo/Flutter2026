#!/usr/bin/env bash
# Runs everything that needs the Flutter SDK and saves the output in tool/out/.
# Usage (from anywhere):  ./tool/run_checks.sh
cd "$(dirname "$0")/.." || exit 1
OUT=tool/out
mkdir -p "$OUT"
step() { echo; echo "=== $*"; }

{
step "flutter --version";            flutter --version
step "flutter pub get";              flutter pub get
step "flutter_launcher_icons";       dart run flutter_launcher_icons
step "flutter_native_splash";        dart run flutter_native_splash:create
} > "$OUT/setup.txt" 2>&1

# ---- the quality checklist (README) ----
dart format . > /dev/null 2>&1
{
step "flutter analyze";              flutter analyze
step "dart format .";                dart format .
step "flutter test";                 START=$(date +%s); flutter test; echo "(took $(( $(date +%s) - START )) s)"
step "tool/check_layers.sh";         ./tool/check_layers.sh; echo "(end of output)"
step "build() over 60 lines";        python3 tool/check_build_length.py; echo "(end of output)"
step 'grep -rn "HttpUserRepository(" lib/'; grep -rn "HttpUserRepository(" lib/
step "grep -rn fromEnvironment lib/"; grep -rn fromEnvironment lib/
step "print( in lib/";               grep -rn "print(" lib/; echo "(end of output)"
} > "$OUT/checks.txt" 2>&1

# ---- Practice 13 L3: break the model on purpose ----
perl -0pi -e 's/on ApiException catch \(exception\) \{\s*error = exception;\s*\}/catch (e) {}/' lib/features/users/users_model.dart
flutter test test/features/users/users_model_test.dart > "$OUT/break_model.txt" 2>&1
git checkout -- lib/features/users/users_model.dart

# ---- Practice 13 L4: rename Retry on purpose ----
perl -pi -e "s/const Text\('Retry'\)/const Text('Try again')/" lib/features/users/widgets/error_message.dart
flutter test test/features/users/users_screen_test.dart --plain-name 'shows the offline view and Retry' > "$OUT/break_widget.txt" 2>&1
git checkout -- lib/features/users/widgets/error_message.dart

# ---- Practice 13 L5: the planted lat bug, run through the real model ----
cat > test/trace_tmp_test.dart <<'DART'
import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/users_model.dart';

void main() {
  test('planted lat bug', () async {
    await UsersModel(FakeUserRepository(plantBadLat: true)).load();
  });
}
DART
flutter test test/trace_tmp_test.dart > "$OUT/trace.txt" 2>&1
rm -f test/trace_tmp_test.dart

echo "Done. Results are in tool/out/ — tell Claude it finished."
