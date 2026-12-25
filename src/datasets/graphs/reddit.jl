function __init__reddit()
    DEPNAME = "Reddit"
    LINK = "http://snap.stanford.edu/graphsage/reddit.zip"
    DOCS = "http://snap.stanford.edu/graphsage/"

    register(DataDep(DEPNAME,
                     """
                     Dataset: The $DEPNAME Dataset
                     Website: $DOCS
                     Download Link: $LINK
                     """,
                     LINK,
                     "25337a21540cd373e4cee3751e6600324ab6a7377ef3966bb49f57412a17ed02",
                     post_fetch_method = unpack))
end

"""
    Reddit(; full=true, dir=nothing)

The Reddit dataset was introduced in Ref [1].
It is a graph dataset of Reddit posts made in the month of September, 2014.
The dataset contains a single post-to-post graph, connecting posts if the same user comments on both. 
The node label in this case is one of the 41 communities, or “subreddit”s, that a post belongs to.  
This dataset contains 232,965 posts.
The first 20 days are used for training and the remaining days for testing (with 30% used for validation).
Each node is represented by a 602 word vector.

Use `full=false` to load only a subsample of the dataset.


# References
[1]: [Inductive Representation Learning on Large Graphs](https://arxiv.org/abs/1706.02216)

[2]: [Benchmarks on the Reddit Dataset](https://paperswithcode.com/dataset/reddit)
"""
struct Reddit <: AbstractDataset
    metadata::Dict{String, Any}
    graphs::Vector{Graph}
end

# Typed parsing: the full graph has too many links to allocate a dictionary for each.
const RedditGraphJSON = @NamedTuple{directed::Bool, multigraph::Bool, graph::Any,
                                    nodes::Vector{@NamedTuple{id::String, test::Bool, val::Bool}},
                                    links::Vector{@NamedTuple{source::Int, target::Int}}}

function Reddit(; full = true, dir = nothing)
    DATAFILES = [
        "reddit-G.json", "reddit-G_full.json", "reddit-adjlist.txt",
        "reddit-class_map.json", "reddit-feats.npy", "reddit-id_map.json",
    ]
    DATA = joinpath.("reddit", DATAFILES)
    DEPNAME = "Reddit"

    if full
        graph_json = datafile(DEPNAME, DATA[2], dir)
    else
        graph_json = datafile(DEPNAME, DATA[1], dir)
    end

    class_map_json = datafile(DEPNAME, DATA[4], dir)
    id_map_json = datafile(DEPNAME, DATA[6], dir)
    feat_path = datafile(DEPNAME, DATA[5], dir)

    # Read the json files
    graph = read_json(graph_json, RedditGraphJSON)
    class_map = read_json(class_map_json, Dict{String, Int})
    id_map = read_json(id_map_json, Dict{String, Int})

    # Metadata
    (; directed, multigraph, links, nodes) = graph
    num_edges = directed ? length(links) : length(links) * 2
    num_nodes = length(nodes)
    @assert length(graph.graph) == 0 # should be zero

    # edges
    s = [link.source + 1 for link in links]
    t = [link.target + 1 for link in links]
    if !directed
        s, t = [s; t], [t; s]
    end

    # labels
    node_idx = [id_map[node.id] + 1 for node in nodes]

    sort_order = sortperm(node_idx)
    node_idx = node_idx[sort_order]
    labels = [class_map[node.id] for node in nodes][sort_order]
    @assert length(node_idx) == length(labels)

    # features
    features = read_npz(feat_path)[node_idx, :]
    features = permutedims(features, (2, 1))

    # split
    test_mask = BitVector(node.test for node in nodes)[sort_order]
    val_mask = BitVector(node.val for node in nodes)[sort_order]
    # A node should not be both test and validation
    @assert sum(val_mask .& test_mask) == 0
    train_mask = nor.(test_mask, val_mask)

    metadata = Dict{String, Any}("directed" => directed, "multigraph" => multigraph,
                                 "num_edges" => num_edges, "num_nodes" => num_nodes)
    g = Graph(; num_nodes,
              edge_index = (s, t),
              node_data = (; labels, features, train_mask, val_mask, test_mask))
    return Reddit(metadata, [g])
end

Base.length(d::Reddit) = length(d.graphs)
Base.getindex(d::Reddit, ::Colon) = d.graphs
Base.getindex(d::Reddit, i) = getindex(d.graphs, i)
