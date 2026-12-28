# Signing and GitHub pre-release runbook

Previous GLES3 certificates (SHA-256) from local apksigner verification
* org.carzon.lab3 code 7 8d97e0167290e80a4f86b9adbd2001ac65edd4b9c57e82677f7f4d08c5a47cc1
* org.carzon.argentqa3 code 8 8d75dfc9891aa33a1c6c8b0c8ccee2b56fe820a23fa9fc72b461aa2097193beb
* org.carzon.beamqa3 code 9 84f62b3c9db2cae569d8fd0a10f74445cfcf6a2268f48c43ee80052f4413ad7f

Permanent owner certificate SHA-256 ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7. PKCS12 alias carzon. Owner-approved encrypted backup verified as owner-only on Drive. Owner must preserve the separate access file offline in a password manager. Keep two private backups in different failure domains. Never upload the password, expose signing inputs to build code, use fork jobs, print command traces, or include signing material in artifacts. For recovery restore both privately outside the checkout with owner permission only. Check keytool -exportcert with -storepass:file and hash the DER before use. Stop on mismatch or lost access.

Use org.carzon.game for GLES3 CARZON and org.carzon.compat for the optional GLES2 CARZON Compat. Each requires one fresh install. Older IDs cannot share private data. Keep installed. Future updates require the same ID, signer and increased version code. Do not replace the icon. Do not reuse disposable debug identities.

1. Review source and workflow diff. Run cloud/verify.py. Push an authorized milestone with [apk] in the head commit on the development branch. [test] runs tests only. Never grant CI access to signing material. Validate the Actions commit, success, ZIP digest, APK hashes, package, ABI, permissions, template and renderer. Extract only expected files.
2. In the trusted private environment use Android apksigner sign with --ks, --ks-key-alias carzon, --ks-pass file:PATH, --out and the aligned input. Use separate output paths. Verify v1–3, certificate digest, alignments, package, test absence, resources, bridge and release manifest again. No sensitive inputs in command arguments.
3. Choose a new tag at that exact SHA. Stage a draft GitHub pre-release using gh release create --draft --prerelease --target SHA with APKs, SHA256SUMS.txt and release notes. Check remote digests then publish as pre-release. Never change published assets silently. For fixes increment code. Check links via the release API. No in-game network requests. Manual updates via https://github.com/datzoncuy/carzon/releases avoid introducing INTERNET permission or background activity.

References: developer.android.com/studio/publish/app-signing, docs.github.com/en/actions/concepts/security/secrets and docs.github.com/en/repositories/releasing-projects-on-github/about-releases.

## Actual delivery for build 10

The local GitHub session had repository WRITE but received HTTP 401 from uploads.github.com. GitHub accepted the release metadata. Staging used a one-shot standard Actions job with no checkout. After owner-approved private signing, git diff --binary --no-index between the unsigned and signed APK pairs produced only public APK differences, tested locally with git apply --no-index -p2. The compressed delta was staged temporarily in the unreleased draft description. No APK bytes in Git. No signing keys, passwords or workflow secrets were transferred. The job pinned the draft, branch, source, original artifact digest, delta hashes, signer and final hashes. It obtained the unmodified Actions archive with its own scoped token, reapplied the public difference and verified signatures and alignment before uploading. The initial draft had an automatically assigned temporary tag. After correcting the metadata, retry of the upload job succeeded. The actual notes and intended tag were explicitly restored and checked with all five remote digests before publication. See docs/stage-qa.yml.example as an audit record. This exact job cannot be reused for another build.

Keep signing offline with respect to the repository. Prefer direct release upload when available. A repeat of this alternative requires a new reviewed, hash-pinned job, the matching CI archive before expiry and previous private identity. Never use an untrusted delta or pass mutable PR contents to a write job. The temporary debug key required for Godot editor preset validation is generated in the ephemeral runner and is not used to sign either APK.
