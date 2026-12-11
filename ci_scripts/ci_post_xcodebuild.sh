#!/bin/sh
# Xcode Cloud post-xcodebuild: stop an archive that would ship without diagnostics (#140).
#
# Runs IAMJARLDiagnostics' check-dsn.sh on the archived app's Info.plist. The build fails when
# SENTRY_DSN is missing or isn't a Sentry URL, which once happened in another app with nothing
# failing at build time. The script never prints the DSN.
#
# If this fails, fix the SENTRY_DSN secret in the workflow or ci_post_clone.sh. Never remove
# the check to get a build through.

set -eu

# Build and test actions run this too; only an archive ships.
[ "${CI_XCODEBUILD_ACTION:-}" = "archive" ] || exit 0

check="$CI_DERIVED_DATA_PATH/SourcePackages/checkouts/iamjarl-diagnostics/Scripts/check-dsn.sh"
if [ ! -f "$check" ]; then
    check=$(find "$CI_DERIVED_DATA_PATH" -path "*/checkouts/iamjarl-diagnostics/Scripts/check-dsn.sh" -print 2>/dev/null | head -n 1)
fi
if [ -z "$check" ] || [ ! -f "$check" ]; then
    echo "error: iamjarl-diagnostics' check-dsn.sh wasn't found under CI_DERIVED_DATA_PATH."
    exit 1
fi

sh "$check" "$CI_ARCHIVE_PATH"
