# Broker post-quantum key exchange

Status: Draft · Pass 0 · Updated 2026-12-07 · Linear: OPS-742

**EDD: yes** each step is verified by a run against a real broker: the
P-384 restriction by the `broker-p384` experiment and a live scada and
LTN reconnecting on prod, the upgrade by a rehearsal on a copy of prod's
broker config, and each client move by the group the broker negotiates
with it.

> What this is: three steps that move every broker session off a 256-bit
> curve. First a stopgap that needs no client change, then the broker
> upgrade that makes a hybrid post-quantum key exchange available, then
> the client change that makes each service use it.

## Why

Every scada, LTN and service session on the broker agrees its session key
with X25519, a 256-bit curve (measured 2026-12-03 on hw1-1, ports 5671
and 8883). The NSA advisory of 2026-12-02 tells operators to move to
post-quantum algorithms immediately, and one reading of it is that
256-bit curves are weakened by a classical attack. Recorded traffic is
exposed if the curve falls, whenever that happens, so key exchange comes
before authentication in the order of work.

The broker's certificates are not part of this design. The CA is RSA 4096
and the leaves are RSA 2048, which the advisory does not flag.

## What was measured

- Prod and the dev broker run RabbitMQ 4.1.8 on Erlang/OTP 27. 4.1.8
  refuses the hybrid group `X25519MLKEM768` and accepts P-384.
- RabbitMQ 4.4.1 on Erlang/OTP 29 negotiates `X25519MLKEM768` by default
  on AMQPS and MQTTS, and still accepts X25519 and P-384.
- The scada's Python on a house pi and the MarketMaker's on its box link
  OpenSSL 3.0, which has no ML-KEM. A uv-managed Python 3.12 or 3.13
  bundles OpenSSL 3.5, which offers the hybrid group by default.
- On a Pi 4 a P-384 handshake costs about 7 ms against 0.5 ms for X25519,
  once per connection.

## Step 1: P-384 on prod

One line in the broker's TLS block
(`gridworks-infra/rmqbot/rmq-docker/config/advanced.config`):
`{supported_groups, [secp384r1]}`, then a broker restart. P-384 is the
same kind of curve at about 192-bit classical security, and it is the
curve the advisory keeps approved. It is a stopgap: a quantum computer
breaks it as it breaks X25519.

Shown by `experiments/2026-12-03-broker-p384/`: prod's image and config
with that line refuses X25519-only and P-256-only clients, and a scada
(paho, MQTTS) and a gwbase actor (pika, AMQPS, the GRIDWORKS mechanism)
connect with no client setting, both on OpenSSL 3.0.

Before prod:

- An LTN and the scada-to-LTN link against the restricted broker.
- A reconnect on a session that was up before the restart.
- The analytics broker (`rmqtap`) uses the same image; decide whether it
  takes the line in the same change.

## Step 2: rehearse the upgrade to 4.4

The rehearsal runs on a copy of prod's broker config (the experiment's
stack). Prod is untouched until the runbook exists.

1. Enable `khepri_db`. It is the one feature flag disabled on prod and on
   the dev broker, and 4.3 and later require it, so the metadata moves
   from Mnesia to Khepri first.
2. Hop to 4.2.x. 4.1 cannot go straight to 4.4.
3. Hop to 4.4.x on Erlang 29.
4. Rebuild `rabbitmq_auth_mechanism_gridworks` in the 4.4 image and show
   it loads and passes claims to the auth authority.
5. Show the FIS gate (`rabbitmq_auth_backend_http`), MQTT cert login, the
   CRL check and the definitions import behave as on 4.1.8.
6. Read the 4.2, 4.3 and 4.4 release notes for changes to those four.

The rehearsal's output is the prod upgrade runbook and a list of what
broke. The prod upgrade is scheduled from that, as its own change.

## Step 3: clients onto a uv-managed Python

Each service's venv moves from a system-linked Python to a uv-managed
one, service by service. No code changes: OpenSSL 3.5 offers
`X25519MLKEM768` first, and a 4.4 broker picks it. Because 4.4 accepts
old and new clients together, the order among services does not matter
and none of them has to move on the day of the broker upgrade.

Clients: every scada and LTN, and each gwbase service that connects to
the broker (MarketMaker, registry, ear, journalkeeper, FLO, forecast,
shovel).

A client that runs as a container moves by its image base instead: the
image brings its own OpenSSL. The ear goes first, on the Debian 13
(trixie) Python image, `python:3.12-slim-trixie`, which reports OpenSSL
3.5.9 on both architectures (checked 2026-12-06; the ear's Dockerfile is
on `python:3.12-slim-bookworm`, OpenSSL 3.0). The build and deploy are
proved on the containerized ear (OPS-676); the hybrid negotiation is
checked after Step 2, since a 4.1 broker does not offer the group.

When every client negotiates the hybrid group, the broker's
`supported_groups` narrows to `x25519mlkem768` alone and Step 1's line
goes.

## Verification

- Step 1: `./check.sh` in the experiment folder prints PASS; on prod,
  every house and LTN is connected after the restart and an X25519-only
  probe is refused.
- Step 2: the rehearsal stack on 4.4 passes the same check with the
  hybrid group, and the broker contract test in `rmq-docker/tests`.
- Step 3: per service, the broker-side handshake shows `X25519MLKEM768`.

## Open

- Whether the Linux arm64 uv-managed Python bundles the same OpenSSL 3.5
  as the macOS build that was checked.
- How the scada's venv is built on a pi today (`tools/mkenv.sh` with a
  pyenv Python) and what changes for it to use a uv-managed one.
- The Khepri migration on a single node with our definitions import.
- The sim plant cannot reach a TLS broker; it is noted in the
  terminalasset executor's `simulated-plant.md` "Open" and is outside
  this design.

## Also on this issue

The key inventory this work began from is unfinished in two places: the
algorithm column in `gridworks-infra/authority/cert-inventory.md` and
the key types and OpenSSH versions in the ssh roster. The findings are in
the issue's comments. ssh user keys (all Ed25519) and the public HTTPS
endpoints are the next two items after the broker and are not in this
design.

## On completion

Fold into the rmqbot executor: the broker's key-exchange groups and why,
the RabbitMQ and Erlang versions, and the rule that a client's Python
bundles its own OpenSSL. Keep the experiment folder as the reproducer.
Delete this file and finalize the issue.

## Do this next

Step 2, the rehearsal, starting from `experiments/2026-12-03-broker-p384/`
with `ADVANCED=prod`: enable `khepri_db` on 4.1.8 and confirm the stack
still passes before the first hop.
