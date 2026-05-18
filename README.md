# cadenza

> *Turning the cadence of continuous sensor streams into regulatory-grade
> digital outcome measures.*

`cadenza` is the reference project of the **Digital Biomarker (dBM) and
Remote Patient Management (RPM) chapter** within RIS Data, Analytics &
Research (DA&R). It demonstrates an end-to-end, reproducible analytics
pipeline that turns multi-day wearable sensor streams from decentralized
clinical trials into **novel digital outcome measures (dOMs)** with a
transparent V3 evidence package - the foundation for regulatory and
clinical-community acceptance.

## Highlights

- **R package** with a clean, testable API (`R/`, `tests/testthat/`).
- **Quarto analysis report** (`analysis/report.qmd`) rendered via `make`.
- **Three candidate dOMs**:
  - *Circadian Cadence Index (CCI)* - couples circadian rhythm regularity
    with peak ambulatory cadence.
  - *Effort-Adjusted Mobility Score (EAMS)* - quality-weighted step volume
    × life-space, penalising low-quality "junk steps".
  - *Autonomic Recovery Slope (ARS)* - sleep-adjusted longitudinal HRV slope.
- **V3 framework** (Verification / Analytical / Clinical validation)
  aligned with the Digital Medicine Society reference.
- **Dev container** + **GitHub Actions** to render the report and
  publish it to **GitHub Pages**.

## Quickstart

```bash
make install      # install the R package
make test         # run testthat suite
make report       # render the Quarto report to _site/
make preview      # live preview at http://localhost:4848
```

## Dev container

See [example devcontainer/devcontainer.json](example%20devcontainer/devcontainer.json).
Copy to `.devcontainer/devcontainer.json` to use it directly in VS Code.

## Publishing

Pushes to `main` trigger
[.github/workflows/publish.yml](.github/workflows/publish.yml), which
renders the report and deploys to GitHub Pages. In the repository
settings, set **Pages → Source = GitHub Actions**.

## License

MIT - see [LICENSE](LICENSE).
