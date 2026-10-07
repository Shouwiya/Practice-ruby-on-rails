$ErrorActionPreference = 'Stop'
$rubyCommand = Get-Command ruby -ErrorAction SilentlyContinue
if ($rubyCommand) {
  $rubyExe = $rubyCommand.Source
} elseif (Test-Path -LiteralPath 'D:\OmarDev\tools\Ruby34\bin\ruby.exe') {
  $rubyExe = 'D:\OmarDev\tools\Ruby34\bin\ruby.exe'
} else {
  throw 'Ruby is not on PATH. Open a terminal with Ruby available.'
}
$env:PATH = (Split-Path -Parent $rubyExe) + ';' + $env:PATH
& $rubyExe (Join-Path $PSScriptRoot 'rspec_after_edit.rb')
exit $LASTEXITCODE
