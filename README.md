# Red's Ultimate RVC ❤️🎧🎤

A branded ARM64 Android RVC voice-conversion app based on the open-source Ultimate RVC Mobile engine by Sharl210.

## Visual design update

The current premium mobile studio redesign uses a restrained black-and-crimson palette, clearer navigation hierarchy, refined tool cards, and explicit local-capability disclosures. The Android engineering branch adds a native RVC v2 PTH inference path, on-phone FAISS index conversion, an offline song-cover workflow, and first-use downloads for the large HuBERT/RMVPE feature models so they no longer inflate the APK. Full model training and physical Galaxy A12 qualification remain separate milestones.

## What is included

- Native on-device RVC v2 PTH inference for compatible 768-dimensional / 100-fps checkpoints. A user-supplied ONNX voice model is not required; ONNX Runtime is an internal feature-extraction and source-separation dependency. HuBERT/RMVPE feature models are downloaded on first conversion, integrity-checked, and cached privately for later offline use. The app asks before the first large download (about 706 MiB) and recommends Wi-Fi and at least 1 GB free storage.
- Audio conversion controls, progress, resumable chunk processing and generated-audio playback/export.
- Android Storage Access Framework imports for model, index and audio files; extensions are checked after selection so Samsung My Files does not pre-grey `.pth` / `.index` files.
- Voice-model library for compatible `.pth` checkpoints and `.pt` / `.zip` source-only files, with optional matching original `.index` retrieval files.
- On-phone conversion of compatible 768-dimensional RVC v2 FAISS `.index` files to `.mobile.index` for ONNX inference, while retaining the original FAISS file for native PTH retrieval.
- Offline Spleeter vocal/accompaniment separation, internal feature extraction, native PTH vocal conversion and local mix-back for PCM WAV song-cover processing; intermediate vocal/backing previews are available.
- Voice Changer and experimental realtime modules.
- In-app Voice Dataset Lab for recording, importing, organising, reviewing and exporting samples. This is dataset preparation, not neural model training; the app does not currently claim to train a new RVC checkpoint on the Galaxy A12.
- English interface, Red's original logo artwork and creator-channel link.
- No mandatory cloud inference, subscription or paid service.

The app targets Android ARM64 (API 24+). Performance and memory use depend heavily on the handset. The Samsung Galaxy A12 has not been certified by physical-device testing in CI.

## Important feature boundaries

These are deliberate capability disclosures, not hidden menu items:

| Feature | Current status |
|---|---|
| User-supplied ONNX voice model | Not required; import a supported native RVC v2 `.pth` checkpoint instead |
| `.pth` import | Native inference included for RVC v2, 768-dimensional / 100-fps checkpoints in Song Covers |
| `.pt` import | Storage only; not runnable |
| `.pth` conversion | Genuine native RVC v2 PTH-to-audio conversion is included; optional matching FAISS `.index` retrieval search and blending are applied directly without exporting the checkpoint to ONNX |
| Standard FAISS `.index` conversion | Included on phone for compatible 768-dimensional RVC v2 indexes; other dimensions/layouts are rejected |
| `.mobile.index` | Legacy mobile-index format; not required for native PTH conversion, which uses the original matching `.index` |
| Voice model training | Dataset Lab prepares and exports samples; a separate genuine RVC v2 CPU training workflow on GitHub Actions trains the model and index (not on the phone) |
| Vocal separation / song-cover pipeline | Included; local Spleeter separation, internal feature extraction, native PTH conversion and mix-back. PCM WAV input; Galaxy A12 runtime QA still required |
| Realtime RVC | Experimental; Android routing and performance may stutter |

Changing a file extension does not convert a model or index. The model and index screens explain unsupported formats rather than pretending a conversion happened.

## Build and automated checks

GitHub Actions builds the ARM64 APK, compiles the offline Sherpa-ONNX separation bridge and bundles the separation models, then runs:

1. Flutter static analysis.
2. Flutter widget/unit tests.
3. Upstream Python static regression tests.
4. APK zip alignment and signature verification.
5. Checks that the HuBERT and RMVPE feature models are published as separate release assets and are excluded from the APK; checks the bundled offline separation assets.
6. SHA-256 generation for the APK.
7. Real-model PTH-to-audio acceptance test and Android ARM64 native PTH compilation.
8. FAISS mobile-index exporter build and APK packaging checks.

Workflow: [Build Red's Ultimate RVC](https://github.com/GiggleLootCoin/RedsUltimateRVC/actions/workflows/build-apk.yml)

A passing CI build proves compilation and the listed automated checks; it does not replace installation and runtime testing on a physical Galaxy A12. Source separation is computationally heavy and must be tested on a full-length song for memory use, heat and audio integrity.

## Persistent Android signing (important for updates)

Without a private persistent keystore, GitHub Actions uses its temporary runner debug key. That is suitable for a test install, but a later APK may have a different signature and Android may refuse an in-place update. You may need to uninstall the previous test APK first.

To enable stable updates, create one private Android keystore and keep it safe. Never commit it to this public repository.

Create the keystore in a trusted environment with Java's `keytool`:

```sh
keytool -genkeypair -v -keystore red-rvc-release.jks -alias red-rvc -keyalg RSA -keysize 2048 -validity 10000
```

Base64-encode the keystore as one uninterrupted line, then open this repository's **Settings → Secrets and variables → Actions** on GitHub and add these repository secrets:

- `RED_RVC_KEYSTORE_BASE64` — the one-line Base64 keystore contents.
- `RED_RVC_STORE_PASSWORD` — keystore password.
- `RED_RVC_KEY_ALIAS` — normally `red-rvc`.
- `RED_RVC_KEY_PASSWORD` — key password.

The workflow validates the key and signs subsequent APKs with it automatically. Keep a secure backup of the keystore and passwords. If they are lost, future APKs cannot update installations signed with that key.

## Credits and licence

The local Android inference implementation is based on [Ultimate RVC Mobile](https://github.com/Sharl210/ultimate-rvc-mobile) by Sharl210. This repository is a separate branded distribution and does not claim ownership of the underlying inference implementation. Refer to the upstream repository and its licence for the engine's terms.


## Native RVC v2 PTH and FAISS support (engineering branch)

- Supported native PTH inference: standard RVC v2 checkpoints with 768-dimensional features and 100-fps timing. Other checkpoint profiles are rejected rather than guessed.
- Compatible standard FAISS `.index` files can be converted locally to `.mobile.index` for ONNX inference; the original `.index` is retained locally and can be loaded by the native PTH converter for retrieval blending.
- The native PTH route applies optional FAISS retrieval blending from the original matching 768-dimensional `.index`; `.mobile.index` remains available for ONNX inference. `.pt` and `.zip` files remain storage-only.
- Song Covers uses the local native PTH path when a supported `.pth` voice is selected, otherwise the ONNX route.
- Dataset preparation stays on the phone. Optional genuine RVC v2 CPU training runs on GitHub Actions and requires the user to upload the exported dataset ZIP. Never upload private recordings without understanding that disclosure.
- The current branch is an engineering build. The HuBERT and RMVPE feature models are distributed separately and cached after first download, reducing APK size; Spleeter separation assets and native runtimes remain bundled. Physical Galaxy A12 testing for installation, speed, memory, heat, and audio quality remains required before a production release.
