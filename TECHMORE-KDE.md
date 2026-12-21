# KDE trial image

Based on Aurora adc86abe7b83b1450e3604e1b9b233b7d3a8abde. Build the non-Edge techmore-kde profile on native aarch64-linux. The KDE installer pins this fork's exact commit. It does not track a rolling update channel. Keep this branch accessible while building and testing.

## Before a device trial

Run `python3 tests/techmore-kde.py` for the synthetic installer configuration tests. Run `nix build .#nixosConfigurations.techmore-kde.config.system.build.toplevel` on a native builder and verify the generated keyd configuration and desktop files. The system closure alone is not an installer. Use Aurora's image build and validation process. Do not erase an existing system to test an unverified payload.

## Acceptance tests

- From a fresh KDE account copy two different strings in Kate, then Command-V in Brave. Only the second string should paste. Check both Command keys and the tray history. Repeat in reverse. Check normal Control shortcuts and Meta shortcuts. The keyd rule also applies to external keyboards. Terminal applications interpret Control-C as interrupt. Use Konsole's Control-Shift-C/V there.
- Confirm Brave opens HTTPS links. Launch Gmail, choose the phone passkey option with Bluetooth on both devices and an existing Google passkey on the iPhone. Confirm a QR scan completes sign-in. Open ChatGPT and use the account's original provider. Verify persistence after restart. Both are site windows in the regular Brave profile. No credentials are embedded.
- Test the initial local password login, Touch ID Setup and fingerprint enrollment in KDE Users, then lock and unlock. Record model and build revision. Keep Aurora's password-after-restart behavior. Testing local unlock does not establish browser passkey support.

The test profile omits the FEX guest Mesa overlay. Native ARM graphics remain enabled. Do not use this build to qualify x86 gaming.

Touch ID Setup checks the Aurora service and fingerprint reader before opening KDE Users. It never resets records. Local FIDO support requires registration with each service. Existing iCloud passkeys still require a compatible phone flow.
