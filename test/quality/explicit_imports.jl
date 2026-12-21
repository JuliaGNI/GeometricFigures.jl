# ExplicitImports.jl hygiene checks. See https://github.com/JuliaTesting/ExplicitImports.jl.

using ExplicitImports
using GeometricFigures

# Qualified accesses to non-public Core/Base bindings used to evaluate figure scripts in an
# anonymous module.
const NON_PUBLIC_QUALIFIED = (
    :eval,    # Core
    :include # Base
)

test_explicit_imports(GeometricFigures;
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED))
