# inkmind_ui

The companion app's design system as a package, for the studio's desktop tools. `lib/ui`, `lib/theme` and the files they need are
links to the app's own (`../../lib`), so there is one design system and nothing to copy. Nothing here is written by hand.

A package that uses it brings the fonts and the icons, because the components ask for them by the app's names: link `assets/fonts`
and `assets/icons` and list them in its `pubspec.yaml`, as `packages/chat_export` does.

On Windows, clone with `git config --global core.symlinks true` first, or git writes the links as small text files.
