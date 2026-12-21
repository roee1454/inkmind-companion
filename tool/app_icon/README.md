# App icon

The studio badge cut out of an ink blot, on the app's light canvas (`#F5F8FC`): the same blot, splash and drips as the
opening video and the loader, with three heavier drips so they hold at small sizes.

Three drawings, each 1024 square:

| File | What it is | Rendered to |
|---|---|---|
| `app_icon_full.svg` | The canvas colour to the edges; the system cuts its own shape. | `web/icons/Icon-192.png`, `Icon-512.png`, `apple-touch-icon.png`, `web/favicon.png`, Android `mipmap-*/ic_launcher.png`, every file of the iOS `AppIcon.appiconset` |
| `app_icon_maskable.svg` | Smaller, so everything is inside the middle 80% circle. | `web/icons/Icon-maskable-192.png`, `Icon-maskable-512.png` |
| `app_icon_foreground.svg` | No background, everything inside the part every Android launcher shows. | Android `mipmap-*/ic_launcher_foreground.png` (its background is the colour `ic_launcher_background`) |

To change the icon, change the drawings and render each one again at the sizes of the files above (any SVG renderer; the
files without a background must have no alpha channel, iOS rejects it). The native launch images (`launch_logo`,
`launch_icon`, iOS `LaunchImage`) are not the icon and are not drawn from these.
