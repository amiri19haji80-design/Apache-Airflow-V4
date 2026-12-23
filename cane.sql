$tabcmd = (Get-ChildItem "C:\Program Files\Tableau", "C:\Program Files (x86)\Tableau" -Recurse -Filter tabcmd.exe -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
$tabcmd


$tok = Read-Host "Token secret"
& $tabcmd login -s https://tableau.cib.echonet -t CI5 --token-name tabcmd-i20 --token-value $tok



$dbp = Read-Host "CH_DATA_FACTORY_RW password"
& $tabcmd publish "C:\Users\h95527\tableau_i20\interactions_2_0_full.tdsx" -n "Interactions 2.0" -r "Interactions 2.0 (Build)" --overwrite --db-username CH_DATA_FACTORY_RW --db-password $dbp --save-db-password