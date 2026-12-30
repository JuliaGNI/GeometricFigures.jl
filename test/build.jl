using GeometricFigures
using GeometricFigures: Figure, FINGERPRINT_FILE, SOURCE_DIR, build_figures, compile,
                        figure_fingerprint, figure_outputs, fingerprint_path, prune_cache,
                        uncached_figures
using Test

@testset "build names a tool that is not on the PATH" begin
    f = first(GeometricFigures.figures())
    mktempdir() do dir
        withenv("PATH" => dir) do
            @test_throws "`$(f.engine)` is not on the PATH" GeometricFigures.build(
                dir; names = [f.name])
        end
    end
end

# A figure `name` in a temporary directory, with the source `script` as its `<name>.jl` (none
# where `script` is `nothing`), the `file => text` pairs of `files` beside it, and an engine in
# place of TeX: a shell script (a batch file on Windows) that succeeds only where the file `marker`
# is in its working directory. Calls `test(f, workdir)`.
function with_fixture(test, name, script, files = ())
    mktempdir() do root
        dir = joinpath(root, "topic", name)
        mkpath(dir)
        write(joinpath(dir, name * ".tex"), "")
        script === nothing || write(joinpath(dir, name * ".jl"), script)
        for (file, text) in files
            write(joinpath(dir, file), text)
        end
        if Sys.iswindows()
            engine = joinpath(root, "engine.bat")
            write(engine, "@if exist marker (exit /b 0) else (exit /b 1)\r\n")
        else
            engine = joinpath(root, "engine")
            write(engine, "#!/bin/sh\ntest -f marker\n")
        end
        chmod(engine, 0o755)
        f = Figure(name, relpath(joinpath(root, "topic"), SOURCE_DIR), "", engine)
        mktempdir(workdir -> test(f, workdir))
    end
end

@testset "build runs a figure's script in the build copy before TeX" begin
    with_fixture("marker-figure", "write(\"marker\", \"\")\n") do f, workdir
        @test compile(f, "light", workdir) == joinpath(workdir, "marker-figure_light.pdf")
        @test isfile(joinpath(workdir, "marker"))
        @test !isfile(joinpath(GeometricFigures.source_dir(f), "marker"))
    end
end

@testset "build runs a figure's script in a new module" begin
    # The first script defines a global. Neither `Main` nor the package holds it after the
    # build, and the second script writes the marker only where it does not see it.
    defines = "leaked_by_a_script = 1\nwrite(\"marker\", \"\")\n"
    checks = "isdefined(@__MODULE__, :leaked_by_a_script) || write(\"marker\", \"\")\n"
    with_fixture("module-figure", defines) do f, workdir
        compile(f, "dark", workdir)
        @test isfile(joinpath(workdir, "marker"))
    end
    @test !isdefined(Main, :leaked_by_a_script)
    @test !isdefined(GeometricFigures, :leaked_by_a_script)
    with_fixture("second-figure", checks) do f, workdir
        @test compile(f, "dark", workdir) == joinpath(workdir, "second-figure_dark.pdf")
    end
end

@testset "a figure's script can include a file beside it" begin
    # The helper includes a second helper, which defines a global in the script's module.
    with_fixture("helped-figure",
        "include(\"helper.jl\")\nisdefined(@__MODULE__, :defined_by_a_helper) && " *
        "write(\"marker\", \"\")\n",
        ["helper.jl" => "include(\"inner.jl\")\n",
            "inner.jl" => "defined_by_a_helper = 1\n"]) do f, workdir
        @test compile(f, "light", workdir) == joinpath(workdir, "helped-figure_light.pdf")
    end
    @test !isdefined(Main, :defined_by_a_helper)
    @test !isdefined(GeometricFigures, :defined_by_a_helper)
    # The two-argument form applies its function to each expression of the helper.
    with_fixture(
        "mapped-figure", "include(_ -> :(write(\"marker\", \"\")), \"helper.jl\")\n",
        ["helper.jl" => "nothing\n"]) do f, workdir
        @test compile(f, "light", workdir) == joinpath(workdir, "mapped-figure_light.pdf")
    end
end

@testset "a figure's script can eval in its own module" begin
    with_fixture("eval-figure",
        "eval(:(defined_by_eval = 1))\n@eval write(\"marker\", \"\")\n") do f, workdir
        @test compile(f, "light", workdir) == joinpath(workdir, "eval-figure_light.pdf")
    end
    @test !isdefined(Main, :defined_by_eval)
    @test !isdefined(GeometricFigures, :defined_by_eval)
end

@testset "build runs no Julia for a figure without a script" begin
    with_fixture("plain-figure", nothing) do f, workdir
        @test_throws "the figure plain-figure (light) does not compile" compile(
            f, "light", workdir)
    end
end

@testset "a script that throws makes build throw, naming the figure" begin
    with_fixture("throwing-figure", "error(\"no raster\")\n") do f, workdir
        @test_throws r"throwing-figure.*no raster"s compile(f, "light", workdir)
    end
    with_fixture("loading-figure", "using NoSuchPackageForGeometricFigures\n") do f, workdir
        @test_throws r"loading-figure.*NoSuchPackageForGeometricFigures"s compile(
            f, "light", workdir)
    end
end

@testset "an interrupt in a script stays an interrupt" begin
    with_fixture("interrupted-figure", "throw(InterruptException())\n") do f, workdir
        @test_throws InterruptException compile(f, "light", workdir)
    end
    # Each `include` adds a `LoadError` around it.
    with_fixture("nested-interrupt", "include(\"helper.jl\")\n",
        ["helper.jl" => "include(\"inner.jl\")\n",
            "inner.jl" => "throw(InterruptException())\n"]) do f, workdir
        @test_throws InterruptException compile(f, "light", workdir)
    end
end

# Make fake `engine` and `pdftocairo` executables in `bin` that create stub PDF, SVG and PNG
# outputs and record every invocation to `calls_log`. Return `(engine, pdftocairo)` where
# `pdftocairo` is the bare command name to resolve via `PATH` (`pdftocairo.bat` on Windows,
# because `Sys.which` only appends `.exe` and `.com`).
function make_fake_tools(bin::AbstractString, calls_log::AbstractString)
    mkpath(bin)
    if Sys.iswindows()
        engine = joinpath(bin, "fake-engine.bat")
        write(engine,
            "@echo off\r\n" *
            ">>\"$(calls_log)\" echo engine\r\n" *
            ":loop\r\n" *
            "if \"%~1\"==\"\" exit /b 1\r\n" *
            "if \"%~1\"==\"-jobname\" (\r\n" *
            "  >\"%~2.pdf\" echo %~2\r\n" *
            "  exit /b 0\r\n" *
            ")\r\n" *
            "shift\r\n" *
            "goto loop\r\n")
        pdftocairo_name = "pdftocairo.bat"
        pdftocairo = joinpath(bin, pdftocairo_name)
        write(pdftocairo,
            "@echo off\r\n" *
            ">>\"$(calls_log)\" echo pdftocairo\r\n" *
            "if \"%~1\"==\"-svg\" (>\"%~3\" echo svg) else (>\"%~7.png\" echo png)\r\n")
    else
        engine = joinpath(bin, "fake-engine")
        write(engine,
            "#!/bin/sh\n" *
            "printf 'engine\\n' >> '$(calls_log)'\n" *
            "job=\"\${4#-jobname=}\"\n" *
            "printf '%s\\n' \"\$job\" > \"\${job}.pdf\"\n")
        pdftocairo_name = "pdftocairo"
        pdftocairo = joinpath(bin, pdftocairo_name)
        write(pdftocairo,
            "#!/bin/sh\n" *
            "printf 'pdftocairo\\n' >> '$(calls_log)'\n" *
            "if [ \"\$1\" = \"-svg\" ]; then\n" *
            "  printf 'svg\\n' > \"\$3\"\n" *
            "else\n" *
            "  printf 'png\\n' > \"\${7}.png\"\n" *
            "fi\n")
    end
    chmod(engine, 0o755)
    chmod(pdftocairo, 0o755)
    return engine, pdftocairo_name
end

function make_figure_dir(root::AbstractString, topic::AbstractString, name::AbstractString,
        engine::AbstractString; tex = "v1\n", script = nothing)
    dir = joinpath(root, topic, name)
    mkpath(dir)
    write(joinpath(dir, name * ".tex"), tex)
    script === nothing || write(joinpath(dir, name * ".jl"), script)
    return Figure(name, topic, "caption", engine)
end

function read_calls(calls_log::AbstractString)
    isfile(calls_log) ? filter(!isempty, readlines(calls_log)) : String[]
end

@testset "build rejects identical cache and outdir" begin
    f = first(GeometricFigures.figures())
    mktempdir() do dir
        @test_throws r"^ArgumentError: `cache` and `outdir` must be distinct directories$" GeometricFigures.build(
            dir; names = [f.name], cache = dir)
        @test_throws r"^ArgumentError: `cache` and `outdir` must be distinct directories$" GeometricFigures.build(
            dir; names = [f.name], cache = dir * "/")
    end
end

@testset "build accepts empty names iterable" begin
    mktempdir() do dir
        withenv("PATH" => dir) do
            @test GeometricFigures.build(dir; names = ()) == dir
        end
    end
end

@testset "figure_fingerprint tracks inputs and ignores caption and unrelated script_toolchain" begin
    mktempdir() do root
        plain = make_figure_dir(root, "topic", "plain", "xelatex")
        scripted = make_figure_dir(root, "topic", "scripted", "xelatex";
            script = "x = 1\n")

        fp0 = figure_fingerprint(plain; toolchain = "tex-1", script_toolchain = "jl-1",
            source_root = root)
        @test length(fp0) == 64
        # Caption does not affect compiled bytes.
        renamed_caption = Figure(plain.name, plain.topic, "different caption", plain.engine)
        @test figure_fingerprint(renamed_caption; toolchain = "tex-1",
            script_toolchain = "jl-1", source_root = root) == fp0
        # script_toolchain does not affect a figure without a script.
        @test figure_fingerprint(plain; toolchain = "tex-1",
            script_toolchain = "jl-2", source_root = root) == fp0
        # Engine and toolchain changes invalidate.
        other_engine = Figure(plain.name, plain.topic, plain.caption, "pdflatex")
        @test figure_fingerprint(other_engine; toolchain = "tex-1",
            script_toolchain = "jl-1", source_root = root) != fp0
        @test figure_fingerprint(plain; toolchain = "tex-2",
            script_toolchain = "jl-1", source_root = root) != fp0
        # Source file edits and added helper files invalidate.
        write(joinpath(root, "topic", "plain", "plain.tex"), "v2\n")
        fp_tex = figure_fingerprint(plain; toolchain = "tex-1", script_toolchain = "jl-1",
            source_root = root)
        @test fp_tex != fp0
        write(joinpath(root, "topic", "plain", "helper.tex"), "extra\n")
        @test figure_fingerprint(plain; toolchain = "tex-1",
            script_toolchain = "jl-1", source_root = root) != fp_tex

        # Scripted figure responds to both script_toolchain and script content.
        fps0 = figure_fingerprint(scripted; toolchain = "tex-1", script_toolchain = "jl-1",
            source_root = root)
        @test figure_fingerprint(scripted; toolchain = "tex-1",
            script_toolchain = "jl-2", source_root = root) != fps0
        write(joinpath(root, "topic", "scripted", "scripted.jl"), "x = 2\n")
        @test figure_fingerprint(scripted; toolchain = "tex-1",
            script_toolchain = "jl-1", source_root = root) != fps0
    end
end

@testset "build caches compiled figures and restores without tools on PATH" begin
    mktempdir() do root
        bin = joinpath(root, "bin")
        empty_bin = joinpath(root, "empty-bin")
        mkpath(empty_bin)
        calls_log = joinpath(root, "calls.log")
        engine, pdftocairo = make_fake_tools(bin, calls_log)
        f = make_figure_dir(root, "topic", "cached-fig", engine)
        cache = joinpath(root, "cache")
        out1 = joinpath(root, "out1")
        out2 = joinpath(root, "out2")

        withenv("PATH" => bin) do
            build_figures(out1, [f]; cache, toolchain = "tex-1", source_root = root,
                pdftocairo)
        end
        # 2 themes * (2 engine passes + 1 svg + 3 pngs) = 4 engine + 8 pdftocairo calls.
        calls1 = read_calls(calls_log)
        @test count(==("engine"), calls1) == 4
        @test count(==("pdftocairo"), calls1) == 8
        for rel in figure_outputs(f)
            @test isfile(joinpath(out1, rel))
            @test isfile(joinpath(cache, rel))
        end
        @test isfile(fingerprint_path(cache, f))
        @test !isfile(joinpath(out1, f.topic, f.name, FINGERPRINT_FILE))
        @test isempty(uncached_figures([f], cache; toolchain = "tex-1", source_root = root))

        # Warm restore into a fresh directory requires neither engine nor pdftocairo on PATH.
        rm(calls_log; force = true)
        withenv("PATH" => empty_bin) do
            build_figures(out2, [f]; cache, toolchain = "tex-1", source_root = root,
                pdftocairo)
        end
        @test isempty(read_calls(calls_log))
        for rel in figure_outputs(f)
            @test read(joinpath(out2, rel)) == read(joinpath(out1, rel))
        end
        @test !isfile(joinpath(out2, f.topic, f.name, FINGERPRINT_FILE))
    end
end

@testset "build recompiles on input, toolchain or cache corruption" begin
    mktempdir() do root
        bin = joinpath(root, "bin")
        calls_log = joinpath(root, "calls.log")
        engine, pdftocairo = make_fake_tools(bin, calls_log)
        f = make_figure_dir(root, "topic", "rebuilt-fig", engine)
        cache = joinpath(root, "cache")
        out = joinpath(root, "out")

        withenv("PATH" => bin) do
            build_figures(out, [f]; cache, toolchain = "tex-1", source_root = root,
                pdftocairo)
        end

        # Source edit triggers recompile.
        rm(calls_log; force = true)
        write(joinpath(root, "topic", "rebuilt-fig", "rebuilt-fig.tex"), "updated\n")
        @test uncached_figures([f], cache; toolchain = "tex-1", source_root = root) == [f]
        withenv("PATH" => bin) do
            build_figures(out, [f]; cache, toolchain = "tex-1", source_root = root,
                pdftocairo)
        end
        @test count(==("engine"), read_calls(calls_log)) == 4

        # Toolchain update triggers recompile.
        rm(calls_log; force = true)
        @test uncached_figures([f], cache; toolchain = "tex-2", source_root = root) == [f]
        withenv("PATH" => bin) do
            build_figures(out, [f]; cache, toolchain = "tex-2", source_root = root,
                pdftocairo)
        end
        @test count(==("engine"), read_calls(calls_log)) == 4

        # Missing cached output file triggers recompile.
        rm(calls_log; force = true)
        rm(joinpath(cache, last(figure_outputs(f))))
        @test uncached_figures([f], cache; toolchain = "tex-2", source_root = root) == [f]
        withenv("PATH" => bin) do
            build_figures(out, [f]; cache, toolchain = "tex-2", source_root = root,
                pdftocairo)
        end
        @test count(==("engine"), read_calls(calls_log)) == 4
        @test isfile(joinpath(cache, last(figure_outputs(f))))

        # Corrupt fingerprint triggers recompile.
        rm(calls_log; force = true)
        write(fingerprint_path(cache, f), "deadbeef\n")
        @test uncached_figures([f], cache; toolchain = "tex-2", source_root = root) == [f]
        withenv("PATH" => bin) do
            build_figures(out, [f]; cache, toolchain = "tex-2", source_root = root,
                pdftocairo)
        end
        @test count(==("engine"), read_calls(calls_log)) == 4
    end
end

@testset "build compiles only uncached figures in a mixed batch" begin
    mktempdir() do root
        bin = joinpath(root, "bin")
        calls_log = joinpath(root, "calls.log")
        engine, pdftocairo = make_fake_tools(bin, calls_log)
        fig_a = make_figure_dir(root, "topic", "fig-a", engine)
        fig_b = make_figure_dir(root, "topic", "fig-b", engine)
        cache = joinpath(root, "cache")
        out1 = joinpath(root, "out1")
        out2 = joinpath(root, "out2")

        withenv("PATH" => bin) do
            build_figures(out1, [fig_a]; cache, toolchain = "tex-1", source_root = root,
                pdftocairo)
        end
        rm(calls_log; force = true)
        @test uncached_figures([fig_a, fig_b], cache; toolchain = "tex-1",
            source_root = root) == [fig_b]
        withenv("PATH" => bin) do
            build_figures(out2, [fig_a, fig_b]; cache, toolchain = "tex-1",
                source_root = root, pdftocairo)
        end
        calls = read_calls(calls_log)
        @test count(==("engine"), calls) == 4
        @test count(==("pdftocairo"), calls) == 8
        for f in (fig_a, fig_b), rel in figure_outputs(f)

            @test isfile(joinpath(out2, rel))
        end
    end
end

@testset "prune_cache removes stale entries and preserves selected figures" begin
    mktempdir() do root
        bin = joinpath(root, "bin")
        calls_log = joinpath(root, "calls.log")
        engine, pdftocairo = make_fake_tools(bin, calls_log)
        keep = make_figure_dir(root, "topic", "keep-fig", engine)
        stale = make_figure_dir(root, "topic", "stale-fig", engine)
        other = make_figure_dir(root, "other-topic", "other-fig", engine)
        cache = joinpath(root, "cache")
        out = joinpath(root, "out")

        withenv("PATH" => bin) do
            build_figures(out, [keep, stale, other]; cache, toolchain = "tex-1",
                source_root = root, pdftocairo)
        end
        write(joinpath(cache, "stray.txt"), "stray")

        prune_cache(cache, [keep])
        @test isempty(uncached_figures([keep], cache; toolchain = "tex-1",
            source_root = root))
        @test !ispath(joinpath(cache, stale.topic, stale.name))
        @test !ispath(joinpath(cache, other.topic))
        @test !ispath(joinpath(cache, "stray.txt"))
    end
end
