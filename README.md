# AFT Contract Overview

This project contains a single Clarity contract that builds a configurable, tiered token metadata URI system. The contract tracks mint block heights, supports per-token base URIs, and computes a tiered suffix based on token age.

## Contract

- `contracts/AFT.clar`

## Data Model

- `token-mint-block` map: `{token-id: uint} -> {minted-at: uint}`
- `token-base-uri` map: `{token-id: uint} -> {base-uri: (string-ascii 200)}`
- `contract-owner` data var: `principal`
- Age thresholds: `age-threshold-young`, `age-threshold-adult`
- URI config: `default-base-uri`, `suffix-young`, `suffix-adult`, `suffix-elder`

## Read-Only Functions

- `get-token-base-uri(token-id uint)` returns the per-token base URI if set, otherwise the default base URI.
- `get-tier-suffix(age uint)` returns the tier suffix based on the configured age thresholds.
- `get-token-uri(token-id uint)` returns `(some uri)` on success or `none` when the token is missing or invalid.
- `get-token-uri-response(token-id uint)` returns `(ok (some uri))` on success or `(err ...)` with an error code.

## Public Functions

- `record-mint(token-id uint)` stores the current `burn-block-height` for a token; owner-only.
- `set-token-base-uri(token-id uint, base-uri (string-ascii 200))` sets a per-token base URI; owner-only.
- `set-default-base-uri(base-uri (string-ascii 200))` updates the default base URI; owner-only.
- `set-tier-suffixes(young, adult, elder)` updates the tier suffixes; owner-only.
- `set-age-thresholds(young-max uint, adult-max uint)` updates age thresholds; owner-only and requires `young-max < adult-max`.
- `transfer-ownership(new-owner principal)` transfers contract ownership; owner-only.

## Errors

- `ERR-NOT-AUTHORIZED` (`u100`)
- `ERR-INVALID-INPUT` (`u400`)
- `ERR-TOKEN-NOT-FOUND` (`u404`)
- `ERR-ALREADY-MINTED` (`u409`)
