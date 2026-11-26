# ==========================================
# Active Directory Security Group Automation
# Project: Active Directory Enterprise Lab
# ==========================================

Import-Module ActiveDirectory -ErrorAction Stop

$CSVPath = "C:\AD-Lab\Data\users.csv"
$BaseOU = "OU=Corp,DC=corp,DC=local"
$GroupOU = "OU=Groups,$BaseOU"

$Departments = @("HR", "IT", "Sales", "Finance")

# Verify CSV exists
if (-not (Test-Path $CSVPath)) {
    throw "CSV file not found: $CSVPath"
}

# Verify Groups OU exists
Get-ADOrganizationalUnit -Identity $GroupOU -ErrorAction Stop |
    Out-Null

# STEP 1: Create security groups
foreach ($Department in $Departments) {

    $GroupName = "GG_$Department"

    $ExistingGroup = Get-ADGroup `
        -Filter "SamAccountName -eq '$GroupName'"

    if (-not $ExistingGroup) {

        New-ADGroup `
            -Name $GroupName `
            -SamAccountName $GroupName `
            -GroupScope Global `
            -GroupCategory Security `
            -Path $GroupOU `
            -ErrorAction Stop

        Write-Host "CREATED GROUP: $GroupName" -ForegroundColor Green
    }
    else {
        Write-Host "GROUP EXISTS: $GroupName" -ForegroundColor Yellow
    }
}

# STEP 2: Read CSV and assign users
$Users = Import-Csv -Path $CSVPath

foreach ($User in $Users) {

    $Username = $User.Username.Trim()
    $Department = $User.Department.Trim()

    if ($Department -notin $Departments) {
        Write-Warning "Invalid department for $Username"
        continue
    }

    $GroupName = "GG_$Department"

    $ADUser = Get-ADUser `
        -Filter "SamAccountName -eq '$Username'"

    if (-not $ADUser) {
        Write-Warning "User not found: $Username"
        continue
    }

    try {
        $IsMember = Get-ADGroupMember -Identity $GroupName |
            Where-Object {
                $_.DistinguishedName -eq $ADUser.DistinguishedName
            }

        if ($IsMember) {
            Write-Host "ALREADY MEMBER: $Username -> $GroupName" `
                -ForegroundColor Yellow
            continue
        }

        Add-ADGroupMember `
            -Identity $GroupName `
            -Members $ADUser `
            -ErrorAction Stop

        Write-Host "ADDED: $Username -> $GroupName" `
            -ForegroundColor Green
    }
    catch {
        Write-Warning "Failed to process ${Username}: $_"
    }
}

Write-Host "Security group automation completed."