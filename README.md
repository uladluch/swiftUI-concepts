# SwiftUI Concepts

iOS app concepts, each designed in Figma and built in SwiftUI. Every concept is a small app you can open in Xcode and run.

The designs use the free [iOS 27 UI Kit for Figma](https://www.figma.com/community/file/922533165060687529). The navigation, tab bars and sheets are the system ones.

## [Finance Wallet](LuchDev)

A finance wallet app concept by Luch Dev. A leather wallet with satin cards you can take out and turn over, a budget printed as a receipt, and a payment sheet with its own keypad.

[Code](LuchDev) · [Design in Figma](https://www.figma.com/design/FbblKvQcD2cNuhZmcBUp5z/Concepts?node-id=16-2882)

<a href="LuchDev"><img src="LuchDev/preview.png" width="900" alt="Finance Wallet: home, new payment, budget, and home in dark mode"></a>

## Run a concept

You need Xcode 27 and an iOS 27 simulator.

Open `LuchDev/LuchDev.xcodeproj` and press Run. Or, with a simulator open:

```bash
sh run.sh LuchDev
```

## How the folders work

Each concept has its own folder with an Xcode project, a README and a preview. Concepts share no code, so you can copy one folder and leave the rest.

Made by [Ulad Luch](https://luch.dev). The code is under the [MIT license](LICENSE).
