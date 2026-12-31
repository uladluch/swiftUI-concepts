# SwiftUI Concepts

iOS app concepts, each designed in Figma and built in SwiftUI. Every concept is a small app you can open in Xcode and run.

The designs use the free [iOS 27 UI Kit for Figma](https://www.figma.com/community/file/922533165060687529). The navigation, tab bars and sheets are the system ones.

| Concept | What is in it | Design |
|---|---|---|
| [**Luch Dev**](LuchDev)<br><a href="LuchDev"><img src="LuchDev/preview.png" width="360" alt="Luch Dev in light and dark mode"></a> | A personal finance app. A fabric wallet with satin cards, a prominent tab in its own color, a large inline title. | [Open in Figma](https://www.figma.com/design/FbblKvQcD2cNuhZmcBUp5z/Concepts?node-id=12-2897) |

## Run a concept

You need Xcode 27 and an iOS 27 simulator.

Open `LuchDev/LuchDev.xcodeproj` and press Run. Or, with a simulator open:

```bash
sh run.sh LuchDev
```

## How the folders work

Each concept has its own folder with an Xcode project, a README and a preview. Concepts share no code, so you can copy one folder and leave the rest.

Made by [Ulad Luch](https://luch.dev). The code is under the [MIT license](LICENSE).
