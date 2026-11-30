# NetSales Security Verification — Initial Evidence Log

**Phase:** NetSales Security Verification & Adversarial Testing  
**Baseline backend SHA:** 4312d4aba1932f330da74504f13f9ab4538da63f  
**Baseline Flutter SHA:** 82fd871e8d5954d6730766334adf420a18b86c1e  
**Status:** In progress — the current Android security workflow is running on Flutter PR head `0937bd6b05c7e6155f19052407ff877442881555`. Focused environment/TLS security tests passed on the immediately preceding source head; the current head adds APK-build and inspection refinements and is being rerun. The complete Flutter test suite, Android compile gate, production-configured APK build, and JADX inspection must all complete against the current head before this evidence is marked complete.

## Backend source-review observations

- Encryption middleware validates a client public key before calling downstream middleware/controller code for non-exempt routes.
- Query/body bypass values are not consulted by the middleware.
- Client bypass header is accepted only in active PHPUnit runtime or local + debug mode; production/staging do not meet those conditions.
- Embedded/header client public-key mismatch is rejected before downstream execution.
- File exemption currently matches GET/HEAD under `api/v1/files/*`. The API declares two matching routes: public media and signed file streaming. The backend security PR now adds route-level integration tests for binary public-media streaming (ensuring the response is not JSON-encrypted) and rejection of unsigned private-file URLs; those tests are pending current-head CI.
- Existing automated tests already cover missing/malformed/low-order keys, query bypass, production bypass header, conflicting embedded/header keys, and some file exemption behavior. New tests extend body bypass, bypass truthy variants, low-order preflight, and method/path boundary checks.
- Existing session tests cover device mismatch and stable session rejection codes. Existing idempotency tests cover reservation/completion, replay, changed-payload key reuse, and stale-worker rejection.
- Cross-tenant POS read/update/delete matrix and unauthorized financial-mutation side-effect assertions have not yet been demonstrated by this phase's new tests.

## Mobile source-review observations

- `AppEnvironment` maps unknown APP_ENV values to production and permits bad certificates only in dev.
- `ApiService` installs a permissive bad-certificate callback only when `AppEnvironment.allowBadCertificates` is true. Default production configuration resolves to false.
- `android/app/build.gradle.kts` currently has no release minification/obfuscation configuration and the release signing config references the configured release keystore, with a repository comment indicating debug signing was previously used for local release runs. Actual APK signing and release artifact must be inspected.
- The app synchronizes server public keys over HTTPS using the platform TLS stack; the retrieved public keys are cached. The endpoint response itself does not currently demonstrate a separately pinned root of trust for key substitution. TLS trust validation is therefore a critical dependency. A controlled certificate/key-substitution test is still required.
- No APK artifact, Android emulator, rooted device, controlled TLS endpoint, or proxy capture was available through this repository-only execution. APK reverse-engineering, dynamic MITM, and runtime integrity tampering remain manual evidence items.

## Test status matrix

| Case | Automated test/evidence | Status |
|---|---|---|
| Header bypass in production | Existing StrictAsymmetricCryptoTest + new variant test | Added; execution pending |
| Query/body bypass | Existing query test + new body/query test | Added; execution pending |
| Malformed/low-order key before controller | Existing malformed test + new low-order middleware test | Added; execution pending |
| Conflicting header/envelope keys | Existing StrictAsymmetricCryptoTest | Existing coverage; rerun pending |
| POS cross-tenant access | Existing ownership coverage reviewed; complete hostile-ID matrix not yet established | Open |
| Unauthorized financial mutation | No complete state-diff proof established yet | Open |
| Financial replay | Existing IdempotencyAndOutboxIntegrityTest covers service lifecycle; route-level financial replay proof remains open | Partial |
| Device mismatch | Existing SessionSecurityHardeningTest | Existing coverage; rerun pending |
| Concurrent session invalidation | Not yet proven by deterministic concurrent integration test | Open |
| File exemption boundaries | New middleware boundary test; FileGateway authorization integration still open | Added; execution pending |
| TLS invalid certificate | New `app_environment_security_test.dart` confirms production default `allowBadCertificates == false`; no controlled invalid-certificate endpoint test yet | Source-level test passed in CI; dynamic evidence pending |
| Server public-key substitution | Trust-chain analysis only; controlled substitution test required | Manual evidence pending |
| APK reverse engineering | Build configuration reviewed; no built release APK available | Manual evidence pending |
| Integrity/tamper bypass | No rooted test device or instrumented APK available | Manual evidence pending |

## Important interpretation

A source review or unit test does not establish that the live deployed host has the same configuration. The report must be updated with CI runs tied to the final tested SHAs, plus staging evidence for TLS, file authorization, financial side effects, and modified-client behavior. No overall security pass is claimed.


## Android release APK static-analysis pipeline

- Main Android manifest now explicitly sets `android:allowBackup="false"` and `android:usesCleartextTraffic="false"`.
- The only cleartext exception is declared in `src/debug/AndroidManifest.xml` for local development builds; release builds retain cleartext disabled.
- Added `.github/workflows/security-android-verification.yml`: builds a release-configured APK with `APP_ENV=prod`, using an ephemeral CI-only signing key (never a production signing key).
- The workflow runs Android manifest/signature/DEX inspection and decompiles DEX/Java classes with pinned JADX 1.5.7, then scans DEX and Flutter `libapp.so` for selected private-key/token patterns and reports exported components and TLS/WebView review candidates.
- The APK and inspection report are uploaded as a short-lived CI artifact for manual review.
- The current Gradle release block does not enable R8 minification; absence of an R8 mapping file is recorded as a review finding, not treated as proof of protection.
- The release verification build now uses Flutter Dart obfuscation with `--obfuscate --split-debug-info`; the inspection script requires the generated Dart symbol files to exist. These symbols are retained only in the short-lived CI artifact for controlled diagnostics. This does not make AOT code impossible to reverse engineer.
- JADX does not reconstruct Flutter Dart AOT business logic from `libapp.so`; Dart AOT dynamic/static analysis and runtime instrumentation remain separate evidence requirements.
- The first successful production-configured APK build used the corrected ephemeral JKS signing key. The initial JADX run returned exit code 3 after emitting partial decompilation (71 decompiler errors); the workflow was adjusted to preserve its log/output and explicitly report partial JADX status rather than silently treating it as a complete decompilation. The latest obfuscated build and updated inspection script are running on the current PR head.


## File-route integration verification

The backend PR adds route-level tests for:
- Public media route returning its original binary payload and image content type without JSON encryption.
- Private signed-file route rejecting an unsigned URL before streaming.
- Unknown signed storage namespaces failing closed.
- Platform administrators being unable to retrieve orphaned expense attachments without a persisted ownership record.

These tests are awaiting completion of Laravel CI on the latest backend PR head.

## Server public-key substitution trust-chain finding

Source review of `AppCryptoService._syncServerPublicKeys` found that the client accepts syntactically valid X25519 and Ed25519 public keys from `/security/public-keys` and writes them to persistent storage before authenticating the keyset with an independent trust anchor. `verifyDigitalSignature` uses the Ed25519 public key obtained from that same response, so it does not independently authenticate that response.

- Current protection: HTTPS certificate validation by the platform trust store; the production HTTP client does not accept bad certificates.
- Expected result for an untrusted-certificate MITM: TLS handshake must fail and no attacker keyset may be cached.
- Residual gap: there is no separately pinned root signing key or signed keyset/rotation chain. An attacker able to terminate TLS using a certificate accepted by the device trust store could replace both public keys and poison the persisted cache.
- Added `api_service_tls_security_test.dart`: it starts a local HTTPS server with a self-signed certificate that returns a forged X25519/Ed25519 keyset and uses the actual `ApiService`-configured `IOHttpClientAdapter` to verify the handshake fails before the server receives an HTTP request. CI execution is pending.
- Status: the untrusted-certificate MITM case is **automated but pending CI**. The independent root-key/signature-chain gap remains **not passed**. It requires an out-of-band root signing key, backend secret provisioning, keyset signatures, and a rotation/overlap policy. We did not invent or embed a signing secret in source control.


## Application integrity / tamper-control finding

Repository-wide source search for Play Integrity, SafetyNet, root/jailbreak detection, debugger detection, signature verification of the installed APK, and runtime tamper detection found no implementation. Therefore there is currently no app-side integrity control whose disablement or bypass can be tested. This is recorded as a missing security capability, not a passing test. A future control must be server-verified (for example, Play Integrity verdicts bound to a server challenge and request/session) because a local boolean or self-check can be patched in a repackaged APK.

## Android release artifact — first direct review (2026-12-01)

The Android Security APK Verification workflow completed successfully on source SHA `de56cb65e063516970d119037654dd54b567bc5d` (run `46519745339`). Its short-lived artifact `15427213445` was downloaded and inspected directly.

### Verified from the produced APK
- Production-configured release APK built successfully (103,652,260 bytes); package `com.smartix.netsales`.
- Merged manifest: `debuggable=false`, `allowBackup=false`, `usesCleartextTraffic=false`.
- APK signature verifies under APK Signature Scheme v2. The certificate is explicitly an ephemeral CI test identity, SHA-256 `8b3f48898009e010d9563aab34ec3b39959f43350d0278b234dfee4a0c98a36d`; it is not the production release certificate and cannot establish production signing-key custody.
- R8 mapping exists; Dart obfuscation symbol files exist for arm, arm64, and x64.
- No configured private-key / AWS / GitHub / Stripe secret patterns were found in the two DEX payloads or Flutter `libapp.so`. This is a pattern scan, not proof that the binary contains no secrets.
- The merged manifest reports exported components; those protected by system-level permissions are visible in the report and still require component-specific review.

### Newly discovered optional TLS-bypass capability in the bundled dependency
Direct JADX output revealed the following code in the bundled `background_downloader 9.6.6` Android implementation:
- `d5.n1` implements `X509TrustManager`; its `checkServerTrusted` and `checkClientTrusted` methods only perform non-null checks and do not validate the certificate chain.
- `d5.m` constructs that trust manager and installs its SSL socket factory through `HttpsURLConnection.setDefaultSSLSocketFactory(...)`, logging that certificate validation is bypassed.
- The plugin method-channel handler exposes this through `configBypassTLSCertificateValidation`.
- This is a dangerous optional process-wide bypass capability in the shipped dependency. Repository source/AOT string review found no application-side call/configuration reference. Therefore this is currently recorded as **bundled optional capability with no app-side activation reference found**, not as proof that normal app traffic is currently bypassed. Runtime invocation remains untested and must not be assumed impossible under instrumentation.
- The plugin configuration must remain disabled. A new APK inspection rule and four unit tests now detect the permissive trust manager + process-wide override pair, block if an application-side configuration reference is present, and otherwise emit an explicit manual-review finding.

### Static inspection limitations
- JADX 1.5.7 emitted 6,726 Java files but exited with status 3 after 71 decompiler errors. Its output is partial; it is not complete reverse engineering.
- JADX does not decompile Flutter Dart AOT logic from `libapp.so`; the symbol files support controlled symbolization, not prevention of reverse engineering.
- The CI artifact uses a temporary test signing key. Production keystore signing and fingerprint comparison remain open.
- No emulator/rooted-device dynamic analysis, actual MITM proxy test, certificate-trust-store compromise test, runtime method-channel invocation test, repackaged APK test, or runtime attestation bypass test has been completed.

### Latest CI and outstanding gates
- Run `46519745339` on SHA `de56cb65e063516970d119037654dd54b567bc5d`: Android security-focused tests + release APK build + static inspection + artifact upload **passed**.
- Run `46519745306` on the same SHA: Flutter quality gate **failed**. Full suite: **707 passed, 2 failed**. Failures: `auth_remote_data_source_lifecycle_test.dart` (instance identity expectation) and `custom_bottom_sheet_logout_navigation_test.dart` (10-minute timeout). These are pre-existing/out of this security PR's scope and were not changed.
- The TLS-bypass scanner/test enhancement is now committed on this branch. Four scanner unit tests were executed locally and passed. CI was triggered for the branch; its latest runs must be checked against the final branch SHA before this evidence is treated as CI-verified.
- Backend PR `smartixit/netsales_api#61` remains draft. Latest observed head CI run `46519450820` failed aggregate quality gates: 515 PHPUnit passed and the sole test failure was the explicitly excluded `UserSeederTest` password assertion at line 36; global PHPStan also reported existing repository-wide findings. The backend PR description records these exclusions and the remaining POS update/delete/restore and deterministic concurrency work.
- No overall security approval is claimed. Both PRs remain draft and must not be merged until their exact-head CI is reviewed and the remaining dynamic/security gaps are either closed or explicitly accepted by the security owner.
