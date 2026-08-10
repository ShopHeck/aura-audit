# TestFlight CI Setup

The `iOS Build and TestFlight After Merge` workflow runs the simulator test suite first. After those tests pass, its `upload-testflight` job archives the exact merged commit, applies a unique build number, signs through Apple using an App Store Connect API key, and uploads the build for TestFlight processing.

The GitHub `testflight` environment has been created. Complete the account-bound configuration below before expecting the upload job to succeed.

## 1. Confirm the Apple records

- Keep the Apple Developer membership active and accept any pending agreements.
- Register `com.heckholdings.auraaudit` to the correct Apple developer team.
- Create the Aura Audit iOS app record in App Store Connect with the same bundle ID.
- Confirm version `1.0` can accept a new build.

## 2. Create a least-privilege App Store Connect API key

Create an App Store Connect API key that can upload builds and manage automatic signing. Prefer a dedicated CI identity with access limited to Aura Audit when the account supports app-scoped access. Download the `.p8` file when the key is created; Apple only allows that private key file to be downloaded once.

Do not commit the `.p8` file, a certificate, a provisioning profile, or any populated environment file.

## 3. Configure the GitHub `testflight` environment

In **Repository Settings → Environments → testflight**, add:

Environment variable:

- `APPLE_TEAM_ID` — the 10-character Apple Developer team ID.

Environment secrets:

- `APP_STORE_CONNECT_KEY_ID`
- `APP_STORE_CONNECT_ISSUER_ID`
- `APP_STORE_CONNECT_PRIVATE_KEY_BASE64` — the base64-encoded contents of the downloaded `.p8` file.

Encode and send the private key directly to GitHub without printing it:

```sh
base64 < /absolute/path/to/AuthKey_KEYID.p8 | tr -d '\n' | \
  gh secret set APP_STORE_CONNECT_PRIVATE_KEY_BASE64 \
    --repo ShopHeck/aura-audit \
    --env testflight
```

Set the other values through the GitHub settings UI or the interactive `gh secret set` command. Never paste them into chat, commit them, or add them to workflow logs.

For additional control, configure the environment to allow deployments only from `main` and optionally require a reviewer before Apple credentials become available to the job.

## 4. Validate the first upload

After the environment configuration is complete, either merge an iOS PR into `main` or manually run **iOS Build and TestFlight After Merge** from the Actions tab.

The workflow confirms that:

- the generated Xcode project is committed;
- all iOS tests pass before signing begins;
- the archive bundle ID is `com.heckholdings.auraaudit`;
- the archived build number matches `GITHUB_RUN_NUMBER.GITHUB_RUN_ATTEMPT`;
- Xcode accepts the upload for App Store Connect processing.

Apple processes an accepted upload asynchronously. Acceptance by the workflow does not mean the build is immediately available to testers. Confirm processing, export-compliance questions, tester groups, and review status in App Store Connect.
