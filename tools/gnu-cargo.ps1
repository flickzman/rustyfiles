# Laptop only (no MSVC Build Tools): runs cargo with the gnu toolchain and llvm-mingw, as peaceful-borg's cargo-build.ps1 does.
#   .\tools\gnu-cargo.ps1 check -p rf-app
#   .\tools\gnu-cargo.ps1 build --release -p rf-app --bin rustyfiles
$mingw = Join-Path $env:USERPROFILE 'Documents\UT\llvm-mingw'
$bin = Get-ChildItem $mingw -Directory -Filter 'llvm-mingw-*' | Sort-Object Name -Descending | Select-Object -First 1
if (-not $bin) { throw "llvm-mingw not found in $mingw" }
$env:PATH = (Join-Path $bin.FullName 'bin') + ';' + $env:PATH
$env:RUSTFLAGS = '-L ' + (Join-Path $mingw 'stubs')
$env:CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER = 'x86_64-w64-mingw32-clang'
$env:CC_x86_64_pc_windows_gnu = 'x86_64-w64-mingw32-clang'
$env:CXX_x86_64_pc_windows_gnu = 'x86_64-w64-mingw32-clang++'
$env:AR_x86_64_pc_windows_gnu = 'llvm-ar'
Set-Location (Split-Path $PSScriptRoot)
cargo +stable-x86_64-pc-windows-gnu @args
exit $LASTEXITCODE
