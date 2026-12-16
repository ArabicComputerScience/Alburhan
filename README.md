# AlBurhan / لغة البرهان

An Arabic programming and proof language built on Lean 4. Everything that can be written in Lean can be written in it, in Arabic words.

لغة برمجة وبرهنة عربية مبنية على Lean 4: كل ما يُكتب في Lean يُكتب فيها بكلمات عربية.

**التوثيق / Documentation:** [arabiccomputerscience.github.io/Alburhan](https://arabiccomputerscience.github.io/Alburhan/): دليل البرهان بالعربية، بالأمثلة، ومرجع الصيغة. مكتوب بـ [Verso](https://github.com/leanprover/verso)، ويتحقق Lean من كل مثال فيه عند بنائه.

The documentation is written in Verso, in [docs/](docs/): the Arabic guide ([docs/AlBurhanDocs/Guide.lean](docs/AlBurhanDocs/Guide.lean)), one chapter per chapter of the Lean reference with the tables of all the words ([docs/AlBurhanDocs/Lean.lean](docs/AlBurhanDocs/Lean.lean)), and the syntax reference ([docs/AlBurhanDocs/Syntax.lean](docs/AlBurhanDocs/Syntax.lean)). Every example is checked by Lean when the site is built; to build it yourself, run `lake build` and then `lake exe alburhan-docs --output _out` in `docs/` (the site is in `docs/_out/html-multi`). GitHub Actions publishes it to GitHub Pages on every push to `main`.

## Contents / المحتويات

| Folder | |
|---|---|
| [AlBurhan.lean](AlBurhan.lean), [AlBurhan/](AlBurhan/) | The library: Arabic names, keywords, types and functions / المكتبة |
| [examples/](examples/) | Example programs and proofs; [examples/Lean/](examples/Lean/) has one file per chapter of the Lean reference / أمثلة، وفي examples/Lean ملف لكل فصل من مرجع Lean |
| [tests/](tests/) | Checks run with Lean; [Coverage.lean](tests/Coverage.lean) and [RoundTrip.lean](tests/RoundTrip.lean) compare AlBurhan with Lean's own grammar, and [Examples.lean](tests/Examples.lean) checks that every word has an example / اختبارات، ومنها مقارنة البرهان بقواعد Lean |
| [docs/](docs/) | The documentation in Verso: the Arabic guide and the syntax reference / التوثيق بـ Verso: الدليل ومرجع الصيغة |
| [python/](python/) | The pip package: `pip install alburhan`, then `katib alburhan` / حزمة pip |
| [assets/logo/](assets/logo/) | The logo / الشعار |
| [tools/vscode-alburhan-rtl/](tools/vscode-alburhan-rtl/) | A right-to-left preview for VS Code / عرض من اليمين إلى اليسار في VS Code |

Build the library with `lake build`, then check a file with
`lake env lean examples/Examples.brhn`. In Katib (كاتب) open the folder:
Katib builds the library and checks every `.brhn` file as you type.

## Install with pip / التثبيت بـ pip

```
pip install alburhan
cd "C:\Users\me\Desktop\My AlBurhan files"
katib alburhan
```

Like `jupyter lab`, `katib alburhan` starts a bridge to Lean, with AlBurhan, in
the current folder, and opens [Katib on GitHub Pages](https://arabiccomputerscience.github.io/Katib/)
connected to it. The package holds the built AlBurhan library (for Lean
`v4.36.0`) and the bridge, not the editor. See [python/README.md](python/README.md).
(Until the package is on PyPI, install the wheel that CI builds, or build it with
`bash python/build.sh`.)

## License / الرخصة

- **Code:** Apache License 2.0, see [LICENSE](LICENSE).
- **Documentation, tutorials and glossary:** CC BY 4.0.
- **Names and logos:** "AlBurhan" (البرهان), "Katib" (كاتب) and their logos are
  reserved and not covered by these licences. See [TRADEMARKS.md](TRADEMARKS.md).

- **الشيفرة:** رخصة Apache 2.0، انظر [LICENSE](LICENSE).
- **التوثيق والدروس والمعجم:** CC BY 4.0.
- **الأسماء والشعارات:** «البرهان» و«كاتب» وشعاراهما محفوظة ولا تشملها هذه
  الرخص. انظر [TRADEMARKS.md](TRADEMARKS.md).
