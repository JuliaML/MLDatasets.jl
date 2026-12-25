# The WebKB and Actor datasets, as preprocessed for the Geom-GCN paper.
# The commit is pinned: older commits have the Texas node file in place of the Cornell one.
const GEOMGCN_URL = "https://raw.githubusercontent.com/bingzhewei/geom-gcn/1124af17444d7fd09686504ec46caa3f39f4f632"
const GEOMGCN_DOCS = "https://github.com/bingzhewei/geom-gcn"

function register_geomgcn(depname, name, checksum)
    files = ["$GEOMGCN_URL/new_data/$name/out1_node_feature_label.txt";
             "$GEOMGCN_URL/new_data/$name/out1_graph_edges.txt";
             ["$GEOMGCN_URL/splits/$(name)_split_0.6_0.2_$i.npz" for i in 0:9]]
    register(DataDep(depname,
        """
        Dataset: $depname, as preprocessed for the Geom-GCN paper
        Website: $GEOMGCN_DOCS

        Please cite the Geom-GCN paper (Pei et al., 2020,
        https://arxiv.org/abs/2002.05287) and the original source of the data.
        """,
        files,
        checksum))
end

function __init__webkb()
    register_geomgcn("WebKB_Cornell", "cornell",
        "24eb400faa76e56a0620ff73047ba3e8e97777659d76aff5d21cab9e901d8198")
    register_geomgcn("WebKB_Texas", "texas",
        "e06ccbe6fa2185d78a83408a5d077be3dc83353e8b466fb5e470f6346fe91e22")
    register_geomgcn("WebKB_Wisconsin", "wisconsin",
        "eff8374991da7c2f2ec453de54677e132ae3ddb4dfeb5f6b9d8dd3c3ecfcb7dc")
end

# Reads a dataset in the Geom-GCN format: a node file, an edge file and 10 splits.
# If `num_features` is given, the node file lists only the indices of the features
# that are 1 (Actor); otherwise it lists every feature value (WebKB).
function read_geomgcn(depname, name, dir; num_features = nothing)
    path = datadir(depname, dir)

    # After a header, one line per node: "id<TAB>features<TAB>label".
    # The lines are not always sorted by id.
    fields = split.(readlines(joinpath(path, "out1_node_feature_label.txt"))[2:end], '\t')
    num_nodes = length(fields)
    ids = parse.(Int, getindex.(fields, 1)) .+ 1
    @assert sort(ids) == 1:num_nodes
    targets = zeros(Int, num_nodes)
    targets[ids] = parse.(Int, getindex.(fields, 3)) .+ 1

    if num_features === nothing
        values = [parse.(Float32, split(f[2], ',')) for f in fields]
        features = zeros(Float32, length(first(values)), num_nodes)
        for (id, v) in zip(ids, values)
            features[:, id] = v
        end
    else
        features = zeros(Float32, num_features, num_nodes)
        for (id, f) in zip(ids, fields)
            features[parse.(Int, split(f[2], ',')) .+ 1, id] .= 1
        end
    end

    # After a header, one directed edge per line: "source<TAB>target".
    # As in PyTorch Geometric, duplicate edges are removed and the rest are sorted.
    edges = map(readlines(joinpath(path, "out1_graph_edges.txt"))[2:end]) do line
        s, t = parse.(Int, split(line, '\t')) .+ 1
        return (s, t)
    end
    sort!(unique!(edges))
    edge_index = (first.(edges), last.(edges))

    # Masks of size (10, num_nodes): row i is the i-th split.
    splits = [NPZ.npzread(joinpath(path, "$(name)_split_0.6_0.2_$i.npz")) for i in 0:9]
    mask(key) = BitMatrix(permutedims(reduce(hcat, [s[key] .!= 0 for s in splits])))

    node_data = (; features, targets, train_mask = mask("train_mask"),
        val_mask = mask("val_mask"), test_mask = mask("test_mask"))
    return Graph(; num_nodes, edge_index, node_data)
end

"""
    WebKB(name; dir = nothing)

The WebKB datasets, as used in the
[Geom-GCN: Geometric Graph Convolutional Networks](https://arxiv.org/abs/2002.05287) paper.
`name` is one of `"cornell"`, `"texas"` and `"wisconsin"`.

Each dataset is a graph of web pages from the computer science department of a
university, collected by the WebKB project of Carnegie Mellon University. Nodes are
web pages and edges are hyperlinks between them. Node features are a bag of words of
the page (1703 words, each `0` or `1`). The target of each node is one of five
classes: student, project, course, staff and faculty. Linked pages often belong to
different classes, so these graphs are commonly used to test models under heterophily.

The edges are directed, as in the source, and a few nodes link to themselves.

The dataset comes with the 10 splits of the Geom-GCN paper. `train_mask`, `val_mask`
and `test_mask` are `10 × num_nodes` matrices: row `i` gives split `i`. The files are
named `0.6_0.2`, but each split puts about 48% of the nodes of each class in the
training set, 32% in the validation set and 20% in the test set.

Statistics:

| Name      | Nodes | Edges | Features | Classes |
|:----------|------:|------:|---------:|--------:|
| cornell   |   183 |   298 |     1703 |       5 |
| texas     |   183 |   325 |     1703 |       5 |
| wisconsin |   251 |   515 |     1703 |       5 |

See also [`Actor`](@ref).

# Examples

```julia-repl
julia> using MLDatasets

julia> data = WebKB("cornell")
dataset WebKB:
  metadata  =>    Dict{String, Any} with 2 entries
  graphs    =>    1-element Vector{MLDatasets.Graph}

julia> g = data[1]
Graph:
  num_nodes   =>    183
  num_edges   =>    298
  edge_index  =>    ("298-element Vector{Int64}", "298-element Vector{Int64}")
  node_data   =>    (features = "1703×183 Matrix{Float32}", targets = "183-element Vector{Int64}", train_mask = "10×183 BitMatrix", val_mask = "10×183 BitMatrix", test_mask = "10×183 BitMatrix")
  edge_data   =>    nothing

julia> train_nodes = findall(g.node_data.train_mask[1, :]); # the training nodes of the first split

julia> length(train_nodes)
87
```

# References

[1]: [Geom-GCN: Geometric Graph Convolutional Networks](https://arxiv.org/abs/2002.05287)

[2]: [The CMU WebKB project](http://www.cs.cmu.edu/afs/cs.cmu.edu/project/theo-11/www/wwkb/)
"""
struct WebKB <: AbstractDataset
    metadata::Dict{String, Any}
    graphs::Vector{Graph}
end

function WebKB(name::AbstractString; dir = nothing)
    name = lowercase(name)
    name in ("cornell", "texas", "wisconsin") ||
        throw(ArgumentError("unknown WebKB dataset \"$name\": use \"cornell\", \"texas\" or \"wisconsin\""))
    g = read_geomgcn("WebKB_" * uppercasefirst(name), name, dir)
    metadata = Dict{String, Any}("name" => name, "num_classes" => 5)
    return WebKB(metadata, [g])
end

Base.length(d::WebKB) = length(d.graphs)
Base.getindex(d::WebKB, ::Colon) = d.graphs[1]
Base.getindex(d::WebKB, i) = d.graphs[i]
