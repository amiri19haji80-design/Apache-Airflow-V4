Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead((Get-ChildItem "C:\Users\h95527\Downloads\Interactions 2.0*.tdsx" | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName)
$entry = $zip.Entries | Where-Object { $_.FullName -like "*.tds" }
$reader = New-Object System.IO.StreamReader($entry.Open())
$reader.ReadToEnd() -split "`n" | Select-String "<filter |<groupfilter "
$reader.Close(); $zip.Dispose()