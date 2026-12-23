$dir = "C:\Users\h95527\tableau_i20"
New-Item -ItemType Directory -Path $dir -Force | Out-Null
Copy-Item "C:\Users\h95527\Downloads\Interactions 2.0.tdsx" "$dir\interactions_2_0.tdsx"






Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead("C:\Users\h95527\Downloads\Interactions.tdsx")
$zip.Entries | Select-Object FullName, Length
$tds = @($zip.Entries | Where-Object { $_.FullName -like "*.tds" })
if ($tds.Count -eq 1) {
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($tds[0], "C:\Users\h95527\tableau_i20\interactions_1_0.tds", $false)
    "OK: extracted $($tds[0].FullName)"
} else {
    "STOP: found $($tds.Count) .tds files"
}
$zip.Dispose()




Get-ChildItem C:\Users\h95527\tableau_i20 | Select-Object Name, Length
(Get-Content C:\Users\h95527\tableau_i20\interactions_1_0.tds | Measure-Object -Line).Lines




