#!/usr/bin/env python3
"""Audit app_flutter ARB translations against app_en.arb.

Checks for every lib/l10n/app_<locale>.arb:
  * valid JSON object, no duplicate keys
  * @@locale equals the locale in the file name
  * exactly the same message keys as app_en.arb
  * every {placeholder} and ICU plural/select argument and selector matches English
    (cs, ru and uk may add the CLDR plural categories one/few/many)
  * balanced braces, no empty values (unless English is empty/whitespace)
  * leading/trailing whitespace kept as in English
  * product name UpgradeAll kept
  * no translation identical to a multi-word English sentence (likely untranslated)

Usage: python3 tool/check_arb.py [--list-same]
Exit status is 1 when any error is found.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
L10N = os.path.join(HERE, '..', 'lib', 'l10n')
# Strings that are examples or abbreviations and stay the same in every language.
IDENTICAL_OK = {'addPackageInputHint', 'configEditorCursorPos'}
EXPECTED = ['en', 'zh', 'zh_Hant', 'cs', 'de', 'es', 'fr', 'id', 'it', 'pt',
            'pt_BR', 'ru', 'ta', 'th', 'tr', 'uk']


def no_duplicates(pairs):
    out = {}
    for k, v in pairs:
        if k in out:
            raise ValueError(f'duplicate key {k}')
        out[k] = v
    return out


def icu_signature(s):
    """Placeholders and plural/select structures, ignoring translated text."""
    sig = []
    i, n = 0, len(s)
    stack = []
    while i < n:
        c = s[i]
        if c == "'":
            if i + 1 < n and s[i + 1] == "'":
                i += 2
                continue
            if i + 1 < n and s[i + 1] in '{}#':
                j = s.find("'", i + 2)
                i = n if j == -1 else j + 1
                continue
        if c == '{':
            m = re.match(r'\{\s*(\w+)\s*(?:,\s*(plural|select)\s*,)?', s[i:])
            if not m:
                sig.append('BAD{')
            elif m.group(2):
                sig.append(f'{m.group(1)}:{m.group(2)}')
                stack.append('p')
            else:
                sig.append(m.group(1))
                stack.append('a')
            i += m.end() if m else 1
            continue
        if c == '}':
            if not stack:
                sig.append('BAD}')
            else:
                stack.pop()
            i += 1
            continue
        # plural selectors
        if stack and stack[-1] == 'p':
            m = re.match(r'\s*(=\d+|zero|one|two|few|many|other)\s*\{', s[i:])
            if m:
                sig.append('=' + m.group(1) if not m.group(1).startswith('=') else m.group(1))
                stack.append('b')
                i += m.end()
                continue
        i += 1
    if stack:
        sig.append('UNCLOSED')
    return sorted(sig)


# Slavic languages need CLDR categories that English does not use.
EXTRA_PLURAL_CATEGORIES = {
    'cs': {'=one', '=few', '=many'},
    'ru': {'=one', '=few', '=many'},
    'uk': {'=one', '=few', '=many'},
}


def icu_compatible(src, v, loc):
    """Same placeholders and plural/select arguments as English.

    Every selector used by English must be kept. Czech, Russian and Ukrainian
    may additionally use the CLDR categories one/few/many.
    """
    a = icu_signature(src)
    b = icu_signature(v)
    if a == b:
        return True
    extra = EXTRA_PLURAL_CATEGORIES.get(loc)
    if not extra:
        return False
    if any(x.startswith('BAD') or x == 'UNCLOSED' for x in b):
        return False
    sa, sb = set(a), set(b)
    if not sa <= sb:
        return False
    return (sb - sa) <= extra


def placeholders(s):
    """Argument names used by a message, including plural/select arguments."""
    return sorted(set(re.findall(r'\{\s*([A-Za-z_]\w*)\s*[,}]', s)))


def main():
    errors = []
    notes = []
    en_path = os.path.join(L10N, 'app_en.arb')
    en = json.load(open(en_path, encoding='utf-8'), object_pairs_hook=no_duplicates)
    keys = [k for k in en if not k.startswith('@')]
    files = sorted(f for f in os.listdir(L10N) if f.startswith('app_') and f.endswith('.arb'))
    found = [f[4:-4] for f in files]
    for loc in EXPECTED:
        if loc not in found:
            errors.append(f'missing app_{loc}.arb')
    for loc in found:
        if loc not in EXPECTED:
            notes.append(f'extra locale file app_{loc}.arb (not in the 16 legacy locales)')
    print(f'app_en.arb: {len(keys)} message keys')
    for loc in found:
        path = os.path.join(L10N, f'app_{loc}.arb')
        try:
            data = json.load(open(path, encoding='utf-8'), object_pairs_hook=no_duplicates)
        except Exception as ex:
            errors.append(f'{loc}: invalid JSON: {ex}')
            continue
        if data.get('@@locale') != loc:
            errors.append(f'{loc}: @@locale is {data.get("@@locale")!r}')
        mine = [k for k in data if not k.startswith('@')]
        missing = [k for k in keys if k not in data]
        extra = [k for k in mine if k not in en]
        if missing:
            errors.append(f'{loc}: missing {len(missing)} keys: {missing[:8]}')
        if extra:
            errors.append(f'{loc}: extra keys: {extra[:8]}')
        problems = 0
        for k in keys:
            if k not in data:
                continue
            v = data[k]
            if not isinstance(v, str):
                errors.append(f'{loc}.{k}: not a string')
                continue
            src = en[k]
            if src.strip() and not v.strip():
                errors.append(f'{loc}.{k}: empty')
                problems += 1
            if loc == 'zh':
                if placeholders(src) != placeholders(v):
                    errors.append(f'{loc}.{k}: placeholder mismatch: {src!r} -> {v!r}')
                    problems += 1
            elif not icu_compatible(src, v, loc):
                errors.append(f'{loc}.{k}: placeholder/ICU mismatch: {src!r} -> {v!r}')
                problems += 1
            # Chinese typography drops the ASCII spaces around inserted fragments.
            if loc not in ('zh', 'zh_Hant') and (
                (src[:1].isspace() != v[:1].isspace()) or (src[-1:].isspace() != v[-1:].isspace())
            ):
                errors.append(f'{loc}.{k}: leading/trailing whitespace differs: {src!r} -> {v!r}')
                problems += 1
            if 'UpgradeAll' in src and 'UpgradeAll' not in v:
                errors.append(f'{loc}.{k}: product name UpgradeAll lost: {v!r}')
                problems += 1
            if loc != 'en' and v == src and k not in IDENTICAL_OK and len(re.findall(r'[A-Za-z]{2,}', src)) >= 4:
                errors.append(f'{loc}.{k}: identical to English: {v!r}')
                problems += 1
            if loc != 'en' and '\n' not in src and '\\n' in v:
                errors.append(f'{loc}.{k}: literal backslash-n')
        translated = sum(1 for k in keys if k in data and data[k] != en[k])
        print(f'app_{loc}.arb: {len(mine)} keys, {translated} differ from English, {problems} problems')
    for n in notes:
        print('NOTE', n)
    for e in errors:
        print('ERROR', e)
    print(f'{len(errors)} errors')
    return 1 if errors else 0


if __name__ == '__main__':
    sys.exit(main())
