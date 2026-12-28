# JTL exports and launch recovery

## Command ownership

Each `JtlWorker` has one `JtlSession`, one pipe reader and at most one outstanding
command. The reader calls `JtlWorker.advance()` through `WorkerChannel.next`.
The UI can enqueue, signal cancellation and wake the reader. Only a matching
terminal event releases the pipe during normal operation.

| Work | Identity | Replacement and delivery |
| --- | --- | --- |
| Preview, exact preview, scope, motion | Queue ID 0, positive activity serial on the pipe | One pending value per editor. A replacement cancels a running preview and waits for its acknowledgement. No preview is journaled. |
| Export | Positive 64-bit journal ID, negative per-session wire ID | FIFO within one source. New previews never cancel exports. The journal reserves admitted work for its editor until completion or detach. |

The export menu opens after `source`. Before session installation the legacy
worker slot can buffer an initial preview. Admission of an export completes
after the journal write. An export can interrupt a preview. Cancellation targets
the editor's latest explicit export and is accepted only while queued or running.
A running cancellation is committed before the private `cancel` file is signalled.
The eventual child acknowledgement is consumed without a second notification.
The next dispatch clears the marker. A failed cancellation leaves the task live.

The reader checks wire identity and result type, then rechecks cancellation
after decoding. Meter updates belong to the matching command, including its
replay. Export progress uses the requesting activity's serial. Terminal events
carry `exportId` and listener `id=0` so a newer preview cannot hide the outcome.
Recovered exports suppress intermediate updates and mark their result
`recovered=true`. This keeps the current editor's exposure and controls intact.
Closed listeners receive no callbacks.

## Journal and publication

`JtlExportQueue.Journal` is shared within the app process. The path is
`getNoBackupFilesDir()/jtl-exports-v1`. The source key concatenates the hex
SHA-256 of the URI string from `PhotoLibrary.key` and the hex SHA-256 of the
input bytes from `JTL_PREVIEW_CACHE` before any fallback changes the environment.
Recovery requires reopening the same URI with the same bytes and read access.
There is no background service or durable copy of the original.

The big-endian JEQ1 file starts with magic 0x4a455131, the high-water ID
(long) and row count (int). Each row holds ID (long), state ordinal (byte),
source (modified UTF), UI serial (int), command (modified UTF), attempt count
(byte) and result URI (modified UTF). A trailing CRC32 covers all previous
bytes. The state ordinals follow the declaration in `JtlExportQueue.State`.
Changing that order requires a format change.

The journal permits eight live exports and 32 rows including history. Admission
evicts the oldest terminal row when full. IDs increase across eviction.
Commands are limited to 16,384 UTF-16 units, URI strings to 2,048 and the file
to 512 KiB. The loader checks bounds, checksum, row order, state fields and
exact length. A damaged file disables export admission while previews remain
available. It is preserved for diagnosis. Writes validate a snapshot, sync a
sibling temporary file and atomically replace the journal before updating
memory. A leftover temporary file is ignored. The guarantee concerns process
restart. Directory metadata durability under sudden power loss is unverified.

| State | Meaning and restart action |
| --- | --- |
| QUEUED | A command is admitted. Reopen resumes it with its original ID. |
| RUNNING | Dispatch increments attempts once. A lost first attempt requeues for CPU. A lost second attempt becomes FAILED. |
| STAGED | The private render finished. The command remains available to regenerate that render under the same attempt limit. |
| PUBLISHING | The owner has durably claimed the sole call to `publish`. A restart or unconfirmed return becomes UNCERTAIN. |
| PUBLISHED | Store the returned URI. Never dispatch again. |
| FAILED, CANCELLED, UNCERTAIN | Terminal. An uncertain save requires checking the gallery before requesting a fresh export. |

The reader clears the in-flight command before publication. The claim drops
the replay payload. The existing smali publisher inserts pending MediaStore
rows, writes the outputs and clears pending flags in a batch. It links each
result through `DevelopQueue.completed` and returns the last URI. A crash
between the batch and journal acknowledgement can leave visible output without
the journal URI or preference links. A crash earlier can leave pending rows.
At most one automatic publication is attempted per ID. MediaStore and the
private journal have no joint transaction. A new user request gets a new ID.

The [worker deadlines](NIGHT_RECOVERY.md#persistent-jtl-worker) still apply.
Startup has 120 s total and 60 s idle, commands 600 s total and 90 s idle,
and EOF has a separate 2 s exit wait. Unexpected exit or channel failure permits
one safe CPU child after the old child stops. A recovered second attempt starts
on CPU directly. No further child restart follows a CPU failure. Fatal decoder
reports, a surviving child, interruption, close, linker failure and full storage
stop in-session recovery. An editor close releases queued work and returns an
unfinished first render for a later reopen. The channel polls close within
200 ms while waiting. MediaStore, bitmap and filesystem calls have no such
deadline.

## FirstRun

`FirstRunState` tracks Nano plus FrameCheck as one launch operation and tracks
Night HTP and Night CPU separately. Each selected backend transitions from
`UNPREPARED` through `PREPARING` to `READY`, `FAILED` or `TIMED_OUT`.
An unused backend stays unprepared. The setup thread performs work outside
the state monitor. Only pending mode 10 or 11 returns true from `waiting`.
Night is pending while scheduled behind Nano and during CPU fallback.
Resolved failures release the shutter hold. Single-frame modes always pass.

* Nano uses `N7Htp.prepareLaunch` with its existing device order, CPU fallback,
  cache flush and verification reopen. `FirstRun.frame()` advances the panel
  at FrameCheck. A BACKEND deadline of 120 s bounds the launch wait. A vendor
  call may continue on the inference owner. A second waiter cannot accumulate
  behind it or inherit readiness from a late callback.
* On QNN devices `NightNet.warm/awaitWarm` share a WARM deadline of 90 s.
  Failure or timeout selects `NightNet.prepare(app,false,...)` with a fresh
  120 s BACKEND budget and bounded teardown. Other devices go directly to CPU.
  The capture path can reuse the warm verdict. Explicit retry can replace a
  completed failed warm future.
* A failed setup panel accepts a tap to retry unresolved modes. A working CPU
  fallback counts as ready. Ordinary attach/resume does not restart preparation.
  The existing fingerprint marker is written only after both modes are ready.
  It shortens visible setup on success and never authorizes a cache hit.

## Integration and verification

* `JtlWorker.smali` stores `commands`, passes the source URI to
  `JtlSession.run`, delegates synchronized request/cancel and lets the reader
  stop the process outside the UI monitor. Publication passes the event to
  `DevelopQueue.completed` for the admitted profile. `app/abi/CameraApi.java`
  mirrors the worker field and checked exceptions for Java compilation.
* `ColorActivity.smali` calls `DevelopQueue.restoreProfile` before the recipe
  or bundle branch and isolates recovered terminal results in `receive`.
  Profile precedence is saved state, recipe, intent, capture entry, then
  `vivid`. Unknown identifiers survive persistence. The renderer's profile
  support is unchanged.
* Existing `MainActivity` resume, pause and shutter calls use `FirstRun.attach`,
  `detach` and `hold`. Launch support and update policy are unchanged.
* `JtlExportQueueTest`, `DevelopProfileTest` and `FirstRunStateTest` cover the
  pure Java contracts. `WorkerChannelTest` and `BoundedWaitTest` cover pipe
  and timeout primitives. Run `python -B tools/validate_dev.py --d8`.

Device checks remain for smali assembly and execution, actual worker serial
echo, activity rotation and concurrent editors, cancellation during rendering,
process death around each publication boundary, paired MediaStore rows and
preference links, stale URI grants, storage latency and exhaustion, panel
reattachment, cold and cached launch, vendor hangs and real CPU fallback.
Check single-frame shutter responsiveness throughout preparation.
