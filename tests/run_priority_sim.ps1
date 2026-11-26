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
    & $Python tests/check_priority_proof.py --source-only
    if($LASTEXITCODE -ne 0) { throw 'Production helper differs from test input' }
    $inputs=@('tests/priority/priority_tree.sv','tests/priority/tb_priority.sv')
    $hashes=[ordered]@{}
    foreach($file in $inputs) { $hashes[$file]=(Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() }
    if(-not $CompileOnly) {
        $ErrorActionPreference='Continue'
        & "$tools/bin/verilator_bin.exe" --cc --main --timing --assert -Wno-fatal --top-module tb_priority --Mdir sim-priority @inputs *> priority-verilate.log
        $ErrorActionPreference='Stop'
        if($LASTEXITCODE -ne 0) { throw 'Priority model generation failed' }
        $hashes | ConvertTo-Json | Set-Content sim-priority/generated-inputs.json -Encoding utf8
    } else {
        $generated=Get-Content sim-priority/generated-inputs.json -Raw | ConvertFrom-Json
        foreach($file in $inputs) { if($generated.$file -ne $hashes[$file]) { throw "Stale model: $file" } }
    }
    if($GenerateOnly) { return }
    $cpp=Get-ChildItem sim-priority/*.cpp | ForEach-Object FullName
    $ErrorActionPreference='Continue'
    & $zigExe c++ -std=c++20 -O1 -DVL_TIME_CONTEXT "-I$tools/include" "-I$tools/include/vltstd" -Isim-priority @cpp "$tools/include/verilated.cpp" "$tools/include/verilated_timing.cpp" "$tools/include/verilated_threads.cpp" -o sim-priority/tb_priority.exe *> priority-compile.log
    $ErrorActionPreference='Stop'
    if($LASTEXITCODE -ne 0) { throw 'Priority C++ compilation failed' }
    & ./sim-priority/tb_priority.exe *> priority-result.log
    if($LASTEXITCODE -ne 0) { throw 'Priority regression failed' }
    & $Python tests/check_priority_proof.py
    if($LASTEXITCODE -ne 0) { throw 'Priority proof validation failed' }
} finally { $env:VERILATOR_ROOT=$previous; Pop-Location }
