param(
    [Parameter(Mandatory=$true)][string]$VerilatorRoot,
    [Parameter(Mandatory=$true)][string]$Zig,
    [switch]$GenerateOnly,
    [switch]$CompileOnly
)
$ErrorActionPreference='Stop'
$toolRoot=(Resolve-Path -LiteralPath $VerilatorRoot).Path
$zigPath=(Resolve-Path -LiteralPath $Zig).Path
$projectRoot=Split-Path -Parent $PSScriptRoot
$previousVerilatorRoot=$env:VERILATOR_ROOT
Push-Location -LiteralPath $projectRoot
try {
    $env:VERILATOR_ROOT=$toolRoot
    $sources=@(
        'rtl/src/peripheral/video/video.sv', 'rtl/src/hdmi_audio_cdc.sv',
        'rtl/src/board/rev1/board_rev1_tmds.sv', 'moon/hdmi/tmds_channel.sv',
        'moon/hdmi/audio_packet_fifo.sv', 'moon/hdmi/packet_picker.sv', 'moon/hdmi/packet_assembler.sv',
        'moon/hdmi/audio_sample_packet.sv', 'moon/hdmi/audio_info_frame.sv',
        'moon/hdmi/auxiliary_video_information_info_frame.sv',
        'moon/hdmi/source_product_description_info_frame.sv', 'tests/hdmi_audio_tb.sv'
    )
    foreach($staleResult in @('sim-result.log','sim-validation.json')) {
        if(Test-Path -LiteralPath $staleResult) { Remove-Item -LiteralPath $staleResult }
    }
    $inputHashes=[ordered]@{}
    foreach($sourceFile in $sources) {
        $inputHashes[$sourceFile]=(Get-FileHash -Algorithm SHA256 -LiteralPath $sourceFile).Hash.ToLowerInvariant()
    }
    if(-not $CompileOnly) {
        $ErrorActionPreference='Continue' # Native stderr contains ordinary lint warnings on Windows PowerShell 5.
        & "$toolRoot/bin/verilator_bin.exe" --cc --main --timing --assert -Wno-fatal --top-module hdmi_audio_tb --Mdir sim-final @sources *> sim-verilate.log
        $ErrorActionPreference='Stop'
        if($LASTEXITCODE -ne 0) { throw 'Verilator failed; see sim-verilate.log' }
        $inputHashes | ConvertTo-Json | Set-Content -LiteralPath sim-final/generated-inputs.json -Encoding utf8
    } else {
        $generatedHashes=Get-Content -LiteralPath sim-final/generated-inputs.json -Raw | ConvertFrom-Json
        foreach($sourceFile in $sources) {
            if($generatedHashes.$sourceFile -ne $inputHashes[$sourceFile]) { throw "RTL changed since generation: $sourceFile" }
        }
    }
    if($GenerateOnly) { return }
    $cppFiles=Get-ChildItem -LiteralPath sim-final -Filter '*.cpp' | ForEach-Object FullName
    $ErrorActionPreference='Continue'
    & $zigPath c++ -std=c++20 -O1 -DVL_TIME_CONTEXT "-I$toolRoot/include" "-I$toolRoot/include/vltstd" -Isim-final @cppFiles "$toolRoot/include/verilated.cpp" "$toolRoot/include/verilated_timing.cpp" "$toolRoot/include/verilated_threads.cpp" -o sim-final/hdmi_audio_tb.exe *> sim-compile.log
    $ErrorActionPreference='Stop'
    if($LASTEXITCODE -ne 0) { throw 'C++ compilation failed; see sim-compile.log' }
    & ./sim-final/hdmi_audio_tb.exe 2>&1 | Tee-Object -FilePath sim-result.log
    if($LASTEXITCODE -ne 0) { throw 'RTL regression failed' }
    [ordered]@{
        passed=$true
        input_hashes=$inputHashes
        log_sha256=(Get-FileHash -Algorithm SHA256 -LiteralPath sim-result.log).Hash.ToLowerInvariant()
    } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath sim-validation.json -Encoding utf8
} finally {
    $env:VERILATOR_ROOT=$previousVerilatorRoot
    Pop-Location
}
