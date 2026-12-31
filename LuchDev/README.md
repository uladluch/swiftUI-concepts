# Finance Wallet

A finance wallet app concept by [Luch Dev](https://luch.dev): three cards, spending, a budget, goals and debts.

<img src="preview.png" width="900" alt="Home, new payment, budget, and home in dark mode">

[Open the design in Figma](https://www.figma.com/design/FbblKvQcD2cNuhZmcBUp5z/Concepts?node-id=16-2882)

## Worth a look in the code

- **The wallet** ([WalletView.swift](LuchDev/WalletView.swift)). The cards come out of the pocket when the screen opens. Tap one to take it out, tap again to turn it over, drag to tilt it. The card shows the side that faces you: an `@Animatable` view swaps them at 90 degrees.
- **The receipt** ([BudgetView.swift](LuchDev/BudgetView.swift)). `keyframeAnimator` prints it line by line with a stop after each. The total picks the bars of the barcode.
- **The payment sheet** ([PaymentSheet.swift](LuchDev/PaymentSheet.swift)). Its own keypad, cards behind a leather strap, and no way to spend more than the card holds. In a transfer, tap a card to change who gets the money.
- **A colored prominent tab** ([LuchDevApp.swift](LuchDev/LuchDevApp.swift)). iOS 27 has `Tab(role: .prominent)` but no color for it. A tinted glass button lies over the system circle and takes the tap. VoiceOver reads the system tab.
- **Money in cents** ([Book.swift](LuchDev/Book.swift)). Amounts are whole numbers. The balance, the budget and the receipt all come from the same entries, so they agree.

## What works

Add income, an expense or a transfer, and take it back with Undo. Add a goal or a debt. In Profile, choose one of four leathers and a light or dark look, or hide every amount. The app follows Reduce Motion and Dynamic Type.

Search and notifications are only drawn. The app opens in September 2026 with sample data, and payments reset when you restart it.

## Change the project

`project.yml` describes the Xcode project. After you edit it or add a file, run `xcodegen generate` in this folder ([XcodeGen](https://github.com/yonaskolb/XcodeGen)).
