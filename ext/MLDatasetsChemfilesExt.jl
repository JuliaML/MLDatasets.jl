module MLDatasetsChemfilesExt

using Chemfiles: Trajectory, positions, atomic_number
using MLDatasets: MLDatasets

function MLDatasets.read_chemfile(path::AbstractString)
    return [(pos = Float32.(positions(frame)), z = Int.(atomic_number.(frame)))
            for frame in Trajectory(path)]
end

end
