# -*- coding: utf-8 -*-
"""One question: Q(section, keyword, question, (right, why), [(wrong, why) x3], f=formula, chk=(computed, expected)).

section  "4.3" for a chapter section or "Lab 3" for a lab: the page says "Read more in the book: Section 4.3".
keyword  must appear in that section's text in the book; build.py checks it against the v100 manuscript.
f        optional formula shown under the answer, as written on the book's formula card where there is one.
chk      optional (value computed here in Python, the number the right answer states): build.py checks they match.
Wording rules: plain English, no em or en dashes, backticks for commands and code.
"""


def Q(s, k, q, right, wrong, f=None, chk=None):
    assert len(wrong) == 3, q
    return {"s": s, "k": k, "q": q, "o": [list(right)] + [list(w) for w in wrong], "f": f, "chk": chk}
