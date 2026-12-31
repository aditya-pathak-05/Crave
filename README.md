# CRAVE

Campus food ordering app UI for NSUT, built with Flutter. Order from Nescafé, Safal and the Main Canteen in one cart, for drop or pickup.

## Page ownership

| Page | Owner | Code |
| --- | --- | --- |
| Landing page | Priyanshu Tiwari | `lib/screens/landing` |
| Sign in / Sign up | Aditya Pathak | `lib/screens/auth` |
| Order page | Divya Yadav | `lib/screens/shop` |
| Cart page | Aditya Singh | `lib/screens/cart` |
| Profile | Jaybir | `lib/screens/profile` |

## Run

```
flutter pub get
flutter run
```

## Structure

- `lib/state` holds the session, fulfilment choice, orders and bill
- `lib/services` holds the cart
- `lib/data` and `lib/repositories` hold the menu, outlets and offers
- `lib/theme` holds the shared colours and typography
- `lib/widgets` holds components used by more than one page

The app is UI only. Menu data is local, and accounts and orders last for the current session.
