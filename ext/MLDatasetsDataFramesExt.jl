module MLDatasetsDataFramesExt

using DataFrames: DataFrame
using MLDatasets: MLDatasets, CSV

MLDatasets.read_csv_asdf(path::AbstractString; kws...) = CSV.read(path, DataFrame; kws...)

end
