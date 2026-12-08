# Service images — how a GridWorks image is named and tagged

Status: Accepted · Pass 1 · Updated 2026-12-07

> What this is: the one grammar for every container image a GridWorks
> service repo publishes, so a tag in a pod file reads as a commit and
> every repo's workflow is the same workflow. The deployment rule that
> our services run native on their boxes is `service-deployment.md`
> "The pattern"; this file says what the image is when a stack pulls one.

## The grammar

- **Name**: `ghcr.io/thegridelectric/<package>`, where `<package>` is
  the Python package name in the repo, the folder under `src/` that the
  entrypoint imports: `gnr`, `gear`, `gwmm`, `gwpf`, `gwwf`, `gwflo`,
  `gwta`, `gjk`. The repo name and the service nickname are both
  spelled elsewhere; the package is what the image runs, and it is
  spelled once, in the repo. Where a repo has no single package, the
  name is the repo name without its `gridworks-` prefix: `scada`,
  `web-backend`. An image that is only for development says so with a
  `-dev` suffix: `web-frontend-dev` runs the vite dev server, and
  `web-frontend` is the name of the built bundle when there is one.
- **Tag**: `<YYYYMMDD>__<short sha>`, the commit's date in UTC and the
  first seven hex of its sha: `gnr:20261126__3e9c863`. Both parts come
  from the commit, so the tag is known before CI runs and a rebuild of
  one commit gives one tag. `latest` is also pushed and is never pinned.
- **Separator**: two underscores, as the broker vhost grammar
  (`provisioning.md`, `<universe>__<run>`) uses.
- **Labels**: `org.opencontainers.image.revision` is the full commit
  sha and `org.opencontainers.image.source` the repo URL, set by the
  workflow.
- **A laptop build** is `<package>:<YYYYMMDD>__<short sha>__dirty` with
  no registry prefix, so it cannot be pushed by mistake.
- **Every branch publishes**: the repo's `.github/workflows/image.yml`
  runs on every push to any branch that touches the image's inputs, with
  `workflow_dispatch` for a rebuild, and publishes the commit's tag. A
  branch's image is what an experiment pins before the branch merges, so
  the experiment runs first and the PR merges what it witnessed.
- **`latest` follows the deploy branch** (`main`; `dev` for
  gridworks-terminalasset) and moves only when the commit is that
  branch's tip at merge time, so two pushes close together cannot leave
  it on the older one.
- **Platforms**: `linux/amd64` and `linux/arm64`, each built natively on
  a runner of its own kind (`ubuntu-24.04`, `ubuntu-24.04-arm`) and pushed
  by digest; a merge job puts the two digests under the tag as one
  manifest list, annotated with the repo URL. Layers cache per platform
  in the Actions cache. A run is one to two minutes, most of it runner
  choreography; emulation would make a compile step (the OpenModelica
  FMUs in gridworks-terminalasset) impossible and a Node install ten
  minutes.
- **Settings in the environment, state on a volume**: no `.env` or
  credential file in the image; settings are the service's `<PREFIX>_`
  variables (`actors.md` "per-service settings"); the XDG data and state
  homes point at one mounted `/data`.
- **The package is public**, so a stack that runs the service pulls it
  at a pinned tag with no login.

## One image, several commands

A repo whose one image runs more than one process picks the process by
the container command: `scada` runs the scada and the MQTT-side LTN;
`web-backend` runs `api` or `gateway`. Deployment counts and roles are
not in the image name.

## Outside the grammar

The dev broker image `dev-rabbit` is RabbitMQ with baked definitions,
built by gridworks-base's `broker-image.yml` when the definitions
change and pulled as `:latest` by every repo's dev-broker compose;
`provisioning.md` states it. Its name and tag grammar are its own.
