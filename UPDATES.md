# Updates and errata

Changes to tools and versions after the book went to print, and corrections to the labs. Newest first.

## Corrections: Labs 0, 4, 5, 8, 11 and 12, and the alert rules in Section 15.2

- **Lab 0:** the Windows copy command used a folder that the labs never create. It now copies `~/lab/*`.
- **Lab 4:** if you turned on ufw in Lab 0, allow the cluster's own traffic before you install k3s: `sudo ufw allow from 10.42.0.0/16 && sudo ufw allow from 10.43.0.0/16`.
- **Labs 5 and 11:** wait for the model server to be ready before each load test.
- **Lab 8:** `app.py` now counts search ranks from 1, as the text explains. The order of the results hardly changes.
- **Lab 12:** repeat only section 4.1 of Lab 4 (k3s and Helm). Section 12.3 installs the GPU Operator itself.
- **Section 15.2, alert rules:** add `labels: {release: kube-prometheus-stack}` to the PrometheusRule metadata. Without it, the Lab 4 installation ignores the rules and shows no error.
- **Section 22.7:** the last vLLM version with `-cu129` images is v0.32.

## Steps that were easy to miss: Labs 0, 4, 8, 11, 12, 14 and 15

- **Lab 0:** clone this repository on the VM and work in one folder, `~/lab`. Later labs reuse files from earlier ones.
- **Lab 4:** wait for the test pod to finish before reading its log.
- **Lab 8:** save `ingest.py` and `app.py` before the "Run it" block, and ask a question that your own documents answer.
- **Lab 11:** the set-up now removes the KEDA pause from Lab 7 and waits until the model server is ready. In drill 1, run the cold test only after you have noted the warm time.
- **Labs 12 and 15:** wait for each model server to finish loading before you run the benchmark. Lab 12 runs on a new VM, so load `bench.sh` first.
- **Lab 14:** `eval_tickets.py` now prints each wrong answer.

## Corrections: benchmark, Lab 6, Lab 11, Lab 12 and Lab 14

- **`bench.sh`** now has `--seed $RANDOM`. Without it every run sent the same prompts, so a repeat could hit the prefix cache and look faster than it was. This affects Labs 6, 7 and 12.
- **Lab 6:** GPU Operator v26.7.3 and later use new metric names. If `DCGM_FI_DEV_FB_USED` returns nothing, try `DCGM_FI_DEV_FB_USED_BYTES`, which reports bytes instead of MiB. The labs stay on v26.7.1.
- **Lab 11, drill 5:** the comment said that the old pod keeps serving. The Deployment uses Recreate, so the old pod has already stopped and the drill causes an outage.
- **Lab 12:** the driver does not report GPU-Util for a GPU in MIG mode. Use graphics engine activity instead.
- **Lab 14, few-shot check:** add the three example tickets to `SYSTEM` in `make_tickets.py`, run that script again, then run `eval_tickets.py`.

## Clearer lab steps (for the next printing)

Steps the first printing gave only in sentences are now commands in `commands.sh`: Lab 5 (freeing the GPU for KServe, KEDA, the ServiceMonitor, a load test and clean-up), Lab 7 (applying `kueue-queues.yaml`, which now holds both teams' queues, and a copy of the Deployment at 0.45 memory instead of editing the original), Lab 8 (the start-up order, with the gateway key in a `.env` file), Lab 11 (set-up and drills 1 to 5) and Lab 12 (the isolation test and the GPU Operator install). Labs 4, 5, 6, 11 and 14 gain a clean-up step, and `bench.sh` holds one benchmark command for all labs. The versions table in the README now lists what to watch for in each version.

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
