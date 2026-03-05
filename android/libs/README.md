# android/libs/

Place the Evolute SDK AIDL JAR file in this directory.

## Required file:
`Evolute_SDK_Service_V02.09.00-01.aidl.jar`
(or the latest version provided by Evolute)

## Why this is not committed to the repository:
The Evolute SDK JAR is a proprietary vendor library and cannot be
distributed via pub.dev or public repositories.

## How to obtain:
Contact Evolute or retrieve it from your existing Android project at:
`app/libs/Evolute_SDK_Service_V02.09.00-01.aidl.jar`

## Setup:
1. Copy the JAR into this `android/libs/` directory
2. The `build.gradle` is already configured to pick it up:
   ```groovy
   implementation fileTree(dir: 'libs', include: ['*.jar'])
   ```

## For package consumers:
When adding `evolute_printer_flutter` to your Flutter app, you must also
place the Evolute SDK JAR in your app's `android/app/libs/` directory
and add to your app's `build.gradle`:
```groovy
implementation fileTree(dir: 'libs', include: ['*.jar'])
```
