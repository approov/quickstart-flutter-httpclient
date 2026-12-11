# Approov Tutorial: Flutter HttpClient

**This tutorial is for Flutter apps on Android and iOS that use the [http package](https://pub.dev/packages/http) or the `dart:io` [HttpClient](https://api.dart.dev/stable/latest/dart-io/HttpClient-class.html) for their API calls.** It adds Approov to a sample app with the [Approov Flutter HttpClient package](https://github.com/approov/approov-service-flutter-httpclient). Using another language or networking library? See the [other quickstarts](https://approov.io/resource/quickstarts/).

The sample app, Shapes, asks an API for a random shape. Right now, anyone who copies the app's API key gets a shape too. **After this tutorial, only your app does.**

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/how-it-works-dark.svg">
  <img alt="Now the Shapes app and anyone with a copied API key both get a shape. After this tutorial the app proves to the Approov cloud that it is genuine, gets a token and sends it with a signed request, so a copied key is rejected." src="readme-images/how-it-works-light.svg">
</picture>

## How the Flutter HttpClient package works

You don't rewrite your networking code. `ApproovClient` is an `http.Client`, and `ApproovHttpClient` is a `dart:io` `HttpClient`. Send your requests through one of them, and it adds what Approov needs to each one. In this tutorial that is a one-line change, in step 6.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/package-dark.svg">
  <img alt="Your code builds requests as before and sends them through an ApproovClient, which is an http.Client. On each request it adds the Approov token, fills in secure strings, signs the request if you turn it on, and checks the connection goes to the real API. It uses the Approov SDK, which talks to the Approov cloud." src="readme-images/package-light.svg">
</picture>

To add Approov to your own app later, follow the [package README](https://github.com/approov/approov-service-flutter-httpclient).

## What you will do

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/journey-dark.svg">
  <img alt="What the API checks as you go: API key only at step 1, an Approov token from step 7, a signature from step 8, and at step 9 the API key is delivered at runtime as a secure string." src="readme-images/journey-light.svg">
</picture>

Nine steps, about 20 minutes. Each line of code you change is marked with a `STEP` comment and its number.

## Before you start

* An Approov account. Your **config string** is in your onboarding email.
* The [Approov CLI](https://docs.approov.io/getting-started/cli-installation/), signed in. Step 9 needs an admin role.
* [Flutter](https://docs.flutter.dev/get-started/install) 3.29.2 or later, set up for Android or iOS.
* For Android: an emulator or phone with Android 6.0 or later.
* For Android: JDK 17 or 21. This project's Gradle 8.10.2 does not run on JDK 25, which the current Android Studio bundles. Point Flutter at your JDK with `flutter config --jdk-dir <path>`.
* For iOS: [Xcode](https://developer.apple.com/xcode/) 27.2 or later, [CocoaPods](https://cocoapods.org), and an iPhone simulator or an iPhone with iOS 15 or later.
* This repo:

    ```sh
    git clone https://github.com/approov/quickstart-flutter-httpclient.git
    ```

## Run it

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-1-dark.svg">
  <img alt="Step 1 of 9, run it. Changes: run the app." src="readme-images/step-1-light.svg">
</picture>

### Run the app

Start an emulator or simulator, or plug in a phone. Then run the app from the `example` folder:

```sh
cd quickstart-flutter-httpclient/example
flutter run
```

Tap **Get shape**.

<img src="readme-images/shapes-good.png" width="240" alt="The Shapes app showing a square, with only the API key segment of the protection meter filled">

The meter at the top shows what the API checks. Right now it checks only an API key, and the key is inside the app. **Anyone who copies the key gets a shape too.**

<details>
<summary>What else is on the screen</summary>

* **Say hello** checks that the app can reach `https://shapes.approov.io/hello`.
* When a request fails, the card under the shape says why and what to check.
* Each result is also logged in the `flutter run` terminal, for example `Shapes GET /v3/shapes 400 token_missing <request ID>`. Include that line if you contact Approov support.
* Each request sends `X-Approov-Quickstart: quickstart-flutter-httpclient`, so the Shapes API can count how many people reach each step.
* You change only `example/lib/main.dart`, plus `pubspec.yaml` and `ios/Podfile` in step 2. The screen and the request code are in `example/lib/shapes/`.
</details>

## Set up Approov

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/part-setup-dark.svg">
  <img alt="You change pubspec.yaml, the Podfile and main.dart, and run approov api -add and approov forcepass -getDevKey in the terminal, so the Approov cloud knows your API and your app." src="readme-images/part-setup-light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-2-dark.svg">
  <img alt="Step 2 of 9, set up Approov. Changes: pubspec.yaml, Podfile." src="readme-images/step-2-light.svg">
</picture>

### Add the package

1. In `example/pubspec.yaml`, uncomment the `STEP 2` line:

    ```yaml
      approov_service_flutter_httpclient: ^3.7.0
    ```

2. For iOS with CocoaPods (Flutter 3.29 to 3.43, or Swift Package Manager turned off), also uncomment the `STEP 2` line in `example/ios/Podfile`. The Approov SDK pod comes from GitHub, not from the CocoaPods trunk:

    ```ruby
      pod 'approov-ios-sdk', :git => 'https://github.com/approov/approov-ios-sdk.git', :tag => '3.7.0'
    ```

    With Swift Package Manager, leave it commented: the package brings the SDK itself, and the pod would add a second copy.

3. Stop the app if it is running, and get the package:

    ```sh
    flutter pub get
    ```

The package brings in the Approov SDK 3.7.0 for Android and iOS.

<details>
<summary>Swift Package Manager</summary>

Swift Package Manager is the default from Flutter 3.44. The package then adds the Approov SDK as a Swift package, so the `Podfile` line stays commented. More in the [package README](https://github.com/approov/approov-service-flutter-httpclient#ios).
</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-3-dark.svg">
  <img alt="Step 3 of 9, set up Approov. Changes: terminal." src="readme-images/step-3-light.svg">
</picture>

### Tell Approov about the API

```sh
approov api -add shapes.approov.io
```

<details>
<summary>Why</summary>

The package adds an Approov token only to requests to domains you add here. Approov signs tokens for `shapes.approov.io` with a key the Shapes API knows, so the API can check them.
</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-4-dark.svg">
  <img alt="Step 4 of 9, set up Approov. Changes: main.dart." src="readme-images/step-4-light.svg">
</picture>

### Start Approov when the app starts

In `example/lib/main.dart`, uncomment the `STEP 4` import and the `STEP 4` line in `main()`. Replace `<enter-your-config-string-here>` with your config string:

```dart
import 'package:approov_service_flutter_httpclient/approov_service_flutter_httpclient.dart';
...
  await ApproovService.initialize('<enter-your-config-string-here>');
```

The config string tells the Approov SDK which account your app belongs to, and holds that account's public key. It looks like `#123456#K/XPlLtfcwnWkzv99Wj5VmAxo4CrU267J1KlQyoz8Qo=`. It is not a secret. If you can't find it, run `approov sdk -getConfigString`.

<details>
<summary>Why the await</summary>

`initialize` resets the package's settings when it succeeds. The lines you uncomment in steps 5, 8 and 9 come after it, so they must wait for it. In your own app, catch an `ApproovException` from `initialize`, as the [package README](https://github.com/approov/approov-service-flutter-httpclient#initializing) shows.
</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-5-dark.svg">
  <img alt="Step 5 of 9, set up Approov. Changes: terminal, main.dart." src="readme-images/step-5-light.svg">
</picture>

### Let your debug build pass

1. Get your account's development key:

    ```sh
    approov forcepass -getDevKey
    ```

2. In `main.dart`, uncomment the `STEP 5` import and the three `STEP 5` lines in `main()`, under the `STEP 4` line. Replace `<enter-your-dev-key-here>` with the key:

    ```dart
    import 'package:flutter/foundation.dart';
    ...
      if (kDebugMode) {
        await ApproovService.setDevKey('<enter-your-dev-key-here>');
      }
    ```

**Never ship the dev key.** Any app that holds it passes Approov's checks. `kDebugMode` keeps it out of release builds. Don't commit it to a public repo either.

<details>
<summary>Why, and other ways</summary>

Approov gives a valid token only to an app it recognizes, on a device that passes your security policy. A debug build on an emulator or simulator fails those checks. The [development key](https://docs.approov.io/operations/app-signing-certificates/development-and-testing/#using-a-development-key) makes a build that holds it pass, on Android and iOS, also under the debugger. The line comes after `initialize`, because `setDevKey` fails before Approov starts.

Other ways:

* On Android, register your debug certificate as a [development certificate](https://docs.approov.io/operations/app-signing-certificates/development-and-testing/):

    ```sh
    approov appsigncert -add ~/.android/debug.keystore -storePassword android -autoReg -dev
    ```

* Force one device to pass. Run the app once with Approov, then run `approov forcepass -addDevice latest`.
* On an iPhone, [register your Apple development certificate](https://docs.approov.io/getting-started/add-app-signing-certificates/).
</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-6-dark.svg">
  <img alt="Step 6 of 9, set up Approov. Changes: main.dart." src="readme-images/step-6-light.svg">
</picture>

### Send requests through Approov

In `main.dart`, swap the two `STEP 6` client lines:

```dart
//final http.Client _client = http.Client();
final http.Client _client = ApproovClient();
```

<details>
<summary>What this client does</summary>

For each request to a domain you added in step 3, it:

* fetches an Approov token and sends it in the `Approov-Token` header
* checks that the connection goes to the real API, using Approov's [Managed Trust Roots](https://docs.approov.io/security-configuration/dynamic-pinning/#managed-trust-roots), so a proxy can't read or change the request

**Say hello** uses the same client. `/hello` does not check the token.

If your app uses the `dart:io` `HttpClient` directly, use `ApproovHttpClient()` in its place.
</details>

## Prove it's your app

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/part-token-dark.svg">
  <img alt="The app proves to the Approov cloud that it is genuine and gets a token. Its request carries the API key, the Approov token and a signature, and the Shapes API checks all three." src="readme-images/part-token-light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-7-dark.svg">
  <img alt="Step 7 of 9, prove it's your app. Changes: main.dart, run the app." src="readme-images/step-7-light.svg">
</picture>

### Check the Approov token

In `main.dart`, change `v1` to `v3` in `API_VERSION`:

```dart
const String API_VERSION = 'v3';
```

Run the app with `flutter run` and tap **Get shape**. You should see:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/meter-v3-dark.svg">
  <img alt="Protection meter with API key and Approov on, Signature off" src="readme-images/meter-v3-light.svg">
</picture>

**A copied key is no longer enough.** The v3 endpoint also needs a valid Approov token, and only your app, on a device that passed Approov's checks, gets one. No shape? See [If you don't get a shape](#if-you-dont-get-a-shape).

<details>
<summary>Why not hot reload</summary>

The package has native code, so the app needs a full build after step 2. In steps 8 and 9, stop the app and run it again too. A hot reload (`r`) does not pick up these changes, because `main()` reads the URL, the API key and the Approov settings only once.
</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-8-dark.svg">
  <img alt="Step 8 of 9, prove it's your app. Changes: main.dart, terminal, run the app." src="readme-images/step-8-light.svg">
</picture>

### Sign each request

1. In `main.dart`, uncomment the `STEP 8` line.
2. Put each app install's public key in its token, so the API can check signatures:

    ```sh
    approov policy -setInstallPubKey on
    ```

3. In `main.dart`, change `v3` to `v5` in `API_VERSION`.

Run the app again and tap **Get shape**. You should see:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/meter-v5-dark.svg">
  <img alt="Protection meter with API key, Approov and Signature all on" src="readme-images/meter-v5-light.svg">
</picture>

<details>
<summary>Why sign requests</summary>

A token proves the app is genuine, but someone who captures a token could attach it to a different request until it expires. A signature covers the request itself, and is made with a key that never leaves this app install: it is held in the Android Keystore or the iOS Secure Enclave. The package adds `Signature` and `Signature-Input` headers to each request that carries a token.

The `STEP 8` line must come after `initialize`, because `initialize` resets the configuration. If message signing is off for your account, you still get a shape, and the meter says the requests are not signed. More in [message signing](https://github.com/approov/approov-service-flutter-httpclient/blob/main/ADVANCED.md#message-signing).
</details>

## Runtime Secrets

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/part-secret-dark.svg">
  <img alt="Your code sends a placeholder. The Approov package swaps in the real key, which the Approov cloud delivers at runtime as a secure string only to a genuine app, and the Shapes API gets the real key." src="readme-images/part-secret-light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="readme-images/step-9-dark.svg">
  <img alt="Step 9 of 9, Runtime Secrets. Changes: main.dart, terminal, run the app." src="readme-images/step-9-light.svg">
</picture>

### Deliver the API key at runtime

Use this when you can't change the API, for example when a third party runs it. With Approov Runtime Secrets, the key no longer ships in your app. Approov stores it as a **secure string** and delivers it at runtime, only to your genuine app.

1. In `main.dart`, change `v5` back to `v1` in `API_VERSION`, and replace the API key with a placeholder:

    ```dart
    const API_KEY = "shapes_api_key_placeholder";
    ```

2. Store the real key in Approov as a secure string:

    ```sh
    approov secstrings -addKey shapes_api_key_placeholder -predefinedValue yXClypapWNHIifHUWmBIyPFAm
    ```

3. In `main.dart`, uncomment the `STEP 9` line.

Run the app again and tap **Get shape**. You get a shape, **but the key is no longer in the app.** The app sends the placeholder, and the package swaps in the secure string just before the request leaves, only on a device that passed Approov's checks.

<details>
<summary>More about secure strings</summary>

The `STEP 9` line tells the package that the `api-key` header holds the name of a [secure string](https://docs.approov.io/backend-integration/secure-strings/). You can use both approaches in one app: tokens for the APIs you run, secure strings for the ones you don't.
</details>

## If you don't get a shape

The card under the shape says what went wrong. Tap the copy button to copy the request ID for support.

<img src="readme-images/shapes-token-missing.png" width="240" alt="The Shapes app showing a token_missing rejection with a hint">

| The card shows | Check |
|---|---|
| `token_missing` | Step 6 is done, and `approov api -list` shows `shapes.approov.io` (step 3). |
| `token_signature_invalid` | The device failed Approov's checks. Check the dev key in step 5, and that you run a debug build. |
| `api_key_invalid` | In step 9, check the `secstrings` command and the `STEP 9` line. |
| Not sent, with an ARC | Approov stopped the request. Send the ARC to support, or [decode it](https://docs.approov.io/app-integration/frontend/attestation/#decoding-an-attestation-response-code). |
| Not sent, pinning check | A proxy such as Charles or mitmproxy is intercepting traffic. Turn it off. |

If the app stays on its launch screen, `initialize` did not accept the config string in step 4. The `flutter run` terminal shows `Unhandled Exception: ApproovException`. Copy the config string again.

<details>
<summary>Still stuck</summary>

* See why a device failed: turn on the package's debug log, then look in the `flutter run` terminal for the `ApproovService` line for `shapes.approov.io` and its `arc` value. More in [diagnostics](https://github.com/approov/approov-service-flutter-httpclient/blob/main/ADVANCED.md#diagnostics). Add this line after the `STEP 4` line:

    ```dart
      ApproovService.setLoggingLevel(ApproovLogLevel.DEBUG);
    ```

* See your account's results with `approov metrics`. They show up within a minute.
* If your device fails your security policy, for example because it is rooted, force the device that fetched a token most recently to pass:

    ```sh
    approov forcepass -addDevice latest
    ```
</details>

## Next: your own app

The Shapes API did the server side for you. For your own app:

1. Add Approov with the [package README](https://github.com/approov/approov-service-flutter-httpclient).
2. [Check Approov tokens on your backend](https://docs.approov.io/getting-started/integrate-backend/). Until your backend checks them, your API is not protected.
3. [Register your release signing certificate](https://docs.approov.io/getting-started/add-app-signing-certificates/).
4. [Go live](https://docs.approov.io/getting-started/go-live/): monitor first, then reject requests without a valid token.

<details>
<summary>Dio and background isolates</summary>

* **Dio** sends its requests through a `dart:io` `HttpClient`. Give it an `ApproovHttpClient` instead:

    ```dart
    import 'package:dio/io.dart';
    ...
    final dio = Dio();
    dio.httpClientAdapter = IOHttpClientAdapter(createHttpClient: () => ApproovHttpClient());
    ```

    If you use Sentry, call `addSentry` after this, because Sentry replaces the adapter.

* **Background isolates** can use Approov too. Follow Flutter's [platform plugins in isolates](https://docs.flutter.dev/perf/isolates#using-platform-plugins-in-isolates), including `BackgroundIsolateBinaryMessenger.ensureInitialized`. Each isolate has its own state, so call `ApproovService.initialize` in each one, with the same config string, and wait for it.
</details>
