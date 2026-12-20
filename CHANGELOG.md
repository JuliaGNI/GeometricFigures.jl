# Release Notes

All notable changes to GeometricFigures.

The TikZ figures of the JuliaGNI packages, compiled in light and dark themes and published on the
package's site.


## [Unreleased] — targeting 0.1.0

### Changed

* **The last decoder layer of `sae-paper-architecture` is `GradientQ(2N, 10N, tanh)`, as in the
  paper's revised figure.** The linear-wave experiment of the paper (arXiv:2312.10004) was re-run
  with the decoder that `GeometricMachineLearning.SymplecticAutoencoder` builds with one output
  layer, which upscales by `sympnet_upscale = 5` like every other gradient layer; the figure had
  `GradientQ(2N, 2N, tanh)`. Nothing else in the figure changes.

* **In `cylinder-to-poloidal` the far side is faded, no longer dashed, and the axis of revolution
  is a thin solid line.** Dashes now mark only the rotating level with p_θ > 0; before, they
  also marked the far side and the axis. The style `hidden` keeps the opacity 0.38 and drops its
  dash pattern, so a curve keeps its own pattern behind the surface.

* **The header of the `Documenter.yml` workflow is correct again.** It named an installer script
  that does not exist, a `DOCS_EXCEPTIONS` list that does not hold this repository, and the
  directories of a local checkout. It now says that the repository is in the `docs_additions` of
  the harness profile, which `harness workflows --apply` and `verify-workflows.jl` both read, and
  it names the template in the ResearchHarness. Comments only; the workflow does not change.

* **Julia 1.12 is the floor** (`[compat] julia = "1.12"`). This version does not install on
  Julia 1.11 or earlier. The package's code has no version-conditional branch and no workaround
  for an older Julia, so nothing is deleted.

* **CI uploads coverage from the `Julia 1 - ubuntu-latest` job.** It replaces `Julia min`, and a
  test job saves the Julia cache only when it succeeds.

* **The tests of `source_date_epoch` moved from `test/epoch.jl` to `test/integration/epoch.jl`.**
  The test convention keeps a test file at the top level of `test/` only where it mirrors
  `src/<name>.jl`, and there is no `src/epoch.jl`. The function is in `src/build.jl`, whose mirror
  `test/build.jl` already holds the tests of `build`.

* **The test dependency Aqua has the floor 0.8.14** (`Aqua = "0.8.14"` in `test/Project.toml`).
  CI's Downgrade job runs the tests at the `[compat]` lower bounds. Aqua 0.8.0 to 0.8.13 read the
  `mt` field of `Core.TypeName`, which Julia 1.12 does not have, so the piracy check throws a
  `FieldError`. Aqua 0.8.14 is the first release that reads `Core.methodtable` instead.

* **A figure's script runs on Julia 1.14.** From 1.14 on, `Module()` binds its own `eval` and
  `include`, so the definitions that `compile` added for 1.12 and 1.13 threw "cannot define
  function eval; it already has a value", and every figure with a script failed to build.
  `compile` now adds them only where the new module lacks `include`.

### New Features

* **`round-chart-area` shows why a symplectic chart without a hole cannot hold a rotating orbit of
  each family and the annulus between them.** New in the paper on symplectic autoencoders
  (arXiv:2312.10004): the latent curves τ± of the orbits O±, traversed along the pendulum's flow,
  are nested and run in opposite directions, so their signed areas have opposite signs. (a), (b)
  The round chart's missing origin shifts them by ∓2πa, to J ∓ 2πa; the apex is labeled ν_a: 2πa,
  the circle p_θ = a that the round chart contracts to it, of action 2πa. (c), (d) A decoder of the
  whole plane, here with a cap C over O₊, would need the same area J for both; the arrow from (d) to
  (c) is crossed out in red, since no such symplectic decoder exists. (e) The annulus on the cylinder cut
  open along θ = 0: the circle p_θ = 0 divides it into two halves of area J, the equal actions of O₊
  and O₋ along the flow.

* **`sae-paper-left-inverse-architecture` shows the left-inverse symplectic autoencoder of the
  paper's linear-wave experiment.** New in the paper on symplectic autoencoders
  (arXiv:2312.10004), laid out like `sae-paper-architecture`: the decoder is that figure's, and
  the encoder applies the inverses of its layers in reverse order, `GradientQ(2N, 10N, tanh)⁻¹`,
  `PSDLayer(2n, 2N)⁺`, `GradientP(2n, 10n, tanh)⁻¹` and `GradientQ(2n, 10n, tanh)⁻¹`. Each encoder
  layer is on the row of the decoder layer it inverts, joined to it by a dashed line, since the two
  share their weights.

* **The pendulum-autoencoder figures use the Julia logo colors, and the p_θ > 0 rotating family is
  the rotating orange, dashed.** Librating orbits `lib` are Julia blue `4063D8` (was `3B75AF`), the
  separatrix `sep` Julia red `CB3C33` (was `B03030`), networks and caps `net` Julia green `389826`
  (was `4E9A4E`), as in the paper. Rotating orbits (`rot`, `C1701E`) and the lobe (`lobe`,
  `FFD700`) have no Julia counterpart and keep their colors. The family R₊ (`up`, was purple
  `7A5AA8`) is `C1701E`, the colour of `rot`: every curve drawn in `up` (orbits, levels, plot lines
  and legend samples) is `densely dashed`, and its fills, hatching, marks and labels are orange. This
  shows in `action-angle-chart`, `angle-atlas`, `atlas-vs-chart`, `branch-invariants`,
  `covered-half`, `rotating-cap` and `upper-branch`; eight more figures define `up` and do not draw
  it. In `rotating-cap` the curves of the right latent plane stay solid, as in the paper.
  Fourteen figures are resynced with the paper's current sources at the same time; with
  `magnetic-well` and `round-chart-area`, every figure of the topic that has a source in the paper
  is pixel-identical to it in the light theme. Besides the colours, the resync brings bold panel labels; a solid separatrix in
  `librating-area` and `rotating-area`, whose dashed orbit is now the p_θ > 0 one; `angle-atlas`
  labels its orbits H = −0.7 and H = 2, and its charts V₁ and V₂,₁ are teal `2A8C82` and slate
  `5D6B7A`; `three-cases` orders its panels as the chart r = e^(−p_θ), the round chart and the
  decoder of the whole plane (caption updated); `three-charts` letters its panels (a)–(c) and draws
  the stand-in level in the lobe in green; `cylinder-to-poloidal` shows M_a cut at p_θ = a with the
  annulus A = {H ≤ 1.6} hatched in all three panels; `separatrix-limit-above` fills the band in the
  lobe colour and adds a dashed orbit at H = 1.15; `banana-any-chart` fills its region `net!10`;
  `rotating-cap` labels its caps "cap of R₋" and "cap of R₊".

* **`figure_url(name; theme, format, dpi = nothing)` locates published figures.** Returns the URL
  of a figure in the `"light"` or `"dark"` theme, as `"pdf"`, `"svg"` or `"png"`. A PNG requires a
  `dpi` of 150, 300 or 600. Throws `ArgumentError` for an unknown figure name, theme or format, for
  a PNG without such a `dpi`, and for a `dpi` on PDF or SVG.

* **`GeometricFigures.build(outdir; names)` compiles figures in both themes.** Renders each figure
  to PDF, SVG and transparent PNG at 150, 300 and 600 dpi. Two builds of the same commit on one
  machine give byte-identical files: `SOURCE_DATE_EPOCH` is the commit time of the figure's last
  change, so `build` throws in a shallow clone, and `docs/make.jl` fetches the full history first.
  A source that does not compile throws an error that names the figure and quotes the last 20
  lines of its log. A tool that is not on the `PATH` throws an error that names it.

* **`GeometricFigures.figures()` lists the figure manifest.** Returns every figure of
  `src/figures.toml`, each with its name, topic, caption and TeX engine.

* **`geometricfigures.sty` provides theme colours and a palette.** Defines `fg`, `bg` and `muted`,
  which switch between the light theme (black, white, gray) and the dark theme (white, black,
  white), and the Matplotlib tab10 colours `mblue`, `morange`, `mgreen`, `mred` and `mpurple`.

* **The seed figure `dogleg-tikz` replaces SimpleSolvers' `dogleg_tikz_light` and
  `dogleg_tikz_dark` pair.** One source renders both themes, pixel-identical to the two old sources
  at 300 dpi.

* **The site deploys unversioned to the `gh-pages` root.** The figures are under
  `https://juliagni.github.io/GeometricFigures/figures/`, and `figures.css` beside them is the
  theme switch that a Documenter manual loads as a remote asset.

* **The repository is `JuliaGNI/GeometricFigures.jl`, so the site and every figure URL are under
  `https://juliagni.github.io/GeometricFigures.jl/`.** The earlier address
  `https://juliagni.github.io/GeometricFigures/` served the site only in the minutes between the
  first deployment and the rename, and GitHub Pages does not redirect it.

* **The 13 TikZ figures of GeometricIntegrators, GeometricProblems and SimpleSolvers are figures
  of the package.** The topic `integrators` holds the ten projection and variation figures of
  GeometricIntegrators, `problems` holds `pendulum` and `double-pendulum`, and `solvers` holds
  `solver`. Each source renders both themes. Each light theme, and the dark themes of `pendulum`
  and `double-pendulum`, are pixel-identical to the old sources at the old resolution. The other
  11 dark themes are new.

* **`geometricfigures.sty` defines `onfill`, `axes`, `pointer` and four fill tints.** `onfill`, for
  text and strokes drawn on a colour fill, is black in both themes. `axes` is darkgray in the light
  theme and gray in the dark theme. `pointer`, for an arrow from a label to a point on a colour
  fill, is `blue!40!fg` in the light theme and `blue!60!white` in the dark theme. `morangetint`,
  `mbluetint`, `mpurpletint` and `mredtint` are 40 % of their palette colour in the light theme
  and 70 % in the dark theme.

* **`scripts/compare.jl` compares every figure with its original sources, and
  `scripts/check-dark.jl` checks the dark themes.** `compare.jl` reads the originals from `scripts/references.toml`,
  compiles each one with its old engine, as many times as its old build ran it, on its
  repository's `origin/main`, and prints the number of differing pixels at the old resolution.
  `check-dark.jl` counts the opaque pixels of each dark PNG that are darker than 25 % grey and not
  a colour fill. Each script exits with status 1 on a difference or a dark pixel.

* **The 34 figures of GeometricMachineLearning are figures of GeometricFigures.** They include the
  three that GeometricOptimizers holds and the two that GeometricProblems holds, on the topic pages
  `neural-networks`, `optimizers`, `manifolds`, `reduced-order-modeling`, `data`, `problems` and
  `logos`. Each has one source for both themes, and `scripts/references.toml` lists the old sources
  it replaces. Against them, every figure renders pixel-identical at the old resolution, except
  where a cause is stated: `solution-manifold-2` has black tick labels in the light theme, where
  the original's were white, and a white box in the dark theme, where the original's was black;
  `third-degree-spline` takes GeometricMachineLearning's `very thick` lines, which
  GeometricProblems' version lacks. `general-optimization`, `logo` and
  `logo-with-name-without-jl` had no dark version and gain one. `grassmann-sampling` keeps
  GeometricMachineLearning's `rosenbrock_plot.jl` as `grassmann-sampling.jl`, the script that
  writes its raster input `rosenbrock_naked.png`; the build runs it, no longer TeX through
  `\write18`, and the PNG is not committed.

* **`GeometricFigures.build` runs a figure's Julia script before TeX.** Where a figure's directory
  holds `<name>.jl`, `build` runs it in a new module, in the build copy of that directory, so that
  it writes the figure's raster inputs there. A script that throws makes `build` throw, naming the
  figure. The scripts load their packages from the active environment: `docs/Project.toml` holds
  CairoMakie, and `scripts/compare.jl`, `scripts/check-dark.jl` and `scripts/reproducible.jl` run
  with `--project=docs`.

* **`transformer-upscaling`, `logo`, `logo-with-name` and `logo-with-name-without-jl` load the
  `neuralnetwork` package of the TeX distribution.** No copy of it is in the repository, so the
  build needs the package installed (TeX Live `collection-pictures`). A neuron's text is `onfill`.
  `transformer-upscaling` draws its transformer box itself, as a `fit` node over the neurons it
  encloses, in place of GeometricMachineLearning's `\maketransformerblack` and
  `\maketransformerwhite`.

* **In the dark theme `bg` is `#1F2424`, the page background of Documenter's `documenter-dark`
  theme, no longer black.** The figures are transparent, so `bg` shows only where a source fills
  with it or mixes a colour with it: a label mask, an open marker, a grey `fg!<p>!bg`, a tint
  `<colour>!<p>!bg`. On a `documenter-dark` page those were pitch-black patches; now a mask is the
  page colour. The value is the `background-color` of `html.theme--documenter-dark` in
  Documenter's `assets/html/themes/documenter-dark.css` (every release from 1.8.1 to 1.19.0).
  `fg` stays white, which is also that theme's text colour. Every light render is byte-identical
  to before. Eight dark renders change: the open markers of the six projection figures of
  `integrators`, the text on the central node of `solver`, and the grey fill of `vp-transformer`,
  which is lighter and no longer pixel-identical to GeometricMachineLearning's dark original
  (`scripts/references.toml` says so). The dark previews of the site are on `#1F2424`.
  `scripts/check-dark.jl` now counts the opaque, unsaturated pixels darker than `bg` (HSL
  lightness below 0.11, where `bg` has 0.13) instead of those darker than 25 % grey: with a grey
  `bg`, a mask, a grey `fg!<p>!bg` and a tint `<colour>!<p>!bg` are as light as the page or lighter,
  and a faint tint mixed with it has too little saturation to pass as a colour fill.

* **14 figures of homogeneous spaces, Lie groups and tangent spaces from the talk *Geometric
  Machine Learning* (LMU, September 2026).** Twelve are in the topic `manifolds`:
  `homogeneous-space`, `homogeneous-space-action`, `lie-group-venn`, `lie-group`, `lie-algebra`,
  `lie-algebra-representation`, `projected-diagram`, `tangent-space`,
  `manifold-with-tangent-space`, `manifold-with-tangent-space-e`, `homogeneous-geodesics` and
  `skew-sym-projection`. Two are in `optimizers`: `general-optimization-notation` and
  `manifold-optimization-motivation`. Names are the talk's file names with `-` for `_`, with four
  exceptions:
  - the talk's `manifold` is `homogeneous-space-action`, because a generic name is permanent once
    deployed;
  - its `skew_sym_visualization`, a different picture from the existing `skew-sym-visualization`
    (a general matrix and the skew-symmetric matrix built from its strictly lower triangle), is `skew-sym-projection`;
  - its `general_optimizer` is `general-optimization-notation`, because it is
    `general-optimization-with-boundary` with mathematical notation in place of code names;
  - its `manifold_with_tangent_spaceE` is `manifold-with-tangent-space-e`, so that every name is
    lower case.

  Each loads `geometricfigures.sty` and takes `fg` for black, `bg` for white, `muted` for gray and
  `<colour>!<p>!bg` for a tint used as a fill. The light theme renders pixel-identical to the
  original compiled with `xelatex` at 150 dpi. The animated variants of four of them are left out:
  they are multi-page PDFs, and each static figure is the last frame of its animation.

* **Six overview diagrams of the talk "Geometric Machine Learning" (LMU, September 2026) are
  figures of the topic `overview`.** `numerics-triangle`, `two-directions`,
  `solution-vs-structure`, `derived-vs-learned`, `mathematical-landscape` and
  `juliagni-ecosystem` each load `geometricfigures.sty` and take `fg` for black, `bg` for white,
  `black!<p>` as `fg!<p>!bg`, a grey `gray!<p>` as `muted!<p>!bg` and a palette tint
  `<colour>!<p>` as `<colour>!<p>!bg`, so that the light theme renders pixel-identical to the
  original at 150 dpi and the dark theme is new. They compile with `xelatex`, as the originals do,
  and load only `amsmath` and `amsfonts` beside TikZ. Two code changes keep the output unchanged:
  `derived-vs-learned` renames its layer `bg` to `background`, because `bg` is now the theme
  colour, and `numerics-triangle` drops the colours `labET`, `labTS` and `labES`, which only its
  animation used. The animated versions the talk plays are not added: each is a multi-page PDF
  whose last frame is the static figure. `juliagni-ecosystem` shows the main registered JuliaGNI
  packages with their latest versions as of 5 October 2026, newer than the talk's, so its version
  labels are the one place where the light theme differs from the original.
  `scripts/references.toml` has no entry for them.

* **Two finite element exterior calculus figures of the talk "Geometric Machine Learning" (LMU,
  September 2026) are figures of the topic `feec`: `de-rham-commuting-diagram` and
  `feec-nn-swap`.** Each loads `geometricfigures.sty` and takes `fg` for black, a palette tint
  `<colour>!<p>` as `<colour>!<p>!bg` and the grey `gray!55` as `muted!55!bg`, so that the light
  theme renders pixel-identical to the original at 150 dpi and the dark theme is new. They compile
  with `xelatex`, as the originals do, and load only TeX Live packages (`amsmath`, `amssymb`,
  `amsfonts`, `pifont`). `scripts/references.toml` has no entry for them.

* **The versions of two symplectic-autoencoder figures in the paper on symplectic autoencoders
  (arXiv:2312.10004) are figures of the topic `reduced-order-modeling`: `sae-paper-autoencoder` and
  `sae-paper-architecture`.** They compile with `pdflatex` and differ in content from
  `symplectic-autoencoder` and `symplectic-autoencoder-architecture`: the paper labels the inputs
  $z_i$ where those have $x_i$, and its decoder ends in `PSDLayer(2n, 2N)` and `GradientQ(2N, 2N,
  tanh)`, with the encoder and the decoder labelled $\mathcal{P}$ and $\mathcal{R}$, where
  `symplectic-autoencoder-architecture` ends in `PSDLayer(2n, 2M)`, two gradient layers on `2M` and
  `PSDLayer(2M, 2N)`, labelled $\Psi^e$ and $\Psi^d$. They take the theme colours as those two do.
  The paper's third figure is `third-degree-spline` except for the `very thick` lines that figure
  took from GeometricMachineLearning, so it is not added again.

* **`solver` shows the fields of SimpleSolvers' current `NonlinearSolver`.** They are, in the order
  of the struct's definition, `nonlinearproblem::NonlinearProblem` (with its `F` and its `J`, a
  callable or `missing`), `linearproblem::AbstractLinearProblem`, `jacobian::Jacobian`,
  `linearsolver::AbstractLinearSolver`, `linesearch::Linesearch`, `method::NonlinearSolverMethod`,
  `cache::AbstractNonlinearSolverCache` and `config::Options`, each with the bound of its type
  parameter. The `status` field is gone, the cache is no longer a `NewtonSolverCache`, the line
  search is a `Linesearch` rather than a `LinesearchState`, and the `NonlinearProblem` no longer
  holds a `Jacobian`. SimpleSolvers removed its own `docs/src/tikz/solver.tex`, so the figure has
  no original to compare with any more, and its entry in `scripts/references.toml` is gone.

* **28 TikZ figures of a symplectic autoencoder trained on the pendulum are figures of the topic
  `pendulum-autoencoder`.** They accompany the paper on symplectic autoencoders
  (arXiv:2312.10004). Each loads `geometricfigures.sty` and takes `fg` for black and `bg` for
  white, with `black!<p>` as `fg!<p>!bg` and a palette tint `<colour>!<p>` as `<colour>!<p>!bg`,
  so that the light theme renders pixel-identical to the original at 150 dpi and the dark theme is
  new. They compile with `pdflatex` and need no data file: the coordinates generated from trained
  weights are written into the sources. `scripts/references.toml` has no entry for them.

* **The `pendulum-autoencoder` figures are resynced with the paper as of 2026-10-06, and two are
  new.** `action-angle-chart` draws the action–angle atlas in the layout of `angle-atlas`, and
  `latent-invariant` draws why a symplectic decoder preserves the action of every closed latent
  curve. In 19 existing figures the text is set at least at `\footnotesize` at printed size,
  panel and chart names sit below their panels, overlapping and crowded labels are moved (also
  the top labels of `angle-atlas`), and the separatrix is drawn alike in the four area figures. `rotating-cap` now shades the two families in their
  family colours and hatches the enclosed area as its caption says, `atlas-vs-chart` labels the
  hole areas a₀, and `upper-branch` says from which level the curves self-intersect.
  The chart tints of `angle-atlas` and `rotating-cap`, passed through a macro argument, now mix
  with `bg`, so they are dark in the dark theme. The light themes are pixel-identical to the
  paper's sources at 150 dpi.

* **`three-cases` compares three ways of drawing the pendulum's cylinder in one chart.** It is
  new in the topic `pendulum-autoencoder`. Its three panels draw the circles p_θ = const in the
  symplectic round chart of `cylinder-to-poloidal`, which cuts the cylinder off and leaves a hole; in
  a symplectic decoder of the whole plane, which closes the cylinder with a cap, shaded as in
  `rotating-cap`; and in the chart r = e^(−p_θ), which holds the whole cylinder but is not
  symplectic. It is analytic: no trained weights or training data enter it. The light theme is
  pixel-identical to the paper's source at 150 dpi.

* **The `pendulum-autoencoder` figures are resynced with the paper as of 2026-10-12: one colour
  per object across the topic.** The lobe K is gold (`lobe`, `#FFD700`, filled at 50 %) wherever
  it is drawn: in `banana-layout` and `banana-any-chart` it is the whole region inside the inner
  separatrix loop, and `cylinder-to-poloidal`, `two-charts`, `pinched-pair`, `obstruction-cases`,
  `upper-branch` and `atlas-vs-chart` fill it gold instead of grey, hatched or orange. The stable equilibrium is a blue
  dot and the unstable one a red dot in `pendulum-phase-portrait` (whose `libration` label moves up
  off the dot), `banana-layout` and `banana-any-chart`; bounce points are `fg` dots in those two
  and in `magnetic-well`. The exact action J(H) is `fg` in `branch-invariants`,
  `threshold-actions-paper` and `threshold-actions-sep` (red stays for the separatrix), the H = 1
  line of `branch-invariants` is grey, and the ε* contours of `threshold-map` are greys, darker for
  larger ε*, instead of purple. `threshold-map` no longer marks the two
  training grids, so the topic introduction no longer lists it among the figures drawn from the
  training set. The orbit R of `action-angle-chart` and its label are in the rotating orange.
  `separatrix-limit-below` labels ℓ±, L, R± and the unstable equilibria P (red dots), and
  `separatrix-limit-above` labels ℓ±. The explanatory sentences inside `two-charts`,
  `upper-branch`, `pinched-pair`, `obstruction-cases`, `atlas-vs-chart`, `cylinder-to-poloidal`
  and `pendulum-solution-manifold` are gone (panels keep their letters, and the captions say what
  they show), `branch-invariants` names its curves in a legend, and the encoded curves and the
  saddle in the latent plane are γ̄± and P̄, distinct from ℓ± and P on the solution manifold.
  Two dark-theme fixes
  that leave the light theme unchanged: the legend of `branch-invariants` is filled with `bg`
  (pgfplots fills it white), and the four area figures (`librating-area`, `rotating-area`,
  `separatrix-limit-below`, `separatrix-limit-above`) draw their axis lines in `fg`, because
  `fill between` puts the axes on a layer that does not inherit the theme colour, so they were
  black on the dark background. The light themes of all 24 resynced figures are pixel-identical
  to the paper's sources at 150 dpi, and `scripts/check-dark.jl` counts 0 dark pixels in each.
  `cylinder-to-poloidal` labels the part of the paraboloid above the cut "p_θ > c" instead of
  "top, not in M": that part belongs to M. The caption of `branch-invariants` speaks of the signed
  area enclosed by each encoded level set instead of a "latent invariant".

* **The new figure `round-chart-to-target` draws a symplectic decoder of the whole plane that is exact on
  the circles p_θ = s above a level s₁.** Below s₁ it leaves the solution manifold and closes the
  cylinder from below onto a cap that ends at q = 0 (grey, `fg!12!bg`); panel (b) is its latent
  chart. It is analytic. Its light theme is pixel-identical to the paper's source at 150 dpi, and
  `scripts/check-dark.jl` counts 0 dark pixels.

* **`cylinder-to-poloidal`, `rotating-cap`, `angle-atlas` and `action-angle-chart` are resynced with the paper as of 2026-10-13.**
  `cylinder-to-poloidal` names the cut c instead of its value 2.6 and draws the axis and the radii
  of the circles p_θ = ±c: √(2a) on the cylinder (a), √(2(a − c)) and √(2(a + c)) on the
  paraboloid (b), with dotted lines that carry the heights ±c from (a) to (b). `rotating-cap`
  names the two charts χ⁰₋ and χ⁰₊ instead of φ₋ and φ₊, and writes its two sets as
  {x ∈ M : p_θ(x) < 0} and {x ∈ M : p_θ(x) > 0}. In `angle-atlas`, `action-angle-chart` and
  `rotating-cap` the librating and rotating orbits are labelled ι∘c_L and ι∘c_R instead of C and R;
  the ι∘c_R labels have a `bg` backing where they cross curves or hatching. The caption of
  `round-chart-to-target` compares its cap with the apex of the paraboloid of `cylinder-to-poloidal` instead of with "the dome".
  The light themes are pixel-identical to the paper's sources at 150 dpi, and
  `scripts/check-dark.jl` counts 0 dark pixels in each.

* **Three new figures compare the angle chart, the round chart and a trained reduced model.**
  `angle-vs-round-chart` draws the separatrix branches ℓ±, the librating region L, the rotating
  families R± and librating and rotating orbits on the solution manifold, in the angle chart and in
  the round chart, where ℓ± become the loops γ±, L the crescent U, R₋ the outside of γ₋ and R₊ a
  ring in the lobe K. `round-chart-reduced` sets the round chart beside the reduced model of a
  symplectic autoencoder trained by vector-field learning, and `three-charts` combines the two:
  the angle chart, the round chart and the reduced model in one row below the solution manifold.
  The reduced-model panels are generated from that trained network, so the topic introduction
  lists them among the figures to regenerate after a re-training. `separatrix-limit-below` shades
  L blue (`lib!12`), as these figures and `cylinder-to-poloidal` do, instead of red. The light
  themes of the four figures are pixel-identical to the paper's sources at 150 dpi, and
  `scripts/check-dark.jl` counts 0 dark pixels in each.

* **`atlas-vs-chart`, `two-charts`, `upper-branch` and `pinched-pair` are resynced with the paper
  as of 2026-10-20: the encoder's images carry a check, because a bar now means closure.** The
  encoded separatrix branches, the encoded saddle and the encoded librating region are γ̌±, P̌ and
  Ǔ instead of γ̄±, P̄ and Ū in `atlas-vs-chart`, `two-charts` and `upper-branch`. The planar
  region of `pinched-pair` is Ω instead of U; it is labelled in both panels, the right disc of the
  side-by-side layout is grey (`fg!4!bg`) instead of blue, and the area identities below the
  panels are gone. The seam of `two-charts` is labelled {x ∈ M : θ(x) = 0} instead of θ = 0. The
  table of `atlas-vs-chart` lists the column of panel (a) before that of panel (b). `upper-branch`
  draws the boundary of the encoded lobe as the separatrix image on top of the rotating level sets
  in both panels, and its legend heads the areas A₊ instead of A. The light themes are
  pixel-identical to the paper's sources at 150 dpi, and `scripts/check-dark.jl` counts 0 dark
  pixels in each.

* **The `pendulum-autoencoder` figures are resynced with the paper as of 2026-10-23, and
  its six missing figures are added.** New: `levels-cases`, the three levels of chart learning (a
  diffeomorphism onto all of ℝⁿ, one chart onto an open subset, an atlas) without and with
  symplecticity, with the four cases placed on them, a cap from level (2) to level (1) and a
  cut-off from level (3) to level (2) with symplecticity; `non-symplectic-chart`, the chart
  r = e^(−p_θ) onto the punctured plane in the three steps of `cylinder-to-poloidal`, with its rotating
  level solid on both sides of the zero section, a curve on the surface of revolution faded only where
  the surface turns away from the viewer, and the surface filled as the union of its circles
  (as of 2026-11-03); `capped-chart`,
  the cylinder with a point added at p_θ = ∞ and its chart onto a disk, laid out as the round chart;
  `one-point-compactification`, the plane and the sphere by stereographic projection;
  `cap-contraction`, why the disk inside a closed latent curve decodes onto a cap; and
  `latent-homotopy`, the contraction of a closed latent curve on the parameter annulus, in the latent
  plane and in ℝ⁴. All six are analytic or schematic. Resynced: the panel letters are bold in every
  figure of the topic, and `three-charts` letters its panels (a)–(c) instead of (i)–(iii). The
  separatrix is solid in `pendulum-phase-portrait`, `librating-area` and `rotating-area`, and
  `rotating-area` dashes the orbit with p_θ > 0 instead of the one with p_θ < 0. Orbits with
  p_θ > 0 are drawn in `up`, the rotating orange, dashed, in `action-angle-chart`, `angle-atlas`,
  `rotating-cap` and `round-chart-to-target`; `angle-atlas` labels its orbits by their energies H = −0.7 and H = 2 and
  shades its charts teal and slate. `three-cases` orders its panels as the paper does: (a) the chart
  r = e^(−p_θ), (b) the round chart, (c) a symplectic decoder of the whole plane.
  `cylinder-to-poloidal` draws a p_θ scale with 0 and a beside panel (a) instead of labelling
  the radii √(2a). `separatrix-limit-above` shades the band between the branches as the lobe K
  (`lobe!50!bg`) and draws a rotating level above it; `obstruction-cases` labels K; `three-charts`
  draws the stand-in for R₊ in the lobe in green (`net`), labelled "level in K"; `banana-any-chart`
  tints its region green (`net!10!bg`); `branch-invariants` labels the area 16. `threshold-map` is
  regenerated: its contours now end on the axis. Captions say that a decoder "parametrizes" a set
  instead of being "exact" on it. `banana-any-chart` and `three-charts` now define the colour `net`,
  which their sources used without defining it. The light themes of the 24 figures are
  pixel-identical to the paper's sources at 150 dpi, and `scripts/check-dark.jl` counts 0 dark pixels in each.

* **`morse-saddle`, `morse-loops` and `morse-figure-eight` add the Morse lemma at a saddle to
  `pendulum-autoencoder`, and `pinched-pair` keeps only its nested panel.** `morse-saddle` is the
  graph of y₁² − y₂², the hyperbolic paraboloid, with the horizontal plane at the saddle's height,
  which cuts it in the two lines y₂ = ±y₁ crossing transversally at P; the levels just below and
  above are drawn in blue and orange, on the graph and dashed in the plane. It is panel (a) of a
  figure whose panels (b) and (c) are `morse-loops`: the level set near P as the preimage of the two
  lines under the Morse chart, inside its neighborhood N_P, with its four half-branches labelled B₁,
  …, B₄ counterclockwise, and the half-branches joined, adjacent ones in pairs, into two nested loops
  with the crescent U and the lobe K. The side-by-side case, which the pendulum's layout excludes,
  is `morse-figure-eight`: (a) the same half-branches joined into a figure-eight, (b) its two disks
  each enclosing 8, drawn with a corner at P. That panel replaces panel (a) of `pinched-pair`, which
  now shows only the nested case, without a panel letter, drawn with the same corner at P
  instead of two tangent circles. All three new figures are analytic or
  schematic. The light themes of `morse-loops`, `morse-figure-eight` and `pinched-pair` are
  pixel-identical to the paper's sources at 150 dpi; that of `morse-saddle` is identical up to a
  difference of one 8-bit level in the shading of the surface, whose grey colormap is `fg!20!bg` to
  `fg!4!bg` instead of RGB 205 to 245. `scripts/check-dark.jl` counts 0 dark pixels in each.

* **`encoded-curves` and `two-charts-reduced` complete `pendulum-autoencoder`.** `encoded-curves` is
  the encoder panel of `two-charts`: a librating orbit, the separatrix images, which meet at the
  image of the unstable equilibrium, and a rotating orbit under the encoder of the network trained
  on reconstruction, with the lobe between the separatrix images. `two-charts-reduced` sets the
  cylinder and its angular chart beside the reduced model of the network trained by vector-field
  learning: the separatrix of the reduced model, traced as the two homoclinic orbits of its saddle,
  the lobe with a magnified window, and the reduced orbits of the encoded states at H = 0 and H = 1.4.
  Both draw measurements on trained weights in a generated block, and the topic introduction lists
  them. They are the last figures of the paper's companion note that were not in the topic; the
  note no longer draws them itself.

* **A topic page can open with a tracked introduction.** `docs/make.jl` writes
  `docs/topic-intros/<topic>.md`, where it exists, between the page's heading and its figures; the
  file is outside `docs/src/`, so Documenter does not publish it as a page of its own. The
  introduction of `pendulum-autoencoder` names the paper (arXiv:2312.10004), and an info box lists
  the figures that draw trained weights or the training set, which must be regenerated from the
  re-trained network and resynced after a re-training.
