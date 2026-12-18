function __init__coauthor()
    DEPNAME = "Coauthor"
    LINK = "https://github.com/shchur/gnn-benchmark/raw/master/data/npz"
    DOCS = "https://github.com/shchur/gnn-benchmark"

    register(DataDep(DEPNAME,
        """
        Dataset: The Coauthor CS and Coauthor Physics datasets
        Website: $DOCS

        Co-authorship graphs built from the Microsoft Academic Graph
        (KDD Cup 2016 challenge).

        Please cite:
          Shchur et al. (2018), Pitfalls of Graph Neural Network Evaluation,
          https://arxiv.org/abs/1811.05868
        """,
        ["$LINK/ms_academic_cs.npz", "$LINK/ms_academic_phy.npz"],
        ["933c745734e78908c7eb77172a673fee0503f30e26e5a99b36814d88534c42e3",
            "e4d68468eba5fb8f6b280ffd406bd53e6e4295ba1dd2967d6fe99b978e4b3375"]))
end

"""
    CoauthorCS(; dir = nothing)

The Coauthor CS dataset from the
[Pitfalls of Graph Neural Network Evaluation](https://arxiv.org/abs/1811.05868) paper.

A co-authorship graph of computer science authors, built from the Microsoft Academic
Graph used in the KDD Cup 2016 challenge. Nodes are authors, and two authors are
connected if they wrote a paper together. Node features are the keywords of the
author's papers, as a bag of words. The target of each node is the author's most
active field of study.

The dataset contains a single undirected graph (each edge is stored in both
directions). It has no standard train, validation and test split.

The source file stores how many times each keyword appears. As in PyTorch Geometric,
the features are binary: `1` if the keyword appears at least once, `0` otherwise.

Statistics:
- Nodes: 18333
- Edges: 163788
- Features: 6805
- Classes: 15

See also [`CoauthorPhysics`](@ref).

# Examples

```julia-repl
julia> using MLDatasets

julia> data = CoauthorCS()
dataset CoauthorCS:
  metadata  =>    Dict{String, Any} with 2 entries
  graphs    =>    1-element Vector{MLDatasets.Graph}

julia> g = data[1]
Graph:
  num_nodes   =>    18333
  num_edges   =>    163788
  edge_index  =>    ("163788-element Vector{Int64}", "163788-element Vector{Int64}")
  node_data   =>    (features = "6805×18333 Matrix{Float32}", targets = "18333-element Vector{Int64}")
  edge_data   =>    nothing

julia> data.metadata["num_classes"]
15
```
"""
struct CoauthorCS <: AbstractDataset
    metadata::Dict{String, Any}
    graphs::Vector{Graph}
end

function CoauthorCS(; dir = nothing)
    # Same file format as the Amazon datasets, so the Amazon reader is shared.
    metadata, g = read_amazon_data("ms_academic_cs.npz"; dir = datadir("Coauthor", dir))
    return CoauthorCS(metadata, [g])
end

Base.length(d::CoauthorCS) = length(d.graphs)
Base.getindex(d::CoauthorCS, ::Colon) = d.graphs[1]
Base.getindex(d::CoauthorCS, i) = d.graphs[i]

"""
    CoauthorPhysics(; dir = nothing)

The Coauthor Physics dataset from the
[Pitfalls of Graph Neural Network Evaluation](https://arxiv.org/abs/1811.05868) paper.

A co-authorship graph of physics authors, built from the Microsoft Academic
Graph used in the KDD Cup 2016 challenge. Nodes are authors, and two authors are
connected if they wrote a paper together. Node features are the keywords of the
author's papers, as a bag of words. The target of each node is the author's most
active field of study.

The dataset contains a single undirected graph (each edge is stored in both
directions). It has no standard train, validation and test split.

The source file stores how many times each keyword appears. As in PyTorch Geometric,
the features are binary: `1` if the keyword appears at least once, `0` otherwise.

Statistics:
- Nodes: 34493
- Edges: 495924
- Features: 8415
- Classes: 5

The dense feature matrix takes about 1.2 GB of memory.

See also [`CoauthorCS`](@ref).

# Examples

```julia-repl
julia> using MLDatasets

julia> g = CoauthorPhysics()[1]
Graph:
  num_nodes   =>    34493
  num_edges   =>    495924
  edge_index  =>    ("495924-element Vector{Int64}", "495924-element Vector{Int64}")
  node_data   =>    (features = "8415×34493 Matrix{Float32}", targets = "34493-element Vector{Int64}")
  edge_data   =>    nothing
```
"""
struct CoauthorPhysics <: AbstractDataset
    metadata::Dict{String, Any}
    graphs::Vector{Graph}
end

function CoauthorPhysics(; dir = nothing)
    metadata, g = read_amazon_data("ms_academic_phy.npz"; dir = datadir("Coauthor", dir))
    return CoauthorPhysics(metadata, [g])
end

Base.length(d::CoauthorPhysics) = length(d.graphs)
Base.getindex(d::CoauthorPhysics, ::Colon) = d.graphs[1]
Base.getindex(d::CoauthorPhysics, i) = d.graphs[i]
