# scada heap abort

Status: Accepted · Pass 1 · Updated 2026-12-01 · Linear: OPS-736

**EDD: yes** the verification is a local harness that reproduces
`free(): corrupted unsorted chunks` on the scada's arm64 stack before the
fix and runs clean for the same budget after it, then a fleet journal
sweep that finds no further abort.

> What this is: the house scada process has died twice from glibc heap
> corruption and restarted on its own. This design finds the native code
> that corrupts the heap, reproduces it locally, and removes it.

## Field record

Both events: glibc prints `free(): corrupted unsorted chunks`, the process
gets SIGABRT (`status=6/ABRT`), systemd restarts `gwspaceheat` two
seconds later, and the restarted process runs clean.

| House | When (ET) | Process age | Last lines before the abort |
|---|---|---|---|
| fir | 2026-11-24 12:38:00 | up since 07:46, 7 min 20 s CPU | derived generator "Preparing for an afternoon onpeak", "Rolling dist energy: 0 Wh", 21 s earlier |
| elm | 2026-12-01 19:49:31 | 11 s after start (patch-run reboot) | `gridworks_mqtt` active and reupload started 0.2 s earlier; derived generator "Calculating rswt_quadratic_params", "Got a Live forecast" in the same second |

Sweep of `gwspaceheat` / `gwspaceheat2` journals since 2026-11-01 on all
eleven pis: elm and fir are the only hits.

Ruled out:

- **SD card.** No mmc or ext4 errors in the kernel log, and the same
  files started clean two seconds later. A damaged file fails the same
  way on every start.
- **One box's hardware.** Two houses.
- **The 2026-12-01 kernel (6.12.115 → 6.12.119).** fir's abort predates
  it.

## Suspects

Pure Python cannot corrupt the glibc heap, so the fault is in native code
running in the scada process. The production stack (elm, 2026-12-01):
Python 3.12.12, numpy 2.4.2 linked to scipy-openblas 0.3.31.dev
(`DYNAMIC_ARCH`, `MAX_THREADS=64`), paho-mqtt 2.1.0, pydantic-core
2.33.2.

1. **numpy / OpenBLAS.** The flow module filters every pico post through
   a Butterworth filter that calls `np.linalg.solve` and `np.poly`
   (`gridworks-scada/gw_spaceheat/drivers/pipe_flow_sensor/signal_processing.py:59`),
   so LAPACK runs continuously. The derived generator's RSWT solve
   (`gridworks-scada/gw_spaceheat/actors/derived_generator.py:784`) runs
   only when its params change; on elm that was the boot, in the same
   second as the abort. fir's last lines show no solve.
2. **aiohttp's C extensions** (HTTP parser, multidict, yarl). elm's
   derived generator had just fetched the live forecast.
3. **paho-mqtt's network thread and Python's OpenSSL.** elm's abort came
   0.2 s after `gridworks_mqtt` went active and the reupload burst began.
4. **pydantic-core.** Every message is built and decoded through it.

The field rate is about one abort per 165 pi-days (two across eleven pis
in a month). A bench load that guesses at the trigger is unlikely to
meet it at that rate, so the first move identifies the native frame in
the field.

## Open

- Whether the LTN processes on the ltn box (`gwltn@<house>`, the same
  numpy and paho stack on another CPU) have ever aborted the same way.
- Whether a simulation host can stand in for a pi: it needs arm64 (the
  OpenBLAS kernel and the memory ordering both differ on x86) and the
  same code path (pico flow posts reach the flow filter). The beech-sim
  pod on hw2-1 already runs scada code; its logs can be swept for the
  abort.
- Whether glibc's `MALLOC_CHECK_=3` or `MALLOC_PERTURB_` on a bench pi
  turns the rare abort into a frequent one, which would make the harness
  practical.

## Next experiment

Make the next field abort name its caller. Set `PYTHONFAULTHANDLER=1` in
the scada unit's environment on every pi; on SIGABRT Python then writes
each thread's traceback to the journal before the process dies. The
setting is in both pi units, pinned by `tests/test_service_units.py`,
and every house runs it. `wiki/tools/check-scada-abort.sh` sweeps the
pi journals every four days and prints the traceback command on a hit. The bench harness on honeysuckle (Python 3.12 venv with
the production pins, `MALLOC_CHECK_=3`, the suspect's real call pattern)
follows once the traceback names a suspect.
