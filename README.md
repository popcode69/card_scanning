# Card & Passbook Scanner App

A fully on-device Flutter application for scanning credit/debit cards and bank passbooks using OCR.

## Features
- Complete on-device processing (no backend services).
- Custom parsers without reliance on external parsing libraries.
- Hand-written Luhn algorithm for card validation.
- Extracts standard card details (Card Number, Expiry, Name) and passbook details (IFSC, Account Number, Name).
- Normalizes OCR noise (e.g., O->0, l->1).

## Steps to Run
1. `flutter pub get`
2. `flutter run` (with Android device/emulator connected)

## Libraries Used
| Library | Purpose |
|---------|---------|
| `google_mlkit_text_recognition` | On-device OCR |
| `image_picker` | Image capture from camera/gallery |
| `permission_handler` | Requesting camera/storage permissions |
| `flutter_test` | Unit testing parsers and validators |

## Assumptions Made
- Card expiry dates are located near the "VALID THRU" or similar labels or can be identified as standalone `MM/YY` formats.
- Cardholder names are all-caps, 2-4 words long.
- Passbook IFSC follows the standard `4-alpha + 0 + 6-alphanumeric` format.
- Passbook account numbers can be distinguished from phone numbers by excluding 10-digit numbers starting with 6-9.
- No cloud OCR fallback is implemented as per the strict specification.

## Known Limitations / Skipped
- iOS not implemented (Android only per spec).
- Image rotation/cropping not built-in before OCR; assumes input image is reasonably oriented.
