# Self-test

Source of the online self-test at https://drpranayjha.com/tools/mastering-ai-infrastructure-self-test/ : one multiple-choice test for every chapter and for the labs. After each answer the page explains why it is right or wrong, shows the formula for any calculation, and names the section of the book to read again.

| File | What it is |
|---|---|
| `index.html`, `test.css`, `test.js` | The page (plain HTML, CSS and JavaScript, no framework) |
| `questions.js` | Every question, built from `bank/` |
| `bank/chNN.py`, `bank/labs_a.py`, `bank/labs_b.py` | The questions, one file per chapter, and Labs 0 to 7 and 8 to 15 |
| `build.py` | Checks every question against the book and writes `questions.js` |
| `chrome.py`, `chrome.css` | The shared site header and footer |

To try it, open `index.html` in a browser, or run `python -m http.server` in this folder and open http://localhost:8000 . `build.py` needs the book's manuscript, which is not in this repository, so use the `questions.js` provided.

Found a wrong answer? Report it on the [book feedback page](https://drpranayjha.com/book-feedback) with the chapter and the question.
