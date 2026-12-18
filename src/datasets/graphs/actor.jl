function __init__actor()
    register_geomgcn("Actor", "film",
        "e59438d9d7c28c1df15cdaac0566e235cf6d31bd4b7e7ff55a53d592036278d4")
end

"""
    Actor(; dir = nothing)

The Actor dataset, as used in the
[Geom-GCN: Geometric Graph Convolutional Networks](https://arxiv.org/abs/2002.05287) paper.

The graph is the actor-only part of the film-director-actor-writer network of
[Tang et al. (2009)](https://doi.org/10.1145/1557019.1557108). Nodes are actors, and
an edge connects two actors who appear on the same Wikipedia page. Node features are
keywords of the actor's Wikipedia page (932 keywords, each `0` or `1`). The target of
each node is one of five classes, also based on the words of the actor's Wikipedia
page. Linked actors often belong to different classes, so this graph is commonly used
to test models under heterophily.

The edges are directed, as in the source, and a few nodes link to themselves.

The dataset comes with the 10 splits of the Geom-GCN paper. `train_mask`, `val_mask`
and `test_mask` are `10 × num_nodes` matrices: row `i` gives split `i`. Each split
puts about 48% of the nodes of each class in the training set, 32% in the validation
set and 20% in the test set.

Statistics:
- Nodes: 7600
- Edges: 30019
- Features: 932
- Classes: 5

See also [`WebKB`](@ref).

# Examples

```julia-repl
julia> using MLDatasets

julia> g = Actor()[1]
Graph:
  num_nodes   =>    7600
  num_edges   =>    30019
  edge_index  =>    ("30019-element Vector{Int64}", "30019-element Vector{Int64}")
  node_data   =>    (features = "932×7600 Matrix{Float32}", targets = "7600-element Vector{Int64}", train_mask = "10×7600 BitMatrix", val_mask = "10×7600 BitMatrix", test_mask = "10×7600 BitMatrix")
  edge_data   =>    nothing
```

# References

[1]: [Geom-GCN: Geometric Graph Convolutional Networks](https://arxiv.org/abs/2002.05287)

[2]: [Social influence analysis in large-scale networks](https://doi.org/10.1145/1557019.1557108)
"""
struct Actor <: AbstractDataset
    metadata::Dict{String, Any}
    graphs::Vector{Graph}
end

function Actor(; dir = nothing)
    g = read_geomgcn("Actor", "film", dir; num_features = 932)
    metadata = Dict{String, Any}("name" => "actor", "num_classes" => 5)
    return Actor(metadata, [g])
end

Base.length(d::Actor) = length(d.graphs)
Base.getindex(d::Actor, ::Colon) = d.graphs[1]
Base.getindex(d::Actor, i) = d.graphs[i]
