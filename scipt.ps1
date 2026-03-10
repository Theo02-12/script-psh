# Chemin du fichier
$fichier = "$env:USERPROFILE\Desktop\infos_machine.csv"

# Si le fichier n'existe pas, créer l'en-tête
if (!(Test-Path $fichier)) {
    "Machine;Utilisateur;DateHeure;IP;RAM_GB; Disques" | Out-File $fichier
}

# Informations
$machine = $env:COMPUTERNAME
$user = $env:USERNAME
$date = Get-Date

$ip = (Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike "127.*" } |
    Select-Object -First 1 -ExpandProperty IPAddress)

$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)

# Informations disques
$disques = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $taille = [math]::Round($_.Size / 1GB, 2)
    $libre = [math]::Round($_.FreeSpace / 1GB, 2)
    "$($_.DeviceID) $libre/$taille GB"
}

$disques = $disques -join " | "

# Ligne de données
$ligne = "$machine;$user;$date;$ip;$ram GB; $disques"

# Ajout dans le fichier
Add-Content $fichier $ligne