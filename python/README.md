# AlBurhan (لغة البرهان)

AlBurhan is an Arabic programming language and proof language built on
Lean 4. This package holds the AlBurhan library, built for one Lean version,
and the `katib` command that opens Katib, AlBurhan's editor, on a folder of
your computer.

```
pip install alkatib      # Katib on this computer, with this package (or: pip install alburhan)
cd "C:\Users\me\Desktop\My AlBurhan files"
katib alburhan
```

`katib alburhan` works like `jupyter lab`. It opens a small page in your
browser, in Arabic, that asks where Katib should open; click one of the two
choices:

1. **On this computer**, like a Jupyter notebook. This needs no internet,
   so it suits a developer working offline. Katib's page comes from the
   `alkatib` package, so install that once (`pip install alkatib`, which
   also installs this package).
2. **Online**, at [Katib on GitHub Pages](https://arabiccomputerscience.github.io/Katib/).
   This needs only this package: a small bridge on this computer runs Lean,
   with AlBurhan, in the folder, and the page connects to it. Chrome and Edge
   ask once to allow "local network access"; choose Allow.

The page asks in the browser rather than the terminal, because a terminal
cannot show Arabic right to left. `--local` and `--online` choose without
the page. Either way, your files and Lean stay on your computer, and the
links contain a secret token, so keep them private. Stop with Ctrl+C.

## Options

* `katib alburhan path/to/folder` or `katib alburhan file.brhn` opens that
  folder, or the folder that holds the file.
* `--local` opens Katib on this computer, `--online` on GitHub Pages, without
  the choice page.
* `--port 9000` sets the first port to try.
* `--no-browser` only prints the link.
* `--yes` installs Lean without asking, if it is missing.
* `katib --version` prints the version of this package and of Lean.

## Katib on your computer: `pip install alkatib`

`pip install alkatib` installs Katib with its page, so it works offline
(and in Safari), and brings this package with it. The same `katib` command
then also opens a folder directly:

```
pip install alkatib
katib "C:\Users\me\Desktop\My AlBurhan files"   # Katib on this computer
katib alburhan                                   # asks: this computer or online
```

## Lean

AlBurhan is built for Lean `v4.36.0`, and Lean only reads libraries built
with its own version. Which Lean is used depends on the folder:

* **A folder of `.brhn` files with no `lean-toolchain`:** `v4.36.0` is used,
  whatever your default Lean is.
* **Without Lean:** `katib alburhan` offers to install elan, Lean's installer,
  and then `v4.36.0`.
* **A Lake project:** it keeps its own `lean-toolchain`. It must name
  `v4.36.0` to use this package's AlBurhan; if it does not, the bridge says so.
* **A project that has AlBurhan as a Lake package, or AlBurhan itself:** it
  uses its own copy.

## Browsers

Chrome, Edge and Firefox work. Recent Chrome may ask once for access to the
local network. Safari does not let a web site connect to your computer.

## Security

The bridge answers only this computer, only Katib's page (or programs that
are not browsers), and only with the token. Lean code can run programs, so
nobody else should reach it.

## Building the package

Run `bash python/build.sh` in the AlBurhan repository. It needs Lean and
Python's `build` package, and writes the wheel and the source package to
`python/dist/`.
