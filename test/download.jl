@testset "downloads are accepted by default" begin
    accept(x = nothing) = MLDatasets.with_accept(() -> ENV["DATADEPS_ALWAYS_ACCEPT"], x)
    withenv("DATADEPS_ALWAYS_ACCEPT" => nothing) do
        @test accept() == "true"
        @test accept(false) == "false"
        @test !haskey(ENV, "DATADEPS_ALWAYS_ACCEPT")
    end
    withenv("DATADEPS_ALWAYS_ACCEPT" => "false") do
        @test accept() == "false"
        @test accept(true) == "true"
    end
end
