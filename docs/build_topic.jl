# Plan, check or build the figures of one topic from `src/figures.toml`.
#
#   julia --startup-file=no --project=. docs/build_topic.jl plan <topic> <toolchain-file>
#   julia --startup-file=no --project=. docs/build_topic.jl check <topic> <toolchain-file> <cache-dir>
#   julia --startup-file=no --project=<. or docs> docs/build_topic.jl build <topic> <toolchain-file> <cache-dir> <out-dir>
#
# Writes step outputs to `GITHUB_OUTPUT` when that environment variable is set.

using GeometricFigures
using GeometricFigures: Figure, digest_hex, figure_fingerprint, has_script,
                        prune_cache, uncached_figures

const ROOT = dirname(@__DIR__)

function topic_figures(topic::AbstractString)::Vector{Figure}
    selected = filter(f -> f.topic == topic, GeometricFigures.figures())
    isempty(selected) && error("unknown or empty topic $(repr(topic))")
    return selected
end

function script_toolchain()
    data = GeometricFigures.TOML.parsefile(joinpath(ROOT, "docs", "Project.toml"))
    delete!(data, "sources")
    io = IOBuffer()
    println(io, "julia=", VERSION)
    GeometricFigures.TOML.print(io, data; sorted = true)
    return String(take!(io))
end

function write_output(pairs::Pair{String, String}...)
    path = get(ENV, "GITHUB_OUTPUT", "")
    if !isempty(path)
        open(path, "a") do io
            for (k, v) in pairs
                println(io, k, "=", v)
            end
        end
    end
    for (k, v) in pairs
        println(k, "=", v)
    end
    return nothing
end

function run_plan(topic::AbstractString, toolchain_file::AbstractString)
    toolchain = read(toolchain_file, String)
    script_tc = script_toolchain()
    selected = topic_figures(topic)
    io = IOBuffer()
    for f in sort(selected; by = f -> f.name)
        println(io, f.name, "=",
            figure_fingerprint(f; toolchain, script_toolchain = script_tc))
    end
    topic_hash = digest_hex(take!(io))[1:16]
    toolchain_hash = digest_hex(codeunits(toolchain))[1:16]
    write_output("toolchain_hash" => toolchain_hash, "topic_hash" => topic_hash)
    return nothing
end

function run_check(topic::AbstractString, toolchain_file::AbstractString,
        cache_dir::AbstractString)
    toolchain = read(toolchain_file, String)
    script_tc = script_toolchain()
    selected = topic_figures(topic)
    missing_figs = uncached_figures(selected, cache_dir;
        toolchain, script_toolchain = script_tc)
    needs_build = !isempty(missing_figs)
    needs_script_env = any(has_script, missing_figs)
    cached_count = length(selected) - length(missing_figs)
    println("Topic $(topic): $(cached_count) cached, $(length(missing_figs)) to compile",
        isempty(missing_figs) ? "" :
        " (" * join([f.name for f in missing_figs], ", ") * ")")
    write_output("needs_build" => string(needs_build),
        "needs_script_env" => string(needs_script_env))
    return nothing
end

function run_build(topic::AbstractString, toolchain_file::AbstractString,
        cache_dir::AbstractString, out_dir::AbstractString)
    toolchain = read(toolchain_file, String)
    script_tc = script_toolchain()
    selected = topic_figures(topic)
    rm(out_dir; force = true, recursive = true)
    mkpath(out_dir)
    mkpath(cache_dir)
    GeometricFigures.build(out_dir; names = [f.name for f in selected],
        cache = cache_dir, toolchain, script_toolchain = script_tc)
    prune_cache(cache_dir, selected)
    return nothing
end

function main(args::Vector{String})
    isempty(args) && error("expected subcommand: plan, check or build")
    cmd = args[1]
    if cmd == "plan" && length(args) == 3
        run_plan(args[2], args[3])
    elseif cmd == "check" && length(args) == 4
        run_check(args[2], args[3], args[4])
    elseif cmd == "build" && length(args) == 5
        run_build(args[2], args[3], args[4], args[5])
    else
        error("invalid arguments: $(join(args, ' '))")
    end
    return nothing
end

main(ARGS)
