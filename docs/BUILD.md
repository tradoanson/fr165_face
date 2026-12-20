# Build FR165 on Windows

1. Install Garmin Connect IQ SDK Manager from https://developer.garmin.com/connect-iq/sdk/ and install an SDK and the Forerunner 165 device profile.
2. Generate a developer signing key using the official Monkey C extension. Keep the key outside the repository; never upload it.
3. From the repository root run `powershell -File scripts/build.ps1 -SdkPath "C:\path\to\sdk" -DeveloperKey "C:\private\developer_key.der"`.
4. A successful build produces `build/TraSon_FR165.prg` and prints SHA256. Record SDK version, commit SHA, compiler output and hash before marking the compile gate passed.
5. Test the PRG in the official simulator and then on the physical device.

The script is not yet executed against an installed SDK. Existing GitHub Actions tests only validate lunar table logic, not Monkey C compilation.
