# AlBurhan / البرهان

An Arabic programming language built on Lean 4 macros.

لغة برمجة عربية مبنية على ماكروهات Lean 4.

**دليل الاستعمال بالعربية، بالأمثلة:** [docs/GUIDE_AR.md](docs/GUIDE_AR.md)، أو صفحة ويب تُفتح في المتصفح: [docs/GUIDE_AR.html](docs/GUIDE_AR.html) (تُولَّد مع GUIDE_AR.md من [docs/GUIDE_AR.source.md](docs/GUIDE_AR.source.md))

See [docs/ALBURHAN_SYNTAX.md](docs/ALBURHAN_SYNTAX.md) for the syntax reference.

## Contents / المحتويات

| Folder | |
|---|---|
| [AlBurhan.lean](AlBurhan.lean), [AlBurhan/](AlBurhan/) | The library: Arabic names, keywords, types and functions / المكتبة |
| [examples/](examples/) | Example programs and proofs / أمثلة |
| [tests/](tests/) | Checks run with Lean / اختبارات |
| [docs/](docs/) | The Arabic guide and the syntax reference / الدليل ومرجع الصيغة |
| [assets/logo/](assets/logo/) | The logo / الشعار |
| [tools/vscode-alburhan-rtl/](tools/vscode-alburhan-rtl/) | A right-to-left preview for VS Code / عرض من اليمين إلى اليسار في VS Code |

Build the library with `lake build`, then check a file with
`lake env lean examples/Examples.brhn`. In Katib (كاتب) open the folder:
Katib builds the library and checks every `.brhn` file as you type.

## License / الرخصة

- **Code:** Apache License 2.0, see [LICENSE](LICENSE).
- **Documentation, tutorials and glossary:** CC BY 4.0.
- **Names and logos:** "AlBurhan" (البرهان), "Katib" (كاتب) and their logos are
  reserved and not covered by these licences. See [TRADEMARKS.md](TRADEMARKS.md).

- **الشيفرة:** رخصة Apache 2.0، انظر [LICENSE](LICENSE).
- **التوثيق والدروس والمعجم:** CC BY 4.0.
- **الأسماء والشعارات:** «البرهان» و«كاتب» وشعاراهما محفوظة ولا تشملها هذه
  الرخص. انظر [TRADEMARKS.md](TRADEMARKS.md).
