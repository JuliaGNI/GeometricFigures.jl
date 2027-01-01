# GeometricFigures

The TikZ figures of the JuliaGNI packages, compiled in a light and a dark theme. Each figure is
published as PDF, as SVG, and as a transparent PNG at 150, 300 and 600 dpi. The pages under
*Figures* show every figure in both themes, with the links to its files.

## Using a figure in a manual

Link the two SVGs of a figure on two lines, and load the theme switch `figures.css` as a remote
asset, so that the reader sees the one that matches the Documenter theme:

```julia
makedocs(;
    format = Documenter.HTML(;
        assets = [asset("https://juliagni.github.io/GeometricFigures.jl/figures.css"; islocal = false)]),
    ...)
```

```markdown
![The dogleg path.](https://juliagni.github.io/GeometricFigures.jl/figures/solvers/dogleg-tikz/dogleg-tikz_light.svg)
![The dogleg path.](https://juliagni.github.io/GeometricFigures.jl/figures/solvers/dogleg-tikz/dogleg-tikz_dark.svg)
```

[`figure_url`](@ref) returns each address. The addresses are not versioned, and the name of a
figure does not change once it is published.

## Adding a figure

A figure is one source, `src/<topic>/<name>/<name>.tex`, with its raster inputs beside it, and one
entry in `src/figures.toml`. A raster input that a Julia script generates is not committed: the
script is `<name>.jl` beside the source, and the build runs it before LaTeX. The source loads
`geometricfigures.sty`, which defines the theme colours `fg`, `bg` and `muted` and the shared
palette. The build compiles each source twice, the
second time with `\def\darkmode{}` prepended, so a source takes every colour that depends on the
theme from the package and never writes `white` or `black`. In the dark theme `bg` is `#1F2424`,
the page background of Documenter's `documenter-dark` theme, so that a mask or a tint mixed with
`bg` matches the page the figure is shown on.

A topic page lists its figures under the heading `# <topic>`. Where `docs/topic-intros/<topic>.md`
exists, the page shows its text between the heading and the figures, for what holds for all of
them, such as where they come from and when they must be regenerated.

## Animations

Pre-rendered theme-adaptive animations and README figures live under
`docs/src/animations/<topic>/` and are published verbatim on the site at
`https://juliagni.github.io/GeometricFigures.jl/animations/<topic>/`:

- `integrators/kepler_{dark,light}.webp` — eccentric Kepler orbit comparing `Gauss(2)` and `RK4()`
  (`GeometricIntegrators.jl/scripts/readme_animations.jl`)
- `integrators/guiding_center_{dark,light}.webp` — tokamak guiding-centre banana orbit comparing
  `VPRKpSymmetric(Gauss(2))` and `RK4()` (`GeometricIntegrators.jl/scripts/readme_animations.jl`)
- `sindy/duffing_sindy_{dark,light}.webp` — noisy double-well Duffing discovery comparing
  `HamiltonianSINDy` and classical `SINDy` (`SparseIdentification.jl/scripts/readme_animations.jl`)
- `solvers/nonlinear_solvers_{dark,light}.webp` — Rosenbrock stationarity solve comparing `Newton`
  with `DogLeg` and `Backtracking` (`GeometricSolvers.jl/scripts/readme_animations.jl`)
- `splines/bspline_galerkin_{dark,light}.png` — cubic Dirichlet B-spline basis, Galerkin solution,
  and $O(h^{p+1})$ convergence (`SimpleSplines.jl/scripts/readme_figures.jl`)
- `poisson/poisson_solvers_{dark,light}.png` — 2D Periodic×Dirichlet B-spline Poisson potential and
  1D backend convergence (`PoissonSolvers.jl/scripts/readme_figures.jl`)
- `euler_lagrange/double_pendulum_{dark,light}.webp` — symbolically compiled double pendulum
  comparing `Gauss(2)` and `RK4()` (`EulerLagrange.jl/scripts/readme_animations.jl`)
- `optimizers/stiefel_optimization_{dark,light}.webp` — Riemannian `BFGS` versus `GradientMethod`
  on $\mathrm{St}(3, 2)$ (`GeometricOptimizers.jl/scripts/readme_animations.jl`)
- `reduced_basis/symplectic_psd_{dark,light}.webp` — symplectic `CotangentLiftSVD` versus `PODSVD`
  on a 1D nonlinear Klein–Gordon wave (`ReducedBasisMethods.jl/scripts/readme_animations.jl`)
- `stochastic/stochastic_kubo_{dark,light}.webp` — stochastic Kubo oscillator on a shared
  `GridProcess` comparing `StochasticGLRK(1)`, `StochasticStoermerVerlet`, and `BurrageE1`
  (`StochasticIntegrators.jl/scripts/readme_animations.jl`)
- `hnn/hnn_pendulum_{dark,light}.webp` — `StandardHamiltonianArchitecture` (`HNNLoss`) versus an
  unconstrained MLP on noisy pendulum data
  (`HamiltonianNeuralNetworks.jl/scripts/readme_animations.jl`)
- `lnn/lnn_pendulum_{dark,light}.webp` — `LagrangianNeuralNetwork` (`LNNLoss`) with
  `DiscreteLagrangian` variational rollout
  (`LagrangianNeuralNetworks.jl/scripts/readme_animations.jl`)
- `gml/sympnet_pendulum_{dark,light}.webp` — `GSympNet` versus an unconstrained residual MLP on
  out-of-distribution pendulum rollout (`GeometricMachineLearning.jl/scripts/readme_animations.jl`)

## Reference

```@docs
GeometricFigures
figure_url
GeometricFigures.build
GeometricFigures.figures
```
