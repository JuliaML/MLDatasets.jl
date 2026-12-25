
function not_loaded(pkg)
    error("Add `import $pkg` or `using $pkg` to your code to unlock this functionality.")
end

function read_csv(path; kws...)
    return read_csv_asdf(path; kws...)
end

# function read_csv(path, sink::Type{<:AbstractMatrix{T}}; delim=nothing, kws...) where T
#     x = delim === nothing ? readdlm(path, T; kws...) : readdlm(path, delim, T; kws...)
#     return x
# end

function read_csv(path, sink::Type{A}; kws...) where {A <: AbstractMatrix}
    return A(read_csv(path; kws...))
end

# implemented in MLDatasetsDataFramesExt
read_csv_asdf(path; kws...) = not_loaded("DataFrames")

function read_npy(path)
    return FileIO.load(File{format"NPY"}(path)) # FileIO does lazy import of NPZ.jl
end

function read_npz(path)
    return FileIO.load(File{format"NPZ"}(path)) # FileIO does lazy import of NPZ.jl
end

function read_pytorch(path)
    Base.root_module_exists(Pickle._lazy_pkgid) || not_loaded("Pickle")
    return Pickle.Torch.THload(path)
end

function read_pickle(path)
    return Pickle.npyload(path)
end

function read_mat(path)
    return MAT.matread(path)
end

function read_json(path, args...; kws...)
    return JSON.parsefile(path, args...; kws...)
end

# implemented in MLDatasetsChemfilesExt
read_chemfile(path) = not_loaded("Chemfiles")
