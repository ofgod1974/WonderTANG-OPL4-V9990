param(
    [Parameter(Mandatory=$true)][string]$VerilatorRoot,
    [Parameter(Mandatory=$true)][string]$Zig,
    [string]$Python='python',
    [switch]$GenerateOnly,
    [switch]$CompileOnly
)
$ErrorActionPreference='Stop'
$tools=(Resolve-Path -LiteralPath $VerilatorRoot).Path
$zigExe=(Resolve-Path -LiteralPath $Zig).Path
$root=Split-Path -Parent $PSScriptRoot
$previous=$env:VERILATOR_ROOT
Push-Location -LiteralPath $root
try {
    $env:VERILATOR_ROOT=$tools
    $inputs=@('rtl/src/peripheral/video/video.sv','rtl/src/peripheral/video/video_upscan.sv',
        'tests/nearest/video_upscan_orig.sv','tests/nearest/board_tmds_test.sv',
        'tests/nearest/board_tmds_orig.sv','tests/nearest/dpb_sim.sv',
        'tests/nearest/dvi_tx_stub.sv','tests/nearest/tb_video.sv')
    $hashes=[ordered]@{}
    foreach($file in $inputs) { $hashes[$file]=(Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() }
    if(-not $CompileOnly) {
        $ErrorActionPreference='Continue'
        & "$tools/bin/verilator_bin.exe" --cc --main --timing --assert -Wno-fatal -Wno-MULTIDRIVEN --top-module tb_video --Mdir sim-nearest @inputs *> nearest-verilate.log
        $ErrorActionPreference='Stop'
        if($LASTEXITCODE -ne 0) { throw 'Scaler Verilator elaboration failed' }
        $hashes | ConvertTo-Json | Set-Content -LiteralPath sim-nearest/generated-inputs.json -Encoding utf8
    } else {
        $generated=Get-Content -LiteralPath sim-nearest/generated-inputs.json -Raw | ConvertFrom-Json
        foreach($file in $inputs) { if($generated.$file -ne $hashes[$file]) { throw "Stale generated model: $file" } }
    }
    if($GenerateOnly) { return }
    $cpp=Get-ChildItem -LiteralPath sim-nearest -Filter '*.cpp' | ForEach-Object FullName
    $ErrorActionPreference='Continue'
    & $zigExe c++ -std=c++20 -O1 -DVL_TIME_CONTEXT -include tests/nearest/windows_macros.h "-I$tools/include" "-I$tools/include/vltstd" -Isim-nearest @cpp "$tools/include/verilated.cpp" "$tools/include/verilated_timing.cpp" "$tools/include/verilated_threads.cpp" -o sim-nearest/tb_video.exe *> nearest-compile.log
    $ErrorActionPreference='Stop'
    if($LASTEXITCODE -ne 0) { throw 'Scaler C++ compilation failed' }
    & $Python tests/run_nearest_matrix.py
    if($LASTEXITCODE -ne 0) { throw 'Scaler matrix failed' }
} finally { $env:VERILATOR_ROOT=$previous; Pop-Location }
