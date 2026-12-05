param([switch]$CheckApi)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
$previousKey = $env:OPENROUTER_API_KEY
$secretInput = $null
$secretPointer = [IntPtr]::Zero
try {
    if ([string]::IsNullOrWhiteSpace($env:OPENROUTER_API_KEY)) {
        $secretInput = Read-Host 'OpenRouter API anahtari (giris gizli, yapistirip Enter basin)' -AsSecureString
        $secretPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secretInput)
        $env:OPENROUTER_API_KEY = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($secretPointer)
    }
    if ($CheckApi) {
        ruby script/check_api.rb
    } else {
        ruby yenilik.rb
    }
    $resultCode = $LASTEXITCODE
} finally {
    $env:OPENROUTER_API_KEY = $previousKey
    if ($secretPointer -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($secretPointer)
    }
    if ($null -ne $secretInput) { $secretInput.Dispose() }
    Pop-Location
}
exit $resultCode
