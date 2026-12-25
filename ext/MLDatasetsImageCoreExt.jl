module MLDatasetsImageCoreExt

using ImageCore: colorview, Gray, RGB
using MLDatasets: MLDatasets

MLDatasets.gray_colorview(x::AbstractArray) = colorview(Gray, x)
MLDatasets.rgb_colorview(x::AbstractArray) = colorview(RGB, x)

end
