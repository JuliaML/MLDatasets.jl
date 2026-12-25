@testset "read_chemfile" begin
    mktempdir() do dir
        path = joinpath(dir, "structures.xyz")
        write(path, "2\n\nO 0.0 0.0 0.5\nH 1.0 0.0 0.0\n1\n\nC 0.0 2.0 0.0\n")
        structures = MLDatasets.read_chemfile(path)
        @test length(structures) == 2
        @test structures[1].z == [8, 1]
        @test structures[1].pos == Float32[0 1; 0 0; 0.5 0]
        @test structures[2].z == [6]
    end
end
