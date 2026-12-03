# Examples

The files in this folder are the synthetic inputs and the committed packs and ruling used in the README Quickstart and the Operator Guide. A live assemble from the three input files writes packs that match the committed files in `packs/` byte for byte. The commands below were run against a release build, and their output is recorded here.

Build the binary from the root of this repo and put it on PATH.

```
cargo build --release --target-dir target
export PATH="$PWD/target/release:$PATH"
```

The commands below run from the root of the repo.

## Inputs

| File | What it is |
| --- | --- |
| `synthetic-catchledger-ledger.json` | A catchledger ledger holding two checks, style checks and unit checks |
| `synthetic-canaryfield-results.json` | Planted-defect scores for those checks |
| `synthetic-blindgate-evidence.json` | Blindness traces |
| `decision-unit-checks.json` | A `tameshi-decision/1` record that recommends `keep` for unit checks |
| `packs/001-style-checks.json` | The assembled pack for style checks, below the 30-defect floor |
| `packs/002-unit-checks.json` | The assembled pack for unit checks, at the floor |
| `ruling-unit-checks.json` | An unsigned quarantine ruling for unit checks |
| `ruling-unit-checks.md` | The pull request body rendered from that ruling |
| `refusal.txt` | Captured standard error of a below-floor `tameshi rule` |
| `kill-refusal.txt` | Captured standard error of `--ruling kill` on a pack that recommends `keep` |

## Assemble, rule, and validate

```sh
mkdir -p /tmp/tm-demo/packs /tmp/tm-demo/rulings

tameshi assemble \
  --catchledger examples/synthetic-catchledger-ledger.json \
  --canaryfield examples/synthetic-canaryfield-results.json \
  --blindgate examples/synthetic-blindgate-evidence.json \
  --packs-dir /tmp/tm-demo/packs

tameshi rule \
  --pack /tmp/tm-demo/packs/002-unit-checks.json \
  --ruling quarantine \
  --expires 2027-03-01 \
  --today 2027-01-30 \
  --out /tmp/tm-demo/rulings

tameshi validate \
  --pack /tmp/tm-demo/packs/002-unit-checks.json \
  --catchledger examples/synthetic-catchledger-ledger.json \
  --canaryfield examples/synthetic-canaryfield-results.json \
  --blindgate examples/synthetic-blindgate-evidence.json

tameshi validate-ruling \
  --pack /tmp/tm-demo/packs/002-unit-checks.json \
  --ruling /tmp/tm-demo/rulings/ruling-unit-checks.json \
  --body /tmp/tm-demo/rulings/ruling-unit-checks.md

cat /tmp/tm-demo/rulings/ruling-unit-checks.md
```

The four `tameshi` commands print nothing when they succeed. The last line prints the ruling body that `tameshi rule` wrote. That body matches `ruling-unit-checks.md` in this folder. The pack written to `/tmp/tm-demo/packs/002-unit-checks.json` matches `packs/002-unit-checks.json` byte for byte.

The same two validate commands also exit `0` and print nothing when they are pointed at the committed files `packs/002-unit-checks.json`, `ruling-unit-checks.json`, and `ruling-unit-checks.md`.

```markdown
# Ruling for unit checks

The evidence pack for this check has been assembled and stands at or above the evidence floor on both legs. The ruling below is issued from that pack and every number in the receipts is read from it.

This ruling is unsigned. A human signs it outside the tool before the pull request is submitted, and nothing is deleted by this ruling.

| Evidence | Value |
| --- | --- |
| Repository | synthetic-repo |
| Check | unit checks |
| Ruling | quarantine |
| State after ruling | quarantined |
| Expiry | 2027-03-01 |
| Fires | 40 |
| Blocks | 6 |
| Catches | 3 |
| False blocks | 1 |
| Unattributed blocks | 2 |
| False block rate | 0.166667 |
| Runtime seconds | 900 |
| Total cost USD | 0.12 |
| Cost per catch USD | 0.04 |
| Canary scored defects | 30 |
| Canary caught | 30 |
| Canary waved through | 0 |
| Canary gate broken | 0 |
| Canary not applicable | 0 |
| Canary catch rate | 1.0 |
| Canary defects held | 30 |
| Canary defects required | 30 |
| CI history days held | 14 |
| CI history days required | 14 |
| Blindness traces | 1 |
```

## Below-floor refusal

`001-style-checks.json` holds `0` scored `canaryfield` defects (`30` required), so `tameshi assemble` marks `"below_floor": true` (`canary_shortfall: 30`) and `tameshi rule` refuses to issue a ruling on it.

```sh
tameshi rule \
  --pack examples/packs/001-style-checks.json \
  --ruling quarantine \
  --expires 2027-03-01 \
  --today 2027-01-30 \
  --out /tmp/tm-demo/rulings
```

```text
ruling refused for check style checks because the evidence is below the floor. the canary evidence leg holds 0 of 30 required scored planted defects and falls short by 30.
```

The refusal goes to standard error, the command exits `1`, and no ruling file is written. The same line stands captured in `refusal.txt` in this folder.

## Decision pack

When `tameshi assemble` is also given `--decision examples/decision-unit-checks.json`, the unit checks pack is written as `tameshi-pack/2` with recommendation `keep`, and the style checks pack stays `tameshi-pack/1`. A later `tameshi rule --ruling kill` on that pack exits `1` and prints the line below.

```text
a kill ruling requires a decision record recommending kill in the pack
```

The same line stands captured in `kill-refusal.txt` in this folder. `tameshi rule --ruling keep` on the same pack succeeds and writes an unsigned keep ruling.

The [Operator Guide](../docs/GUIDE.md) walks through human sign-off and CI validation of committed rulings.
