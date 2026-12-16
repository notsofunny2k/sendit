VERSION=$(sed -n 's/^version: \([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' app/pubspec.yaml)
ARM_NAME="Sendit-CLI-$VERSION-macos-arm-64"
X64_NAME="Sendit-CLI-$VERSION-macos-x86-64"

rustup target add aarch64-apple-darwin x86_64-apple-darwin

echo
echo "Compiling the CLI..."
echo
cargo build --release --package sendit-cli --target aarch64-apple-darwin
cargo build --release --package sendit-cli --target x86_64-apple-darwin

# stage per-arch directories so the archived binary keeps its plain name
rm -rf "$ARM_NAME" "$X64_NAME" "$ARM_NAME.zip" "$X64_NAME.zip" "$ARM_NAME.tar.gz" "$X64_NAME.tar.gz"
mkdir "$ARM_NAME" "$X64_NAME"
cp target/aarch64-apple-darwin/release/sendit "$ARM_NAME/sendit"
cp target/x86_64-apple-darwin/release/sendit "$X64_NAME/sendit"

# sign the binaries
echo
echo "Signing the CLI..."
echo
SIGN_ID="Developer ID Application: Tien Do Nam (3W7H4PYMCV)"
codesign --force --verbose --options runtime --sign "$SIGN_ID" "$ARM_NAME/sendit"
codesign --force --verbose --options runtime --sign "$SIGN_ID" "$X64_NAME/sendit"

# send to apple for notarization (the zip is only the submission transport)
DEV_EMAIL=example@example.com
APP_PASSWORD=abcd-efgh-ijkl-mnop
TEAM_ID=3W7H4PYMCV

echo
echo "Sending to apple for notarization..."
echo
zip -j "$ARM_NAME.zip" "$ARM_NAME/sendit"
zip -j "$X64_NAME.zip" "$X64_NAME/sendit"
xcrun notarytool submit "$ARM_NAME.zip" --wait --apple-id $DEV_EMAIL --password "$APP_PASSWORD" --team-id "$TEAM_ID"
xcrun notarytool submit "$X64_NAME.zip" --wait --apple-id $DEV_EMAIL --password "$APP_PASSWORD" --team-id "$TEAM_ID"

# bare binaries cannot be stapled; Gatekeeper fetches the ticket online
rm -f "$ARM_NAME.zip" "$X64_NAME.zip"

# distribution tarballs; tar preserves the executable bit
echo
echo "Creating tar.gz archives..."
echo
tar -czvf "$ARM_NAME.tar.gz" -C "$ARM_NAME" sendit
tar -czvf "$X64_NAME.tar.gz" -C "$X64_NAME" sendit
rm -rf "$ARM_NAME" "$X64_NAME"
