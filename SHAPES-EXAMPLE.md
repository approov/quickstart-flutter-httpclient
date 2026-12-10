# Shapes Example

This quickstart is written specifically for native Android and iOS apps that are written in [`Flutter`](https://flutter.dev/) and the [`Dart HTTPClient class from the dart:io library`](https://pub.dev/documentation/http/latest/http/Client-class.html) or the [`Flutter HTTP package`](https://pub.dev/packages/http) for making the API calls that you wish to protect with Approov. This quickstart provides a step-by-step example of integrating Approov into an app using a simple `Shapes` example that shows a geometric shape based on a request to an API backend that can be protected with Approov.

## WHAT YOU WILL NEED
* Access to a trial or paid Approov account
* The `approov` command line tool [installed](https://approov.io/docs/latest/approov-installation/) with access to your account
* [Android Studio](https://developer.android.com/studio) installed (version Ladybug 2024.2.2 is used in this guide) if you will build the Android app
* [Xcode](https://developer.apple.com/xcode/) installed (version 27.2 is used in this guide) to build the iOS app. Xcode 27 builds for iOS 15 or later, so the example app's deployment target is iOS 15.0.
* [Cocoapods](https://cocoapods.org) installed to support iOS building (1.17.0 used in this guide)
* [Flutter](https://flutter.dev) stable version 3.29.2 is used in this guide. Note that integration is not possible with stable versions earlier than Flutter 3.7.
* The contents of this repo


## RUNNING THE SHAPES APP WITHOUT APPROOV

The Shapes App is a simple Flutter application which uses the [Client class](https://pub.dev/documentation/http/latest/http/Client-class.html) of the Flutter [http package](https://pub.dev/packages/http) to make HTTP requests. The client runs on the [HttpClient class](https://api.dart.dev/stable/latest/dart-io/HttpClient-class.html) of the Dart IO library. The [README](README.md#using-approov-with-dart-io-httpclient) shows how to use Approov with `HttpClient` directly, and from [isolates](README.md#isolates).

Before building the Flutter Shapes app, make sure that your system is set up for Flutter development by following the instructions at [Flutter Get Started](https://flutter.dev/docs/get-started/install).

The tutorial steps change only three files: `example/pubspec.yaml`, `example/ios/Podfile` and `example/lib/main.dart`. `main.dart` holds the shapes server's URLs, the API key and the HTTP client. The screen and the request code are in `example/lib/shapes/`, and you do not need to change them.

To run the app on an attached device, open a shell terminal at the `quickstart-flutter-httpclient/example` directory and type:

```
flutter run
```

You should now be able to use the app to say hello and get shapes.

<p>
    <img src="readme-images/flutter-shapes-app-start.png" width="256" title="Shapes App">
</p>

The _Protection_ meter at the top shows which checks the shapes endpoint makes. It reads them from the path of the shapes URL in `main.dart`, so it changes as you follow this guide. Tap _Say hello_ to send a `GET` request to `https://shapes.approov.io/hello`. This tests that the app can reach the shapes server, and checks that you have built, installed and run the app correctly:

<p>
    <img src="readme-images/flutter-shapes-app-okay.png" width="256" title="Shapes App Good">
</p>

Tap _Get shape_ and you should see this (or a different shape):

<p>
    <img src="readme-images/flutter-shapes-app-square.png" width="256" title="Shape">
</p>

This contacts `https://shapes.approov.io/v1/shapes` to get the name of a random shape. This endpoint is protected with an API key that is built into the code, and therefore can be easily extracted from the app.

The card under the shape shows the result of the last request. When the server rejects a request, the card shows its reason, a _What to check_ hint and the request ID. Each request also writes one line to the log, for example:

```
Shapes GET /v1/shapes 200 - -
```

The line gives the path, the HTTP status (or `no-response` or `not-sent`), the error code and the request ID. Include it if you contact Approov support.

The subsequent steps of this guide show you how to provide better protection, either using an Approov Token or by migrating the API key to become an Approov managed secret.

See the following sections if you have a problem with building or running.

### Android Potential Issues
If the Android build fails with `Manifest merger failed : Attribute application@label value=([...]) from AndroidManifest.xml:11:9-46 is also present at [approov-sdk.aar] AndroidManifest.xml:12:9-41 value=(@string/app_name)`, then open `quickstart-flutter-httpclient/example/android/app/src/main/AndroidManifest.xml` in an editor and make the following changes.

- Add the schema as an attribute in the `manifest` tag:

```
    <manifest ...
        xmlns:tools="http://schemas.android.com/tools"
        ... >
```
- Add the `android:label` and `tools` attributes to the `application` tag:
```
    <application ...
        android:label="@string/app_name"
        tools:replace="label"
        ... >
```

### iOS Potential Issues
If the iOS build fails with an error related to `Pods-Runner` then navigate inside `ios` folder using `cd ios` and run `pod install`.

If the iOS build fails with `The iOS Simulator deployment target 'IPHONEOS_DEPLOYMENT_TARGET' is set to 12.0`, your Xcode builds only for iOS 15 or later. The example app and its `Podfile` already ask for iOS 15.0. Run `pod install` again so the pods pick up the setting.

If the iOS build fails with an error complaining about missing `.xcconfig` files, like for example `error: could not find included file Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig in search paths` you need to open the xcode workspace file `example/ios/ios/Runner.xcworkspace` and await for Xcode to reindex all the files. Then close the workspace and run the test app again.

If the iOS build fails with a signing error, open the Xcode project located in `quickstart-flutter-httpclient/example/ios/Runner.xcworkspace`:

```
open ios/Runner.xcworkspace
```

and select your code signing team in the _Signing & Capabilities_ section of the project.

Also ensure you modify the app's `Bundle Identifier` so it contains a unique string (you can simply append your company name). This is to avoid Apple rejecting a duplicate `Bundle Identifier` when code signing is performed. Then return to the shell and repeat the failed build step.

## ADDING APPROOV SUPPORT

Approov protection is provided through the `approov_service_flutter_httpclient` plugin for both, Android and iOS mobile platforms. This plugin handles all Approov related functionality, such as downloading and installation of Approov SDK library, initialization, managing of initial and update configurations, fetching of Approov tokens, adding these to API requests as necessary, and manages certificate public key pinning. The plugin also requests all necessary network permissions.

In the configuration file `quickstart-flutter-httpclient/example/pubspec.yaml` find the location marked with
```
# *** UNCOMMENT THE LINES BELOW FOR APPROOV ***
```
and add the dependency for the `approov_service_flutter_httpclient` package (line 37):

```yaml
  # *** UNCOMMENT THE LINES BELOW FOR APPROOV ***
  approov_service_flutter_httpclient: ^3.7.0
```

If you build the iOS app with CocoaPods, also open `quickstart-flutter-httpclient/example/ios/Podfile` and uncomment the Approov SDK pod (line 33). The SDK pod comes from GitHub, not from the CocoaPods trunk:

```ruby
  # *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
  # The Approov SDK pod comes from GitHub, not from the CocoaPods trunk
  pod 'approov-ios-sdk', :git => 'https://github.com/approov/approov-ios-sdk.git', :tag => '3.7.0'
```

With Swift Package Manager, the default from Flutter 3.44, you do not need this line.

In the source file `quickstart-flutter-httpclient/example/lib/main.dart` find the locations marked with a comment and change them:

1. Import the Approov service (line 28):

```Dart
// *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
import 'package:approov_service_flutter_httpclient/approov_service_flutter_httpclient.dart';
```

2. Create an Approov client (lines 46 to 50):

```Dart
// *** COMMENT THE LINE BELOW FOR APPROOV ***
//final http.Client _client = http.Client();

// *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
final http.Client _client = ApproovClient();
```

3. Initialize the Approov service in `main` (line 58):

```Dart
// *** UNCOMMENT THE LINE BELOW FOR APPROOV ***
await ApproovService.initialize('<enter-your-config-string-here>');
```

The `main` function is already `async`. Keep the `await`: a successful initialization resets the service configuration, so the `addSubstitutionHeader` and `setServiceMutator` calls that follow it are lost if they run before initialization completes.

The `<enter-your-config-string-here>` is a custom string that configures your Approov account access. This will have been provided in your Approov onboarding email.

### Select the Correct Shapes Endpoint

The Shapes server provides the app with shapes using multiple versions of an API. Initially version 1 is used that only checks the API key configured in the app. Version 3 (https://shapes.approov.io/v3/shapes) requires a valid Approov token to be passed in the request as well as the correct API key.

Now that we’re using Approov, let’s switch to use version 3 of the Shapes API. Edit the Dart source in `quickstart-flutter-httpclient/example/lib/main.dart` and find the line of code (line 33):

```Dart
const String API_VERSION = 'v1';
```
and change the version:

```Dart
const String API_VERSION = 'v3';
```

### Ensure the Shapes API is Added

In order for Approov tokens to be generated for `https://shapes.approov.io/v3/shapes` it is necessary to inform Approov about it:

```
approov api -add shapes.approov.io
```

Tokens for this domain will be automatically signed with the specific secret for this domain, rather than the normal one for your account. After a short delay of about 30 seconds the new API settings become active.

### Build and Run the App Again

Build the app on your preferred platform.

For iOS: Note that it may be necessary to run the command `pod update` in the `quickstart-flutter-httpclient/example/ios` directory first as the Flutter Shapes app is built using the CocoaPods dependency framework.

Install and run the app on a device and tap _Get shape_. The meter now shows the API key and Approov checks. Approov is fetching tokens, but the Shapes API is not returning valid shapes, because Approov does not recognize the app yet:

<p>
    <img src="readme-images/flutter-shapes-app-invalid.png" width="256" title="Invalid">
</p>

## ADD YOUR SIGNING CERTIFICATE TO APPROOV

You should add the signing certificate used to sign apps so that Approov can recognize your app as being official.

### Android
Add the local certificate used to sign apps in Android Studio. The following assumes it is in PKCS12 format:

```
approov appsigncert -add ~/.android/debug.keystore -storePassword android -autoReg
```

See [Android App Signing Certificates](https://approov.io/docs/latest/approov-usage-documentation/#android-app-signing-certificates) if your keystore format is not recognized or if you have any issues adding the certificate. 

### iOS
These are available in your Apple development account portal. Go to the initial screen showing program resources:

![Apple Program Resources](readme-images/program-resources.png)

Click on `Certificates` and you will be presented with the full list of development and distribution certificates for the account. Click on the certificate being used to sign applications from your particular Xcode installation and you will be presented with the following dialog:

![Download Certificate](readme-images/download-cert.png)

Now click on the `Download` button and a file with a `.cer` extension is downloaded, e.g. `development.cer`. Add it to Approov with:

```
approov appsigncert -add development.cer -autoReg
```

If it is not possible to download the correct certificate from the portal then it is also possible to [add app signing certificates from the app](https://approov.io/docs/latest/approov-usage-documentation/#adding-apple-app-signing-certificates-from-app).

> **IMPORTANT:** Apps built to run on the iOS simulator are not code signed and thus auto-registration does not work for them. In this case you can consider [forcing a device ID to pass](https://approov.io/docs/latest/approov-usage-documentation/#forcing-a-device-id-to-pass) to get a valid attestation.

## RUN THE SHAPES APP WITH API PROTECTION

Restart the application on your device to ensure a new Approov token is fetched, tap _Get shape_ and you should see this (or a different shape):

<p>
    <img src="readme-images/flutter-shapes-app-approoved.png" width="256" title="Shape with Approov">
</p>

Congratulations, your API is now Approoved!

> **NOTE:** Running the app on an emulator or simulator will not provide valid Approov tokens. You will need to ensure it always passes on your the device (see below).

## WHAT IF I DON'T GET SHAPES

If you still don't get a valid shape then there are some things you can try. Remember this may be because the device you are using has some characteristics that cause rejection for the currently set [Security Policy](https://approov.io/docs/latest/approov-usage-documentation/#security-policies) on your Approov account:

* Ensure that the version of the app you are running is signed with the correct certificate.
* Read the card in the app. Its _What to check_ hint says what the Shapes API found wrong with the request, and the `Shapes GET` log line has the request ID.
* Look at the Flutter logging for the device. Call `ApproovService.setLoggingLevel(ApproovLogLevel.DEBUG)` after `initialize` to log the result of each token fetch and the [loggable token](https://approov.io/docs/latest/approov-usage-documentation/#loggable-tokens). You can check the validity of the loggable token to find out any reason for a failure.
* Use `approov metrics` to see [Live Metrics](https://approov.io/docs/latest/approov-usage-documentation/#metrics-graphs) of the cause of failure.
* You can use a debugger or emulator/simulator and get valid Approov tokens on a specific device by ensuring you are [forcing a device ID to pass](https://approov.io/docs/latest/approov-usage-documentation/#forcing-a-device-id-to-pass). As a shortcut, you can use the `latest` as discussed so that the `device ID` doesn't need to be extracted from the logs or an Approov token.
* Also, you can use a debugger or Android emulator and get valid Approov tokens on any device if you [mark the signing certificate as being for development](https://approov.io/docs/latest/approov-usage-documentation/#development-app-signing-certificates).
* Approov token data is logged to the console using a secure mechanism - that is, a _loggable_ version of the token is logged, rather than the _actual_ token for debug purposes. This is covered [here](https://www.approov.io/docs/latest/approov-usage-documentation/#loggable-tokens).

## ADD MESSAGE SIGNING

Version 5 of the Shapes API (https://shapes.approov.io/v5/shapes) also checks a [message signature](https://github.com/approov/approov-service-flutter-httpclient/blob/main/ADVANCED.md#message-signing) on each request. To try it, change the version in `main.dart` (line 33):

```Dart
const String API_VERSION = 'v5';
```

and uncomment the line that installs the message signer, after `initialize` in `main` (line 64):

```Dart
// *** UNCOMMENT THE LINE BELOW FOR APPROOV USING MESSAGE SIGNING ***
ApproovService.setServiceMutator(ApproovDefaultMessageSigning.combined());
```

Without this line, the API rejects the request because it has no signature. With it, tap _Get shape_ and you should see a shape again. When the API says that it checked a valid install signature, the meter fills the _Signature_ segment:

<p>
    <img src="readme-images/flutter-shapes-app-signed.png" width="256" title="Signed shape">
</p>

The API can check the install signature only if your Approov account adds the install public key to its tokens. If it does not, turn it on with `approov policy -setInstallPubKey on`.

## SHAPES APP WITH SECRETS PROTECTION

This section provides an illustration of an alternative option for Approov protection if you are not able to modify the backend to add an Approov Token check. Firstly, revert any previous change to use the version 1 Shapes endpoint that simply checks for an API key (line 33 of `main.dart`):

```Dart
const String API_VERSION = 'v1';
```

The `API_KEY` (line 44) should also be changed to the following, removing the actual API key out of the code:

```Dart
const API_KEY = "shapes_api_key_placeholder";
```
You must inform Approov that it should map `shapes_api_key_placeholder` to `yXClypapWNHIifHUWmBIyPFAm` (the actual API key) in requests as follows:

```
approov secstrings -addKey shapes_api_key_placeholder -predefinedValue yXClypapWNHIifHUWmBIyPFAm
```

> Note that this command requires an [admin role](https://approov.io/docs/latest/approov-usage-documentation/#account-access-roles).

Next we need to inform Approov that it needs to substitute the placeholder value for the real API key on the `api-key` header. This line of code in `main` (line 61) needs to be changed as follows:

```Dart
// *** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION ***
ApproovService.addSubstitutionHeader("api-key", null);
```

Run the app again without making any changes to the app and press the _Get shape_ button. You should now see a valid shape. This means that the app is able to access the API key, even though it is no longer embedded in the app configuration, and provide it to the shapes request.
