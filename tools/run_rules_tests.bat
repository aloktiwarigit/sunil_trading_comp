@echo off
REM Run Firestore + Storage rules tests via firebase emulators:exec (Windows)
REM Usage: from repo root: tools\run_rules_tests.bat
REM        or: cd tools && ..\run_rules_tests.bat
REM
REM Requirements: firebase-tools installed globally (npm i -g firebase-tools)

cd /d "%~dp0\.."
firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test "cd tools && npm run test:rules -- --runInBand --testPathPattern=src/"
