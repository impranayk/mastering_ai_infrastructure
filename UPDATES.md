# Updates and errata

Changes to tools and versions after the book went to print, and corrections to the labs. Newest first.

## Online self-test

A self-test for every chapter and for the labs is now at https://drpranayjha.com/tools/mastering-ai-infrastructure-self-test/ , with its source in the [self-test](self-test/) folder. The lab files are unchanged.

## Version pins: Lab 4 (Helm) and Lab 8 (MCP SDK)

Two installs now pin the versions the labs were tested with, so a new release cannot change them under you. Lab 4 installs Helm with `bash -s -- --version v4.3.1`, and Lab 8 installs `"mcp[cli]>=2.3,<3"`, which Lab 10 also uses. Nothing else in the lab files changed.

## Correction: Lab 7, section 7.1

The noisy-neighbour table and the field note call the response times "p95 TTFT". They are **median** TTFT: the benchmark in that run printed the median (445, 603 and 895 ms). The comparison holds, because all three are medians. If you run the full Lab 3 command, your p95 will be higher (606 ms at 8 users on a whole L40S). Corrected in later printings.

## Lab simulator

All sixteen labs can now be tried in a browser, with no GPU, at https://drpranayjha.com/tools/mastering-ai-infrastructure-labs/ . It uses the book's commands and the results measured for the book. The lab files here are unchanged.

## First edition

The files match the first edition as printed. The versions they were tested with are listed in the README.

Found a problem? Report it at https://drpranayjha.com/book-feedback (no GitHub account needed), or open an issue here, with the lab number, the step and the exact error message.
