# Repository Guidelines

## Project Structure & Module Organization

FoodLink iOS is split into two modules. `FoodLinkApp/App/` contains the UIKit application: view controllers live in `Controladores/`, navigation helpers in `Navegacion/`, iOS persistence and services in `Persistencia/` and `ServiciosIOS/`, and storyboards and `Info.plist` in `Recursos/`. Keep `Main.storyboard` intact and use `StoryboardContract.swift` plus `StoryboardRouter.swift` for scene identifiers and navigation.

`FoodLinkCore/Sources/FoodLinkCore/` is the platform-independent Swift package. It is organized into `Dominio`, `Aplicacion`, `Datos`, and `Presentacion/ViewModels`. Package tests are under `FoodLinkCore/Tests/FoodLinkCoreTests/`. Backend and web projects are siblings and are not part of routine iOS changes.

## Build, Test, and Development Commands

Run commands from `foodlink-ios/FoodLinkApp` unless noted:

- `open FoodLinkApp.xcodeproj` opens the UIKit project in Xcode.
- `xcodebuild -project FoodLinkApp.xcodeproj -scheme FoodLinkApp -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO build` performs a simulator build.
- `cd ../FoodLinkCore && swift test` runs the Swift Package tests.
- `xcodegen generate` regenerates the project from `project.yml`; inspect source membership carefully before committing regenerated files.

Use Xcode 16 or a compatible full Xcode installation, with iOS 16+ as the deployment target.

## Coding Style & Naming Conventions

Use four-space indentation and standard Swift API naming: types in `UpperCamelCase`, properties and methods in `lowerCamelCase`. Keep UI text and existing domain terminology in Spanish. View controllers should bind to ViewModels and must not call `URLSession` directly. Put business rules in `FoodLinkCore`, while UIKit-specific behavior remains in `FoodLinkApp`.

Do not rename existing `IBOutlet`, `IBAction`, Storyboard IDs, or Segue IDs without documenting the migration. Avoid adding duplicate controller or persistence type declarations.

## Testing Guidelines

Tests use XCTest. Name files after the subject, such as `AutenticacionTests.swift`, and test methods as `test_<behavior>`. Add Core tests for validation, use cases, and repository behavior. For storyboard changes, also verify both receptor and donante flows manually in an iPhone simulator.

## Commit & Pull Request Guidelines

No Git history is available in this checkout. Use short imperative commits, optionally scoped, for example `fix(ios): connect request form fields`. Keep commits focused. Pull requests should describe the user-visible result, list validation performed, link relevant issues, and include screenshots or a short recording for UI changes. Explicitly document any Storyboard, ID, API-contract, or configuration change.

## Security & Configuration

Never commit credentials or tokens. Configure the API URL through `FOODLINK_API_BASE_URL`; keep mock versus remote behavior explicit in `AppConfig.swift`.


## Scope

The MVP is the iOS mobile application.

Primary:
- foodlink-ios/FoodLinkApp
- foodlink-ios/FoodLinkCore

Read-only reference:
- foodlink-backend

Out of scope:
- admin-web

Do not modify admin-web.

Do not replace, regenerate, or perform broad automatic edits on
foodlink-ios/FoodLinkApp/App/Recursos/Main.storyboard.

If a storyboard connection is required, prefer documenting the required
IBOutlet, IBAction, Storyboard ID, or Segue ID for manual configuration in Xcode.
