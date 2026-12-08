# Settlement without a chain, and signing that survives a curve break

Status: Draft · Pass 0 · Updated 2026-12-03

> What this is: a sketch of how MarketMaker payments and TaTradingRights
> can be built so that a break of elliptic-curve signatures, classical or
> quantum, forces a key rotation and nothing more. Pre-spec, not
> normative. Settlement mechanics and the anchoring target stay with
> OPS-501 and OPS-391; the signature scheme for signed sema records stays
> with OPS-574.

## The threat this is designed against

The NSA advisory of 2026-12-02 tells operators to move to the NIST
post-quantum algorithms immediately. One cryptographer's reading is that
256-bit elliptic curves (P-256, Ed25519) are weakened by a classical
attack. The NSA has not confirmed that reading.

- [words.filippo.io/nsa-advisory](https://words.filippo.io/nsa-advisory/)
  > are likely broken or significantly weaker than we thought

Two properties of the threat shape the design.

- **Payments and rights depend on signatures.** A signature break means
  forgery from the day the attack is practical: whoever recovers a
  private key from a public key signs as its owner. Records signed
  earlier stay trustworthy only if something outside the signature
  fixed them in time before the break.
- **Hashes are not implicated.** Anything that depends only on SHA-2 or
  SHA-3 (hash chains, Merkle roots, hash-based signatures) survives.

## The sketch

A hundred homes trading with one contracted MarketMaker is bilateral
netting between known parties. The amounts per market interval are cents
and the money already moves monthly, to the TaAggregator
(`../../economy-energy-markets/executor/value-flow.md`). Per-trade
payment on a chain adds token price exposure and a money-transmission
question and buys nothing the structure below lacks.

1. **Signed receipts.** Each bid acceptance is a sema word signed by the
   MarketMaker and hash-chained into an append-only record. The LTN
   keeps its own copy. This is the micro-contract per slot, and the
   record is the one OPS-501 proposes.
2. **Net settlement in dollars.** Positions net over the settlement
   period and settle by ACH or the bill. No party keeps a token balance.
3. **Hash-only anchoring.** The Merkle root of the record is published
   on a schedule to witnesses outside GridWorks. This is the
   neutral-witness piece of the trust principle, and it is the one job a
   public chain does well. Because only a hash is published, the witness
   is replaceable and its own signature scheme does not matter to the
   record's integrity. The choice of witness is OPS-391's.
4. **TaTradingRights as a renewable grant.** The homeowner's key signs
   the grant for a bounded period and renews it. A change of signature
   scheme is then a re-issue at the next renewal. Clawback stays
   immediate and unilateral
   (`../../economy-energy-markets/executor/primary.md` invariant 10).
5. **Scheme named in every signed record.** The signature field names
   its scheme and verification dispatches on it. A record may have two
   signatures under different schemes while a transition is under way.
6. **Conservative roots.** Long-lived keys (the CA, a validator's root,
   a homeowner's root) use SLH-DSA, which rests on hash security alone.
   Operational keys use ML-DSA. The split keeps the roots clear of any
   future weakness in lattice schemes.

## Consequence for the owner's key

The vision makes the TaOwner a first-class signing principal from the
first ceremony, because "provenance does not upgrade in place"
(`../../vision/data-meaning-sovereignty.md` "Sovereignty of the person").
An owner key generated on a 256-bit curve would have to be re-attested
later. The first owner ceremony therefore needs a post-quantum scheme
available on whatever device the owner signs with, and that constraint
belongs in OPS-574's scheme decision.

## Public chains, as witnesses only (2026-12)

Ad-hoc web research from the week of the advisory, mostly the chains'
own material; verify before relying.

| Chain | Post-quantum account signatures | Consensus |
|---|---|---|
| Algorand | Native Falcon-1024 accounts on mainnet since 2026-08; rekeying keeps the address | Partly classical; stated goal end of 2027 |
| Solana | Backup-key registration (Falcon-512, ML-DSA-44, SLH-DSA-128s) targeted for 2027-03-31 | Targeted for end of 2027 |
| Ethereum | secp256k1 accounts; ML-DSA only in prototype contract wallets on testnets | No adopted profile; third-party estimates 2028–2030 |

Algorand is the best positioned of the three. Its scheme is Falcon, and
the NSA's approved suite (CNSA 2.0) names only ML-DSA for general-purpose
signatures. For hash-only anchoring the difference is small, since the
record's integrity does not depend on the witness's signatures.

## Open

- **Settlement mechanics.** The economy executor's `settlement.md` is
  unwritten: who computes the net, who can dispute it and from which
  record, and what the LTN's copy of the receipts is for in a dispute.
- **Admission fee.** `bid.SignedMarketFeeTxn` is a legacy field for a
  per-bid fee transaction. Under net settlement a fee is a line in the
  monthly net, and the field has no job.
- **Witness set.** How many independent witnesses, and whether a public
  chain is one of them (OPS-391).
- **Device support.** Which post-quantum signature libraries run on the
  Pi, in the browser and on a phone, for the owner ceremony.
