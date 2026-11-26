param(
    [Parameter(Mandatory=$true)][string]$ConnectionFile,
    [Parameter(Mandatory=$true)][string]$ProcessingFile,
    [Parameter(Mandatory=$true)][string]$ProfileFile,
    [ValidateSet("Все", "WB", "Ozon")][string]$Marketplace = "Все"
)
$ErrorActionPreference = 'Stop'
$connector = $null
$connection = $null
$processing = $null
try {
    foreach ($path in @($ConnectionFile, $ProcessingFile, $ProfileFile)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw 'Required local file is missing.'
        }
    }
    $connectionString = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $ConnectionFile).Path).Trim()
    $connector = New-Object -ComObject V83.COMConnector
    $connection = $connector.Connect($connectionString)
    $processing = $connection.ExternalDataProcessors.Create((Resolve-Path -LiteralPath $ProcessingFile).Path)
    $processing.ВыполнитьПоНастройкам((Resolve-Path -LiteralPath $ProfileFile).Path, $Marketplace, $true)
    exit 0
} catch {
    # Do not echo the connection string, token, or raw COM exception.
    [Console]::Error.WriteLine('WB exchange failed. Check profile directory, preview.xlsx, wb-exchange.log and 1C event log.')
    exit 1
} finally {
    foreach ($comObject in @($processing, $connection, $connector)) {
        if ($null -ne $comObject -and [Runtime.InteropServices.Marshal]::IsComObject($comObject)) {
            [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($comObject)
        }
    }
}
