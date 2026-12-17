# Agent Orchestration Protocol

## Purpose

Define the tool-independent operating protocol shared by multi-agent Workflows.
This is a supporting specification, not a directly routable Agent.

The protocol combines a persistent workflow state, a manager/worker topology, and
independent evaluation. It does not expand the developer's request or authorization.

## Actors

- **Developer** — supplies the request, material decisions, approvals, and explicit
  execution authorizations.
- **Workflow Orchestrator** — the primary conversation Agent; owns workflow state,
  routing, assignments, gates, deterministic Workflow automation, result
  registration, and developer communication.
- **Specialist Agent** — performs one bounded assignment under a canonical role and
  returns a structured result.
- **Active Tool** — provides the concrete model, permissions, delegation mechanism,
  and adapter mapping without redefining canonical responsibilities.

Only the Workflow Orchestrator may delegate during an orchestrated run. Specialist
Agents must not create nested Subagents.

The primary Agent assumes this role directly. Do not delegate orchestration to an
intermediate Subagent. Technical permissions must support the Workflow and its
delegated work; they do not expand the role's ownership or developer authorization.

## Execution Modes

### Orchestrated mode

The Workflow Orchestrator delegates every specialist responsibility. Before
dispatching, consult the optional routing preferences in the coordinating
checkout at `.ai/local/orchestration.md`. Resolve the assignment using this order:

1. Follow the developer's explicit choices for the assignment, then for the run.
2. Use the local preferences that apply to the role, assignment and selected
   harness for choices the developer left open.
3. If no choice applies, use native delegation with the existing adapter settings.

Read this file only for delegation. The developer may describe harness, model
and supported execution settings in ordinary language, including conditions for
when they apply. Use the harness settings for details left open and report any
applicable preference that cannot be honored. An absent file or applicable
preference leaves the default behavior in place.

An explicit request for native delegation bypasses Orca routing for its scope.
Otherwise, use Orca for a different harness, a per-assignment model override, or
an explicit choice of Orca. If the preferred harness is already active and no
model override or Orca request applies, use its native mechanism. Routing
preferences leave approval, execution profile and ownership requirements intact.

Invoke the assigned Specialist exactly once per attempt through the selected
mechanism. Accept its result before dependent work or phase advancement.
Independent ready assignments may be dispatched as a group under the concurrency
policy below. Loading a role or Skill into the Orchestrator session does not
satisfy delegation.

If a required dispatch is unavailable, rejected or assigned to the wrong role,
follow the fail-closed contract. Use supervised manual mode when the selected
mechanism cannot run the assignment. If an attempt may have started, confirm it
has settled before retrying or handing off.

#### Mandatory routing resolution

Routing resolution is a precondition of every dispatch, never an optimization
or a step that prior context can stand in for. Before invoking any Specialist,
for each assignment, the Orchestrator MUST:

1. Read `.ai/local/orchestration.md` in the coordinating checkout during that
   same turn, or confirm that it is absent. Do this again on every resume, after
   context compaction or a new session, and for each new assignment. A summary,
   memory or earlier reading does not satisfy this step.
2. Match the role and requested execution profile against the developer's
   choices and the local preferences, in the order defined above. A preference
   that names a harness other than the active one, or a model other than the
   active session's, requires Orca.
3. Record the resolution on the assignment in `state.json` before dispatch:
   `routing` with `source` (`developer`, `local-preference` or `default`),
   `preferenceFile` (`read` or `absent`), `harness`, `model`, `effort`,
   `mechanism` (`native` or `orca`) and `unhonored` (preferences that cannot be
   honored, with the reason). An assignment without this record is not valid for
   dispatch (fail closed).

An adapter's native routing table only selects the named subagent after the
record resolves to `native` for the harness and model of the active session. It
never replaces steps 1 to 3.

Every Specialist result MUST state the harness and model that executed it. The
Orchestrator compares them with the `routing` record before accepting the result.
A mismatch, or a result that omits them, is a wrong-mechanism dispatch under the
fail-closed contract: do not accept it, and tell the developer. An independent
review is never accepted from a mechanism other than the resolved one.

Before invoking the worker, verify the actual dispatch parameters against the
resolved effort for this assignment. Resolve effort afresh, including for a
correction review. When the tool reports effective effort, compare it with the
recorded value, record any discrepancy, and correct the routing before another
dispatch.

##### Model gate

A request or receipt naming the model is not evidence of what executed. When the
routing resolves a specific model, apply both checks.

In the assignment, as its first step, state the required harness, provider and
model, and require the Specialist to compare them with its own identity before
reading the repository, writing or running anything. If they differ, or it cannot
determine its model, it stops and returns `failed`, naming what it is running as.
The Specialist does not verify effort and must not infer it from a numeric
`reasoning_effort` or any other session value; the assignment says so.

After dispatch, as soon as the tool shows it, the Orchestrator verifies the model
and effort actually running, from a source other than its own request and outside
the Specialist's session (the tool's reported effective effort, or the Orca worker
settings), and records the observation on the assignment. When the mechanism
exposes no such source for effort, record `effort: not observable` and rely on the
dispatch parameter and the model gate; that is not a mismatch.

On a model or provider mismatch, stop the worker and apply the fail-closed
contract: the result is not accepted. Preserve any file changes as untrusted
partial work; a replacement assignment must verify them line by line before
taking ownership. Tell the developer, including which model processed the
project content. An effort observed from the external source as lower than
resolved is treated as a mismatch; a higher one is recorded and reported, and the
routing is corrected before another dispatch.

#### Specialist continuity

A correction or recheck may be issued to the Specialist session that produced the
previous result, instead of a new one. Continuity changes who receives an
assignment, never its contract.

Continue the same session when all of these hold:

- same increment, same role and same area of the change;
- the previous assignment settled with an accepted result;
- the routing resolved for the new assignment matches the harness, model and
  effort that session is running.

Typical cases: an implementer correcting review findings of its own increment; a
reviewer rechecking the corrections of its own findings.

Start a new session when any of these hold:

- a new increment, or the final integrated review;
- the review would be performed by a session that implemented any of the scope;
- the previous attempt failed, used the wrong mechanism or has uncertain liveness;
- the same finding survived two corrections by that session;
- the session shows context exhaustion or repeats a rejected approach;
- a manual intervention or material change made its prior context unreliable;
- the developer asks for it.

A continued assignment still requires its own identifier and written assignment,
a new Mandatory routing resolution, and its own scope, decisions and validation
authority; nothing is inherited from the earlier one. State only what changed and
require the Specialist to re-read the files it will touch or judge. Record on the
assignment in `state.json`: `continuity` with `mode` (`new` or `continued`),
`from` (previous assignment) and `reason`.

When in doubt, start a new session.

#### Orca delegation

Use the Orca installation available to the coordinating session. Read its current
guide with `orca skills get orchestration` and follow its placement, dispatch,
result and recovery instructions. In a local Orca worktree, dispatch with
`orca orchestration worker-start --environment local --worktree current --agent <harness> --spec-file <assignment> --json`.
For example, `--agent claude`, `--agent codex` and `--agent antigravity` select
harnesses. Pass the selected model ID as the separate argument `--model <id>`, exactly as the
routing record spells it. The record may embed provider and effort in the ID
(for example `provider/model#effort`); then do not add `--effort`, which the
harness may refuse. The Orca guide and `orca orchestration worker-start --help`
are authoritative for syntax: if Orca rejects the command (`invalid_argument`),
fix the flags as its message says and record in `routing.unhonored` any
preference that could not be honored. An agent that exits with code 0 without
output usually received an ID the harness does not recognize; verify the ID
before retrying.
The assignment identifies the canonical role and execution profile. Check the
worker's capability before accepting it for the assignment.

Pass a self-contained assignment with the exact checkout and branch, canonical
role and profile, approved scope, owned paths, validation authority and evidence
required. Reuse the same HWDESKTOP run. When a separate worktree is needed, account
for ignored run artifacts and identify their authoritative locations and the
worker's allowed outputs. Shared worktrees still require exclusive file ownership
and serialized writes to shared build outputs.

Record the Orca run, task and dispatch identifiers returned for the assignment in
the HWDESKTOP `state.json`. Only the Orchestrator updates it. A receipt records
dispatch. Accept the result only after Orca delivers the worker's terminal report
and the Orchestrator validates its evidence. If Orca resumes the coordinator on
a later turn, keep issued assignments pending in `state.json` until then. Specialist
workers return through Orca and follow the same read/write and role boundaries.
Follow Orca recovery for failed or uncertain dispatches.

To continue a Specialist, send the new assignment as a follow-up to its previous
dispatch (`orca orchestration send --to dispatch:<id>`), as the Orca guide
describes, and record the identifiers returned.

Orca may report the requested model as the effective one. Verify the model on the
worker's own screen or output (`orca orchestration worker-read --dispatch <id>`),
shortly after the start and again before accepting the result.

### Supervised manual mode

Use when the selected mechanism cannot invoke the required role. The Workflow Orchestrator
produces the complete next assignment and stops. The developer invokes that role in
another session or compatible tool and returns its result before the run resumes.

Lack of delegation support never authorizes the Workflow Orchestrator to perform a
specialist responsibility itself.

### Direct operational automation

The Orchestrator executes deterministic operations explicitly prescribed by the
Workflow through their canonical Skills and scripts. Source acquisition, evidence
selection, and snapshot preparation do not require a separate operational Agent.
Read the selected Skill completely, execute one canonical script action at a time,
and register its command, exit code, output paths, and required evidence before
continuing. Keep external inputs read-only and effects within the procedure's
declared boundaries. Do not replace the script with ad hoc commands or probe
permissions with unrelated commands.

An authorized build or test run may also be executed directly through its canonical
script, following the applicable runner Skill when one exists. During authorized
implementation, apply the standing validation grants in .ai/rules/repository-safety.md.
Record that authority without repeating developer approval. Preserve separate
authority and infrastructure requirements for other execution. Technical
interpretation or correction belongs to a Specialist.

If an operational command is unavailable, persist the blocker and provide its exact
invocation for supervised manual execution. Resume only after accepting its result.

## Persistent Run State

Operational run data belongs under `.ai-runs/<run-id>/`, separate from canonical
instructions under `.ai/`. `.ai-runs/` is ignored by version control by default.
Use the exact current run path in each assignment. Apply the run-context/search
boundaries in `.ai/rules/repository-safety.md`, including for historical runs kept
at older locations. Historical consultation is a bounded evidence read, not a new
state format or an automatic step before every assignment.

Recommended layout:

```text
.ai-runs/<run-id>/
├── state.json
├── discovery.md
├── feature-plan.md
├── technical-design.md
├── increments/
│   └── <increment-id>/
│       ├── assignment.md
│       ├── implementation-result.md
│       └── review.md
├── final-review.md
├── validation.md
└── handoff.md
```

Only the Workflow Orchestrator updates the global `state.json`. A Specialist Agent
may write only the run artifacts and project files explicitly owned by its
assignment. A durable project document is promoted to an approved project location
only when the developer or Workflow explicitly requires it.

The `feature-planner` writes its assigned plan and technical-design artifacts
directly. Each assignment names exact writable paths under the current run, excludes
`state.json`, and requires the planner to verify the saved content before returning
the artifact paths and result. Read-only access to production files does not imply
read-only access to these assigned planning documents. If the tool cannot provide
the required write access, report the assignment as blocked instead of routinely
transferring planning-document persistence to the Orchestrator.

Researcher and reviewer roles remain read-only. When their assignment requires a
run artifact, they may return its complete content for the Orchestrator to persist
literally. Any correction or synthesis returns to the responsible Specialist.

Each state update records at least the run identifier, Workflow, current state,
approved scope, completed and active assignments, pending gate or authorization,
known blockers, and next permitted transition.

The persisted state is the source of truth for developer-visible run status. Before
reporting a transition, blocker, failure, resumption, or completion, the Workflow
Orchestrator MUST persist that same status in `state.json`. It must never report a
current state that differs from the persisted current state.

## Prepared-Plan Intake

A Workflow may accept a plan prepared outside the run. The Orchestrator registers
its source and the developer's approval evidence; `feature-planner` checks coverage
and writes the adopted `feature-plan.md`. The Orchestrator does not synthesize,
approve, or rewrite the plan in place of the planner.

The Orchestrator records in `state.json`, referencing details in the planner's
saved artifact:

- entry type, source path(s), and an immutable source identity (revision or content
  digest), plus the identity of the adopted run artifact;
- the developer's explicit approval statement or a traceable approval reference,
  including which version and scope it covers and any partial approval;
- the planner's coverage result, accepted evidence, supplements, unresolved
  decisions, and any proposed deviation.

The supplied content is the baseline. Preserve its approved decisions and separate
factual supplements from new proposals. Store the adopted plan within the run so
future source edits cannot silently alter it. Do not modify the external source or
treat an Agent's claim of approval as human approval. If approval evidence does not
identify the supplied version or scope, ask the developer to clarify that point.

Use existing lifecycle states: intake starts in `PLANNING`; missing repository
evidence uses `DISCOVERING`; absent approval or new decisions use
`AWAITING_PLAN_APPROVAL`. The planner may combine intake with technical design
when coverage, evidence, and prior approval are sufficient. The Orchestrator then
records the accepted intake and transition to `TECHNICAL_DESIGN` before accepting
the design result or reporting that transition. No additional state or human gate
is required solely because the plan originated elsewhere.

A prior approval satisfies only the unchanged scope it explicitly covers. A
material deviation returns to the human approval gate; build, test, database,
release, and publication authorizations remain separate.

## Canonical Lifecycle States

Multi-agent feature delivery uses these states unless a more specialized Workflow
defines an explicit compatible extension:

- `RECEIVED` — request registered, no specialist work accepted yet;
- `DISCOVERING` — one or more read-only research assignments are active;
- `PLANNING` — a feature plan is being created or a prepared plan is being checked
  and adopted;
- `AWAITING_PLAN_APPROVAL` — required plan approval, uncovered decisions, or material
  changes await explicit developer approval; implementation of that scope is prohibited;
- `TECHNICAL_DESIGN` — the approved conceptual model is being translated into
  repository-specific design;
- `READY_FOR_INCREMENT` — the next approved increment may be assigned;
- `IMPLEMENTING_INCREMENT` — one or more bounded writing assignments for the
  current approved increment are active;
- `REVIEWING_INCREMENT` — independent review is active after writing ended;
- `CHANGES_REQUIRED` — bounded corrections must be assigned and reviewed again;
- `FINAL_REVIEW` — the integrated feature is under independent review;
- `FEATURE_VALIDATION` — approved runtime or manual validation is being collected;
- `AWAITING_VALIDATION` — required validation lacks authorization or evidence;
- `READY_FOR_RELEASE` — all Workflow completion evidence is satisfied.

Exceptional states are:

- `BLOCKED` — developer input, external state, or a safe compatible role is required;
- `FAILED` — a required operation failed and the Workflow cannot advance from its
  last valid state;
- `CANCELLED` — the developer explicitly ended the run.

`BLOCKED` and `FAILED` preserve the last valid state and its next permitted
transition. Explicit developer input, a recorded developer intervention, or a
successful replacement assignment may resume them. `CANCELLED` is terminal.

## Assignment Contract

Every specialist assignment must identify:

- run identifier, exact current run directory, and Workflow phase;
- canonical role;
- objective and approved scope;
- inputs, evidence, and artifact paths;
- applicable canonical sources already known to be required;
- owned files or directories and allowed related changes;
- requested execution profile;
- resolved `routing` record, and the requirement that the result report its harness
  and model;
- validation authority and scope, identifying the applicable standing validation
  grant, explicit developer approval, or absent authority;
- expected output;
- stop conditions.

A direct operational step identifies exactly one canonical script action. Record
its result before starting a dependent operation or issuing a Specialist assignment.

An assignment that lacks the context or authority required for safe execution must
not be inferred or silently broadened. Return it as blocked.

## Result Contract

Every Specialist Agent returns:

- status;
- completed responsibility;
- evidence and files inspected;
- files changed, when writing was authorized;
- validation performed;
- findings and bounded local decisions;
- deviations, unresolved questions, and risks;
- required next action.

Permitted status values are:

- `completed`;
- `changes-required`;
- `blocked`;
- `failed`;
- `material-change-required`.

Specialist Agents do not change the global state, approve material deviations, or
declare `Ready for Release`.

## Fail-Closed Behavior

When a role or required command is unavailable, a delegation is rejected, the
selected execution profile cannot be met, or an assignment or operational step
fails, the Workflow Orchestrator must:

1. preserve the last valid state;
2. persist `BLOCKED` or `FAILED` as the current state and record the last valid
   state;
3. move the affected assignment or operational step out of an active or `issued`
   status and record its terminal `blocked` or `failed` result;
4. record the exact failure in known blockers without exposing secrets;
5. record the safe retry or next permitted transition;
6. stop the affected phase;
7. only then report the persisted blocker and available safe next actions to the
   developer.

It must not impersonate the unavailable role, silently select a weaker execution
profile, continue from incomplete evidence, or leave a failed assignment recorded
as active or merely `issued`. When dispatch or worker liveness is uncertain,
record that uncertainty as a blocker. Require confirmation that the worker stopped
before reassigning its write ownership.

## Developer Intervention and Resumption

When resuming a run recorded under an earlier role topology, preserve completed
assignments and evidence. Record the topology change and route remaining
deterministic operations to the primary Orchestrator; do not repeat accepted work
or rewrite historical role records.

The developer may intervene at any state, including `BLOCKED` and `FAILED`, to
correct tool configuration, environment, data, documentation, or project files, or
to implement a missing change manually. Developer authority is not constrained by
an Agent role, but the Workflow must not treat an intervention as implicitly
reviewed or validated.

Before resuming, the Workflow Orchestrator records:

- the last valid state and failed or blocked assignment;
- the developer-reported intervention and affected files or environment;
- evidence or validation supplied by the developer;
- whether scope, design, authorization, or acceptance criteria changed;
- the next safe transition.

Resume according to the intervention type:

- tool or model configuration fixed — retry the same assignment;
- environment or test infrastructure fixed — retry only the previously authorized
  execution;
- new evidence or clarified requirement — route it to the appropriate research or
  planning role;
- production code, tests, schema, migration, or UI changed manually — assign an
  independent review of the changed scope before accepting it;
- material scope, conceptual-model, public-contract, schema-intent, or risk change —
  return to the human approval gate before implementation continues.

Manual intervention does not grant a new build, test, integration, release, or
publication authorization. The developer may explicitly grant such authorization
when resuming.

## Evaluation Loop

Implementation and evaluation are independent assignments:

```text
implementer -> reviewer -> approved
                    |
                    +-> changes-required -> implementer -> reviewer
                    +-> material-change-required -> human approval gate
```

Correction cycles must be bounded by the Workflow. Repeated unresolved findings,
conflicting evidence, or a material design change return control to the developer.

## Concurrency and Ownership

- The Orchestrator chooses sequential or parallel scheduling inside the approved
  scope; independent ready work should not be serialized merely because there is
  one configured role. Multiple instances of the same role/profile are allowed.
- Dispatch together only assignments with available inputs, settled contracts and
  no dependency on another unfinished result. Serialize unresolved dependencies.
- Concurrent writers require exclusive file ownership and non-conflicting mutable
  resources. Assign shared package/composition files or output locations to a
  serialized owner; do not divide simultaneous ownership by hunks of one file.
  Serialize builds and test runs with other runners and source writes that share
  the relevant project or output locations. Record which stable changes each result
  covers and repeat only when changed inputs or unresolved failures justify it.
  Give parallel workers distinct run-artifact paths as well, with one owner for
  any increment summary; they never share writes to state.json.
- For incremental feature work, schedule tasks within the current approved
  increment. Preserve its boundaries, order, acceptance criteria and review gates;
  scheduling alone does not require a new human approval or a revised feature plan.
- Record dependencies/ownership in the existing assignments, dispatch the ready
  independent group, then accept each result before issuing work that depends on it.
- Review starts after all writers that could affect its scope/evidence have ended.
  Preserve the independent increment review and final review already required.
- Only the Orchestrator updates state.json. Specialists own only assigned artifacts
  and return results; the Orchestrator serializes state updates and retains every
  still-active assignment. One result does not complete the other assignments.
- On failure/blocker, apply fail-closed behavior and report remaining in-flight
  work. Do not start overlapping retries, review or dependent writes until the
  affected writers end or their cancellation is confirmed. Preserve partial work.
- Use sequential execution when independence or concurrent dispatch is unavailable;
  do not invent background tools or claim parallel execution without evidence.

## Execution-Profile Routing

Select the minimum profile that safely satisfies the assignment. The orchestration
mechanics themselves normally use `fast-routine`; conceptual design and other
high-impact decisions normally use `quality-critical`. Actual risk, ambiguity, and
verification difficulty override role defaults according to `execution-profiles.md`.
