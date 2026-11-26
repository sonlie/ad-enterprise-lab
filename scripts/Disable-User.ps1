# ==========================================
# Active Directory Employee Offboarding
# Project: Active Directory Enterprise Lab
# ==========================================

param(
    [Parameter(Mandatory = $true)]
    [string]$Username
)

Import-Module ActiveDirectory -ErrorAction Stop

$DisabledOU = "OU=Disabled Users,OU=Corp,DC=corp,DC=local"
$LogFolder = "C:\AD-Lab\logs"
$LogFile = "$LogFolder\offboarding.log"

# Create log folder if missing
if (-not (Test-Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory -Force |
        Out-Null
}

# Find user
try {
    $User = Get-ADUser -Identity $Username `
        -Properties MemberOf, Enabled `
        -ErrorAction Stop
}
catch {
    Write-Error "User not found: $Username"
    exit 1
}

# Safety check: only process users in Corp OU
$CorpDN = "OU=Corp,DC=corp,DC=local"

if (-not $User.DistinguishedName.EndsWith(
    ",$CorpDN",
    [System.StringComparison]::OrdinalIgnoreCase
)) {
    Write-Error "User is outside Corp OU. Operation cancelled."
    exit 1
}

# Verify destination OU
try {
    Get-ADOrganizationalUnit -Identity $DisabledOU `
        -ErrorAction Stop | Out-Null
}
catch {
    Write-Error "Disabled Users OU does not exist."
    exit 1
}

# Confirm operation
Write-Host "Username: $($User.SamAccountName)"
Write-Host "Current OU: $($User.DistinguishedName)"
Write-Host "Action: Disable, remove group memberships, move to Disabled Users"

$Confirmation = Read-Host "Type YES to confirm"

if ($Confirmation -cne "YES") {
    Write-Host "Operation cancelled."
    return
}

try {
    # Disable account
    Disable-ADAccount -Identity $User `
        -ErrorAction Stop

    Write-Host "Account disabled." -ForegroundColor Green

    # Remove direct group memberships except Domain Users
    foreach ($GroupDN in $User.MemberOf) {
        $Group = Get-ADGroup -Identity $GroupDN -ErrorAction Stop

        if ($Group.SamAccountName -ne "Domain Users") {
            Remove-ADGroupMember `
                -Identity $Group `
                -Members $User `
                -Confirm:$false `
                -ErrorAction Stop

            Write-Host "Removed from: $($Group.Name)"
        }
    }

    # Move user to Disabled Users OU
    Move-ADObject `
        -Identity $User.DistinguishedName `
        -TargetPath $DisabledOU `
        -ErrorAction Stop

    Write-Host "Moved to Disabled Users OU." -ForegroundColor Green

    # Log operation
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Admin = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name

    "$Timestamp | Admin=$Admin | User=$Username | Status=Disabled" |
        Out-File -FilePath $LogFile -Append -Encoding UTF8

    Write-Host "Offboarding completed successfully." -ForegroundColor Green
}
catch {
    Write-Error "Offboarding failed: $_"
}