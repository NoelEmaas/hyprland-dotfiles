# Third-party material

## Shell

Parts of `.config/quickshell/` are adapted from the Quickshell shell of
[Omarchy](https://github.com/omacom/omarchy) (`shell/`): the notification, lock and
on-screen display services, the launcher, clipboard, overview, switcher and session panels,
the login and boot screens in `system/`, and shared components in `ui/`. They were rewritten
to run on their own, under the same MIT License as the icons below.

## App icons

`.config/themes/templates/icons/*.svg.tpl` are adapted from the Papercraft icon set of
[Omarchy](https://github.com/omacom/omarchy) (`icons/papercraft`), recoloured to take each
app's main colour from one of the theme's hues. The derived icon colours in each theme's
`theme.json` (`icons.icon*`) were computed with Omarchy's icon palette rules
(`bin/omarchy-theme-icon-palette`). Omarchy is released under the MIT License:

```
Copyright (c) David Heinemeier Hansson

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

Two icons contain artwork under their own licences:

- `foot.svg.tpl`: the footprint is from the [foot](https://codeberg.org/dnkl/foot) logo by
  Lennard Hofmann, licensed under
  [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The adapted icon
  (recoloured and placed in a terminal window) is shared under the same licence.
- `nvim.svg.tpl`: the Neovim mark is by Jason Long, licensed under
  [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). It is recoloured here.

Product names and logos drawn in the icons are trademarks of their respective owners; they
are used only to identify the applications.
