# Translations

The Flutter UI (`app_flutter`) is translated on [Hosted Weblate](https://hosted.weblate.org/projects/upgradeall/).
The legacy Android strings in `app/src/main/res/values-*/strings.xml` stay as they are and are only a terminology reference.

## For translators

1. Open <https://hosted.weblate.org/projects/upgradeall/> and pick your language.
2. Translate the Flutter UI strings. Each string can show a description that explains where it is used.
3. Keep placeholders exactly as in English: `{count}`, `{name}`, and ICU plurals such as `{count, plural, =1{1 file} other{{count} files}}`. Keep every plural and select branch that the English source uses (`=0`, `=1`, `other`, and so on). Czech, Russian and Ukrainian may add the plural categories `one`, `few` and `many`, which those languages need. Simplified Chinese may omit plural branches that Chinese does not distinguish.
4. Do not translate product and service names: UpgradeAll, GitHub, GitLab, F-Droid, Magisk, KernelSU, APatch, Shizuku, WebDAV, AppImage, APK, SHA-256, PAT, Lua.
5. Keep button and navigation labels short so they fit on a phone screen.

## Component settings (maintainers)

Add a component for the Flutter UI next to the existing legacy Android component:

| Setting | Value |
| --- | --- |
| Project | `upgradeall` |
| Component name | `App (Flutter)` (suggested slug `app-flutter`) |
| Source code repository | same as the legacy component (`https://github.com/DUpdateSystem/UpgradeAll`) |
| Repository branch | `master` |
| Push branch | same as the legacy component (`l10n`), or empty to push to `master` |
| File mask | `app_flutter/lib/l10n/app_*.arb` |
| Monolingual base language file | `app_flutter/lib/l10n/app_en.arb` |
| Template for new translations | `app_flutter/lib/l10n/app_en.arb` |
| File format | `arb` (Flutter Application Resource Bundle) |
| Source language | English |
| Language code style | POSIX style, so file names use underscores (`app_pt_BR.arb`, `app_zh_Hant.arb`) |
| Adding new translations | Create new language file (Weblate starts from the template) |

Language codes and files:

| Language | Weblate code | ARB file | `@@locale` |
| --- | --- | --- | --- |
| English (source) | `en` | `app_en.arb` | `en` |
| Chinese (Simplified) | `zh_Hans` | `app_zh.arb` | `zh` |
| Chinese (Traditional) | `zh_Hant` | `app_zh_Hant.arb` | `zh_Hant` |
| Czech | `cs` | `app_cs.arb` | `cs` |
| German | `de` | `app_de.arb` | `de` |
| Spanish | `es` | `app_es.arb` | `es` |
| French | `fr` | `app_fr.arb` | `fr` |
| Indonesian | `id` | `app_id.arb` | `id` |
| Italian | `it` | `app_it.arb` | `it` |
| Portuguese | `pt` | `app_pt.arb` | `pt` |
| Portuguese (Brazil) | `pt_BR` | `app_pt_BR.arb` | `pt_BR` |
| Russian | `ru` | `app_ru.arb` | `ru` |
| Tamil | `ta` | `app_ta.arb` | `ta` |
| Thai | `th` | `app_th.arb` | `th` |
| Turkish | `tr` | `app_tr.arb` | `tr` |
| Ukrainian | `uk` | `app_uk.arb` | `uk` |

Weblate treats `zh` as an alias of `zh_Hans`. Flutter names the Simplified Chinese file `app_zh.arb`, so set the Simplified Chinese translation file name to `app_zh.arb` in that translation's settings if Weblate proposes `app_zh_Hans.arb`. Indonesian used the legacy Android code `in` (`values-in`); the Flutter files use `id`.

The repository root `.weblate` points the Weblate command-line client at `upgradeall/app-flutter`. Update it if the component gets a different slug.

## For developers

- Source strings live in `app_flutter/lib/l10n/app_en.arb`. Add a `description` to `@key` metadata when a string is ambiguous out of context (button vs. status, verb vs. noun); Weblate shows it to translators.
- Declare every placeholder under `@key.placeholders` with its type (`int` for plural counts).
- The generated files in `app_flutter/lib/l10n/gen/` are committed. Regenerate them with `flutter gen-l10n` after changing ARB files.
- `l10n.yaml` sets `preferred-supported-locales: [en]`, so English is the fallback for unsupported device languages.
- `app_flutter/lib/l10n/app_locales.dart` lists the supported languages and their native names, maps device locales (`zh_TW`, `zh_HK`, `pt_PT`, `pt_BR`, legacy `in`) to a supported locale, and converts stored preference codes.
- `app_flutter/tool/check_arb.py` checks every ARB file: valid JSON, `@@locale`, the same keys as `app_en.arb`, the same placeholders and ICU plural/select arguments (Czech, Russian and Ukrainian may add `one`, `few` and `many`), and no empty values. `app_flutter/test/l10n_arb_test.dart` enforces the same rules in `flutter test` and loads every locale through `AppLocalizations.delegate`.

```bash
cd app_flutter
python3 tool/check_arb.py
flutter gen-l10n
flutter analyze
flutter test
```
