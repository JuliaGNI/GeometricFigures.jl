"""
    source_date_epoch(dir) -> Int

The commit time of the last change under `dir`, in seconds since the epoch; 0 where `git` is
missing, where `dir` is in no repository, or where nothing under `dir` is committed.

Throws an error in a shallow clone, where `git log` gives the time of the shallow boundary
rather than of the last change, and on any other failure of `git`.
"""
function source_date_epoch(dir::AbstractString)
    git = Sys.which("git")
    git === nothing && return 0
    function rungit(args...)
        out, err = IOBuffer(), IOBuffer()
        cmd = addenv(Cmd(`$(git) $(args)`; dir, ignorestatus = true), "LC_ALL" => "C")
        p = run(pipeline(cmd; stdout = out, stderr = err))
        return p.exitcode, strip(String(take!(out))), strip(String(take!(err)))
    end
    failed(args, code, err) = error("`git $(join(args, ' '))` failed in $(dir) " *
                                    "with exit code $(code):\n$(err)")
    args = ("rev-parse", "--is-shallow-repository")
    code, shallow, err = rungit(args...)
    code != 0 && startswith(err, "fatal: not a git repository (or any") && return 0
    code != 0 && failed(args, code, err)
    shallow == "true" &&
        error("$(dir) is in a shallow clone, where the time of its last change is unknown; " *
              "run `git fetch --unshallow` first")
    # Exit code 1 with no output: the repository has no commit yet.
    args = ("rev-parse", "--verify", "-q", "HEAD")
    code, _, err = rungit(args...)
    code == 1 && isempty(err) && return 0
    code != 0 && failed(args, code, err)
    args = ("log", "-1", "--format=%ct", "--", ".")
    code, time, err = rungit(args...)
    code != 0 && failed(args, code, err)
    return isempty(time) ? 0 : parse(Int, time)
end

"""
    compile(f::Figure, theme, workdir) -> String

Compile the source of `f` in `theme` in `workdir`, an empty directory, and return the path of the
PDF. The engine runs twice, in a copy of the source's own directory, so that `\\includegraphics`
takes a name relative to the source. The copy keeps the absolute path of the work directory out of
the PDF: both engines hash the path of their output into its `/ID`. The dark theme has
`\\def\\darkmode{}` prepended. Throws an error that names the figure and quotes the last 20 lines
of the log when a run fails.

Where the source's directory holds a script `<name>.jl`, that script runs first, in a new
anonymous module, with `workdir` as the working directory: it writes the figure's raster inputs
there, and it can `include` a file beside it and `eval` in its module. A script that throws, as on
a `using` of a package that the active environment lacks, makes `compile` throw an error that names
the figure and quotes the script's error; an `InterruptException` stays an `InterruptException`,
also from a file that the script includes.
"""
function compile(f::Figure, theme::AbstractString, workdir::AbstractString;
        source_root::AbstractString = SOURCE_DIR)
    sdir = source_dir(f, source_root)
    for file in readdir(sdir)
        cp(joinpath(sdir, file), joinpath(workdir, file))
    end
    script = joinpath(workdir, f.name * ".jl")
    if isfile(script)
        try
            # Before Julia 1.14, `Module()` lacks the `eval` and `include` that a `module` block
            # defines; from 1.14 on, it binds both, and a second definition throws.
            m = Module()
            isdefined(m, :include) || Core.eval(m,
                quote
                    eval(x) = Core.eval($m, x)
                    # Interpolate `:include` so static analysers do not mistake this definition
                    # for a dynamic `include(path)` call.
                    $(:include)(path) = Base.include($m, path)
                    include(mapexpr::Function, path) = Base.include(mapexpr, $m, path)
                end)
            cd(() -> Base.include(m, script), workdir)
        catch e
            # Each `include` level wraps the error in one more `LoadError`.
            cause = e
            while cause isa LoadError
                cause = cause.error
            end
            cause isa InterruptException && throw(cause)
            error("the script $(f.name).jl of the figure $(f.name) throws:\n" *
                  sprint(showerror, e))
        end
    end
    job = "$(f.name)_$(theme)"
    prefix = theme == "dark" ? "\\def\\darkmode{}" : ""
    input = prefix * "\\input{$(f.name).tex}"
    cmd = `$(f.engine) -no-shell-escape -interaction=nonstopmode -halt-on-error
           -jobname=$(job) $(input)`
    cmd = addenv(Cmd(cmd; dir = workdir),
        "SOURCE_DATE_EPOCH" => string(source_date_epoch(sdir)),
        "FORCE_SOURCE_DATE" => "1",
        "TEXINPUTS" => SOURCE_DIR * (Sys.iswindows() ? ";" : ":"))
    for _ in 1:2
        success(pipeline(cmd; stdout = devnull, stderr = devnull)) && continue
        log = joinpath(workdir, job * ".log")
        tail = isfile(log) ? join(last(readlines(log), 20), "\n") : "(no log at $(log))"
        error("the figure $(f.name) ($(theme)) does not compile with $(f.engine); " *
              "the last 20 lines of its log:\n$(tail)")
    end
    return joinpath(workdir, job * ".pdf")
end

const FINGERPRINT_FILE = ".fingerprint"
const CACHE_FORMAT_VERSION = "1"

digest_hex(data::AbstractVector{UInt8}) = bytes2hex(sha256(data))

function canonical_dir(path::AbstractString)
    p = normpath(abspath(path))
    stripped = rstrip(p, ('/', '\\'))
    return isempty(stripped) ? p : String(stripped)
end

"Whether the source directory of `f` holds a Julia script `<name>.jl`."
function has_script(f::Figure; source_root::AbstractString = SOURCE_DIR)
    isfile(joinpath(source_dir(f, source_root), f.name * ".jl"))
end

"All output paths of `f`, relative to the output or cache directory."
function figure_outputs(f::Figure)
    paths = String[]
    for theme in THEMES
        push!(paths, figure_path(f; theme, format = "pdf"))
        push!(paths, figure_path(f; theme, format = "svg"))
        for dpi in DPIS
            push!(paths, figure_path(f; theme, format = "png", dpi))
        end
    end
    return paths
end

function write_fingerprint_field(io::IOBuffer, tag::AbstractString,
        data::AbstractVector{UInt8})
    write(io, tag, '\0', string(length(data)), '\0')
    write(io, data)
    write(io, '\n')
    return nothing
end

function write_fingerprint_field(io::IOBuffer, tag::AbstractString, text::AbstractString)
    return write_fingerprint_field(io, tag, codeunits(String(text)))
end

"""
    figure_fingerprint(f::Figure; toolchain = "", script_toolchain = "") -> String

A hex SHA-256 digest of every input that determines the compiled outputs of `f`: its manifest
fields (`name`, `topic`, `engine`), `THEMES`, `DPIS`, its `SOURCE_DATE_EPOCH`, every file under
its source directory, `geometricfigures.sty`, `build.jl`, `toolchain`, and — where `f` has a
`<name>.jl` script — `script_toolchain`. Throws in a shallow clone (see `source_date_epoch`).
"""
function figure_fingerprint(f::Figure; toolchain::AbstractString = "",
        script_toolchain::AbstractString = "",
        source_root::AbstractString = SOURCE_DIR)
    dir = source_dir(f, source_root)
    epoch = source_date_epoch(dir)
    io = IOBuffer()
    write_fingerprint_field(io, "cache-format", CACHE_FORMAT_VERSION)
    write_fingerprint_field(io, "name", f.name)
    write_fingerprint_field(io, "topic", f.topic)
    write_fingerprint_field(io, "engine", f.engine)
    write_fingerprint_field(io, "themes", join(THEMES, ","))
    write_fingerprint_field(io, "dpis", join(DPIS, ","))
    write_fingerprint_field(io, "epoch", string(epoch))
    write_fingerprint_field(io, "toolchain", toolchain)
    if has_script(f; source_root)
        write_fingerprint_field(io, "script_toolchain", script_toolchain)
    end
    write_fingerprint_field(io, "style", read(joinpath(SOURCE_DIR, "geometricfigures.sty")))
    write_fingerprint_field(io, "build.jl", read(joinpath(SOURCE_DIR, "build.jl")))
    files = Tuple{String, String}[]
    for (root, _, names) in walkdir(dir)
        for name in names
            full = joinpath(root, name)
            rel = replace(relpath(full, dir), '\\' => '/')
            push!(files, (rel, full))
        end
    end
    sort!(files; by = first)
    for (rel, full) in files
        write_fingerprint_field(io, "file:" * rel, read(full))
    end
    return digest_hex(take!(io))
end

function fingerprint_path(cache::AbstractString, f::Figure)
    joinpath(cache, f.topic, f.name, FINGERPRINT_FILE)
end

function cache_hit(cache::AbstractString, f::Figure, fp::AbstractString)
    stamp = fingerprint_path(cache, f)
    isfile(stamp) || return false
    strip(read(stamp, String)) == fp || return false
    return all(rel -> isfile(joinpath(cache, rel)), figure_outputs(f))
end

"The subset of `selected` that is absent from `cache` or whose fingerprint has changed."
function uncached_figures(selected::AbstractVector{Figure}, cache::AbstractString;
        toolchain::AbstractString = "",
        script_toolchain::AbstractString = "",
        source_root::AbstractString = SOURCE_DIR)
    return [f
            for f in selected
            if !cache_hit(
        cache, f,
        figure_fingerprint(f; toolchain, script_toolchain, source_root))]
end

function copy_outputs(src::AbstractString, dst::AbstractString, f::Figure)
    for rel in figure_outputs(f)
        target = joinpath(dst, rel)
        mkpath(dirname(target))
        cp(joinpath(src, rel), target; force = true)
    end
    return nothing
end

function store_cached(outdir::AbstractString, cache::AbstractString,
        f::Figure, fp::AbstractString)
    stamp = fingerprint_path(cache, f)
    rm(stamp; force = true)
    copy_outputs(outdir, cache, f)
    tmp = stamp * ".tmp"
    write(tmp, fp * "\n")
    mv(tmp, stamp; force = true)
    return nothing
end

"Remove every entry in `cache` that does not belong to `selected`."
function prune_cache(cache::AbstractString, selected::AbstractVector{Figure})
    isdir(cache) || return nothing
    allowed_topics = Set(f.topic for f in selected)
    allowed_figs = Set((f.topic, f.name) for f in selected)
    for topic in readdir(cache)
        tpath = joinpath(cache, topic)
        if !(topic in allowed_topics) || !isdir(tpath)
            rm(tpath; force = true, recursive = true)
            continue
        end
        for name in readdir(tpath)
            if !((topic, name) in allowed_figs)
                rm(joinpath(tpath, name); force = true, recursive = true)
            end
        end
    end
    return nothing
end

"The path of one output of `f` under `outdir`, with its directory made."
function output(outdir, f::Figure, theme, format, dpi = nothing)
    path = joinpath(outdir, figure_path(f; theme, format, dpi))
    mkpath(dirname(path))
    return path
end

function build_figures(outdir::AbstractString, selected::AbstractVector{Figure};
        cache::Union{AbstractString, Nothing} = nothing,
        toolchain::AbstractString = "",
        script_toolchain::AbstractString = "",
        source_root::AbstractString = SOURCE_DIR,
        pdftocairo::AbstractString = "pdftocairo")
    if cache !== nothing && canonical_dir(cache) == canonical_dir(outdir)
        throw(ArgumentError("`cache` and `outdir` must be distinct directories"))
    end
    if cache === nothing
        fingerprints = nothing
        hits = falses(length(selected))
    else
        fingerprints = [figure_fingerprint(f; toolchain, script_toolchain, source_root)
                        for f in selected]
        hits = BitVector(cache_hit(cache, f, fp) for (f, fp) in zip(selected, fingerprints))
    end
    uncached = selected[.!hits]
    if !isempty(uncached)
        for tool in unique([[f.engine for f in uncached]; pdftocairo])
            Sys.which(tool) === nothing &&
                error("`$(tool)` is not on the PATH; `build` needs it")
        end
    end
    for (i, f) in enumerate(selected)
        if cache !== nothing && hits[i]
            copy_outputs(cache, outdir, f)
            continue
        end
        for theme in THEMES
            mktempdir() do workdir
                pdf = compile(f, theme, workdir; source_root)
                cp(pdf, output(outdir, f, theme, "pdf"); force = true)
                run(`$(pdftocairo) -svg $(pdf) $(output(outdir, f, theme, "svg"))`)
                for dpi in DPIS
                    png = output(outdir, f, theme, "png", dpi)
                    run(`$(pdftocairo) -png -transp -r $(dpi) -singlefile $(pdf) $(first(splitext(png)))`)
                end
            end
        end
        if cache !== nothing && fingerprints !== nothing
            store_cached(outdir, cache, f, fingerprints[i])
        end
    end
    return outdir
end

"""
    GeometricFigures.build(outdir; names = [f.name for f in figures()],
                           cache = nothing, toolchain = "", script_toolchain = "") -> outdir

Compile the figures `names` into `outdir`, each in both themes, and convert each PDF into an SVG
and into transparent PNGs at 150, 300 and 600 dpi. The files are

    <outdir>/<topic>/<name>/<name>_<theme>.pdf
    <outdir>/<topic>/<name>/<name>_<theme>.svg
    <outdir>/<topic>/<name>/png<dpi>/<name>_<theme>.png

which is the layout of the published `figures/` directory (see [`figure_url`](@ref)). Two builds
of the same commit on one machine give the same bytes: `SOURCE_DATE_EPOCH` is the commit time of
the figure's last change.

When `cache` is a directory distinct from `outdir`, each figure whose fingerprint and ten output
files match `cache` is copied into `outdir` without compiling it or requiring its TeX engine and
`pdftocairo` on the `PATH`; uncached figures are compiled and stored in `cache`. `toolchain` is
included in every figure's fingerprint and `script_toolchain` in the fingerprint of figures that
run a `<name>.jl` script.

A figure whose directory holds a script `<name>.jl` runs it before TeX, in each theme's build copy,
to write its raster inputs; the active environment must hold the packages that script loads, as
`docs/Project.toml` holds CairoMakie.

Needs the engine of each uncached figure, `xelatex` or `pdflatex`, and `pdftocairo` from Poppler.
Throws an `ArgumentError` for an unknown name or when `cache` names the same directory as `outdir`,
an error that names a needed tool that is not on the `PATH`, an error that names the figure and
quotes the last 20 lines of its log when a source does not compile, and an error that names the
figure and quotes the script's error when its script throws. Throws in a shallow clone (see
`source_date_epoch`).
"""
function build(outdir::AbstractString; names = [f.name for f in figures()],
        cache::Union{AbstractString, Nothing} = nothing,
        toolchain::AbstractString = "",
        script_toolchain::AbstractString = "")
    selected = Figure[figure(string(name)) for name in names]
    return build_figures(outdir, selected; cache, toolchain, script_toolchain)
end
