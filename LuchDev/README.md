# Luch Dev

A personal finance app: accounts, spending, goals and debts on one screen.

<img src="light-and-dark.png" width="600" alt="The home screen in light and dark mode">

[Open the design in Figma](https://www.figma.com/design/FbblKvQcD2cNuhZmcBUp5z/Concepts?node-id=12-2897)

## Worth a look in the code

- **The wallet** ([WalletView.swift](LuchDev/WalletView.swift)). Satin cards sit between the back of the wallet and its pocket. The pocket and its seam are `Shape`s whose corners keep their form while the middle stretches, so one drawing fits every iPhone. Tap a card to pull it up.
- **A colored prominent tab** ([LuchDevApp.swift](LuchDev/LuchDevApp.swift)). iOS 27 has `Tab(role: .prominent)` but no color for it. A tinted glass button lies over the system circle and takes the tap. VoiceOver reads the system tab.
- **The title** ([HomeView.swift](LuchDev/HomeView.swift)). `.toolbarTitleDisplayMode(.inlineLarge)` puts a large title in one line with the buttons. It shrinks to the center on scroll.
- **Money in cents** ([Book.swift](LuchDev/Book.swift)). Amounts are whole numbers, so sums stay exact.

## What works

Add income, an expense, a goal or a debt, and the totals change. The eye hides the balance. Search, notifications, transfers and connected accounts are only drawn. Data resets when you restart the app.

## Change the project

`project.yml` describes the Xcode project. After you edit it or add a file, run `xcodegen generate` in this folder ([XcodeGen](https://github.com/yonaskolb/XcodeGen)).
