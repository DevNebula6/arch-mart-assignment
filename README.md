# Service Visit Booking

Two Flutter apps for booking a home service visit. A customer requests a visit,
and a service provider accepts, starts and completes it. Both apps show the same
booking status.

| Folder         | What it is                                                         |
| -------------- | ------------------------------------------------------------------ |
| `customer_app` | Browse services, pick a time and area, book and track a visit      |
| `provider_app` | See incoming requests, then accept, decline, start or complete them |
| `shared`       | API client, models, repositories, providers and widgets used by both |

**Customer app**

![Customer app](docs/customer.png)

**Service Provider app**

![Service Provider app](docs/provider.png)

## Setup

You need:

- Flutter 3.47.5 or newer (Dart 3.13.4 or newer)
- Android SDK, and an Android device or emulator
- Internet access, because the apps use the hosted mock API

Get the packages:

```sh
cd customer_app
flutter pub get
cd ../provider_app
flutter pub get
cd ../shared
flutter pub get
```

There are no keys or config files to add. The API address is in
`shared/lib/src/api/api_client.dart`.

## Run

Both apps can be installed on the same device.

```sh
cd customer_app
flutter run
```

```sh
cd provider_app
flutter run
```

### Try the full flow

1. Open the Customer app and tap **Create demo**.
2. Open the **Demo** tab and copy the demo ID.
3. Open the Service Provider app, enter the ID and tap **Join demo**.
4. In the Customer app, choose a service, a time and an area, then tap
   **Review visit** and **Request visit**.
5. In the Service Provider app, refresh the inbox, open the request and tap
   **Accept visit**, **Start visit** and **Complete visit**.
6. Refresh the booking in the Customer app to see the new status.

**Exception:** tap **Decline** in the Service Provider app, or **Cancel visit**
in the Customer app before the visit is accepted.

**Retry:** turn on **Fail the next submit** in the Demo tab of the Customer app
and request a visit. The error is shown. Tap **Try again** and the visit is
booked once.

## Test

Run this inside `customer_app`, `provider_app` and `shared`:

```sh
flutter test
```

| Package        | What is tested                                                        |
| -------------- | --------------------------------------------------------------------- |
| `customer_app` | Retry after a lost response does not create a second booking, and a taken slot asks for another time |
| `provider_app` | Accept, start and complete a visit, a visit the customer cancelled first, and loading one booking |
| `shared`       | Reading API data and errors, and the status stamp                     |

## Build

```sh
cd customer_app
flutter build apk --release
cd ../provider_app
flutter build apk --release
```

Each APK is saved in `build/app/outputs/flutter-apk/app-release.apk` inside the
app folder. The release builds are signed with the debug key, so they can be
installed directly for the demo.

## How the code is organised

```
widgets and screens  ->  Riverpod providers  ->  repositories  ->  ApiClient (Dio)
```

- **UI:** each app has one folder per feature in `lib/features`. Screens only
  read state and call methods on it.
- **State:** Riverpod notifiers in `shared/lib/src/providers`. The booking form
  is only needed by the customer, so it is in
  `customer_app/lib/features/new_booking/new_booking_controller.dart`.
- **Data:** repositories in `shared/lib/src/repositories` are the only code that
  knows the API routes.
- **Navigation:** go_router. Without a demo ID, both apps open the setup screen.

### Errors and retries

- Every booking gets a `clientRequestId` that stays the same until the booking is
  created or the form changes. If a request fails and the user tries again, the
  API returns the same booking instead of making a second one.
- Every action sends the version of the booking on the screen. If the booking
  was changed by the other app, the latest status is loaded and a message is
  shown before the user can act again.
- When a refresh fails, the old data stays on the screen and a message is shown.
- If the chosen time was just taken, the times are loaded again and the user is
  asked to choose another one.

## Packages

flutter_riverpod (state), go_router (navigation), dio (HTTP),
shared_preferences (remembers the demo ID) and uuid (request IDs).

The font is [Anek Latin](https://fonts.google.com/specimen/Anek+Latin), used
under the Open Font License.
