module MLDatasets

using FixedPointNumbers
using SparseArrays
using Tables
using DataDeps
import MLUtils
using MLUtils: getobs, numobs, AbstractDataContainer
using Printf
using Glob
using DelimitedFiles: readdlm
using FileIO
import CSV
import JSON
import NPZ
using LazyModules: @lazy
using Statistics

# Use `@lazy import SomePkg` only if the returned types are not its own types,
# since methods applied on them would encounter world-age issues
# (see discussion in https://github.com/JuliaML/MLDatasets.jl/pull/128).

@lazy import Pickle = "fbb45041-c46e-462f-888f-7c521cafbc2c"
@lazy import MAT = "23992714-dd62-5051-b70f-ba57cb901cac"

export getobs, numobs # From MLUtils.jl

include("abstract_datasets.jl")
# export AbstractDataset,
#        SupervisedDataset

include("utils.jl")
export convert2image

include("io.jl")
# export read_csv, read_npy, ...

include("download.jl")

include("containers/filedataset.jl")
export FileDataset
include("containers/cacheddataset.jl")
export CachedDataset
# include("containers/tabledataset.jl")
# export TableDataset

## TODO add back as extensions
# include("containers/hdf5dataset.jl")
# export HDF5Dataset
# include("containers/jld2dataset.jl")
# export JLD2Dataset

## Misc.

include("datasets/misc/boston_housing.jl")
export BostonHousing
include("datasets/misc/iris.jl")
export Iris
include("datasets/misc/mutagenesis.jl")
export Mutagenesis
include("datasets/misc/titanic.jl")
export Titanic
include("datasets/misc/wine.jl")
export Wine

## Vision

include("datasets/vision/cifar10_reader/CIFAR10Reader.jl")
include("datasets/vision/cifar10.jl")
export CIFAR10
include("datasets/vision/cifar100_reader/CIFAR100Reader.jl")
include("datasets/vision/cifar100.jl")
export CIFAR100
include("datasets/vision/emnist.jl")
export EMNIST
include("datasets/vision/fashion_mnist.jl")
export FashionMNIST
include("datasets/vision/mnist_reader/MNISTReader.jl")
include("datasets/vision/mnist.jl")
export MNIST
include("datasets/vision/omniglot.jl")
export Omniglot
include("datasets/vision/svhn2.jl")
export SVHN2

## Text

include("datasets/text/ptblm.jl")
export PTBLM
include("datasets/text/udenglish.jl")
export UD_English
include("datasets/text/smsspamcollection.jl")
export SMSSpamCollection

# Graphs
include("graph.jl")
# export Graph

include("datasets/graphs/planetoid.jl")
include("datasets/graphs/traffic.jl")
# export read_planetoid_data
include("datasets/graphs/chickenpox.jl")
export ChickenPox
include("datasets/graphs/cora.jl")
export Cora
include("datasets/graphs/citeseer.jl")
export CiteSeer
include("datasets/graphs/karateclub.jl")
export KarateClub
include("datasets/graphs/AQSOL.jl")
export AQSOL
include("datasets/graphs/movielens.jl")
export MovieLens
include("datasets/graphs/ogbdataset.jl")
export OGBDataset
include("datasets/graphs/organicmaterialsdb.jl")
export OrganicMaterialsDB
include("datasets/graphs/polblogs.jl")
export PolBlogs
include("datasets/graphs/pubmed.jl")
export PubMed
include("datasets/graphs/reddit.jl")
export Reddit
include("datasets/graphs/tudataset.jl")
export TUDataset
include("datasets/graphs/metrla.jl")
export METRLA
include("datasets/graphs/pemsbay.jl")
export PEMSBAY
include("datasets/graphs/temporalbrains.jl")
export TemporalBrains
include("datasets/graphs/windmillenergy.jl")
export WindMillEnergy
include("datasets/graphs/webkb.jl")
export WebKB
include("datasets/graphs/actor.jl")
export Actor

include("datasets/graphs/amazon.jl")
export AmazonComputers
export AmazonPhoto

include("datasets/graphs/zinc.jl")
export ZINC
# Meshes

include("datasets/meshes/faust.jl")
export FAUST

function __init__()
    # TODO automatically find and execute __init__xxx functions

    # graph
    __init__aqsol()    
    __init__chickenpox()
    __init__citeseer()
    __init__cora()
    __init__movielens()
    __init__ogbdataset()
    __init__omdb()
    __init__polblogs()
    __init__pubmed()
    __init__reddit()
    __init__tudataset()
    __init__metrla()
    __init__pemsbay()
    __init__temporalbrains()
    __init__windmillenergy()
    __init__webkb()
    __init__actor()
    __init__amazon()
    __init__zinc()
    # misc
    __init__iris()
    __init__mutagenesis()

    #text
    __init__ptblm()
    __init__smsspam()
    __init__udenglish()

    # vision
    __init__cifar10()
    __init__cifar100()
    __init__emnist()
    __init__fashionmnist()
    __init__mnist()
    __init__omniglot()
    __init__svhn2()

    # mesh
    __init__faust()
end

end #module
