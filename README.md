# fkassa — Swedish salary & parental-benefit calculator

iOS / iPadOS app that answers two questions Swedes actually ask: *what is my
salary worth after tax and union fees*, and *how many days of parental benefit
do I have left?*

## Features

- **Gross → net ("Efter skatt")** with optional union membership fee, days per
  week and hourly-rate inputs
- **Parental benefit (Föräldrapenning)**: remaining day balance ("Du kan vara
  hemma i …") based on the entered monthly salary
- **Custom sliding-ruler picker** for numeric input (built from scratch, no
  third-party UI library)
- **Live API health lights** (🟢 / 🟡 / 🔴) against the Swedish Tax Agency
  (Skatteverket) and Statistics Sweden (SCB) endpoints, re-checked every 30 s
- **TipKit onboarding** with a second-pass intro after first launch

## Tech

- SwiftUI + TipKit, Swift Package app (`Fkassa.swiftpm`) plus an Xcode project
  for the app, tests and UI-test targets
- API models generated from JSON Schema with quicktype (Codable)
- Settings persisted in `UserDefaults`, shared across the Skatt / Lön /
  Föräldrapenning tabs

UI language: Swedish. Screenshots: _to come_.

## License

PolyForm Noncommercial 1.0.0 — see [LICENSE](LICENSE).
Required Notice: Copyright Marcus Isinger
