"""
Unicode text sanitizer — removes lone surrogates and other invalid codepoints
that cause JSON serialization errors when sending text to external APIs.
"""

from __future__ import annotations

import re

# Matches lone high surrogates (not followed by low) and lone low surrogates (not preceded by high)
_LONE_SURROGATE = re.compile(
    r"[\ud800-\udbff](?![\udc00-\udfff])"  # high surrogate without low
    r"|(?<![\ud800-\udbff])[\udc00-\udfff]",  # low surrogate without high
)


def sanitize_for_api(text: str) -> str:
    """
    Clean a string so it is safe to embed in a JSON body sent to an API.

    - Replaces lone UTF-16 surrogates with the Unicode replacement character.
    - Strips null bytes that some PDF extractors leave behind.
    """
    if not text:
        return text
    # Surrogatepass encode→decode to surface Python-internal surrogates,
    # then regex-replace any lone ones.
    try:
        text = text.encode("utf-8", errors="surrogatepass").decode("utf-8", errors="replace")
    except Exception:
        pass
    text = _LONE_SURROGATE.sub("\ufffd", text)
    text = text.replace("\x00", "")
    return text
