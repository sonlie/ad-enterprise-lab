# =========================================
# Active Directory Bulk User Creation
# Project: Active Directory Enterprise Lab
# =========================================

Import-Module ActiveDirectory -ErrorAction Stop

# Configuration
$CSVPath = "C:\AD-Lab\Data\users.csv"
$Domain = "corp.local"
$BaseOU = "OU=Corp, DC=corp, DC=local"

# Read CSV
$Users = Import-Csv -Path $CSVPath

# Temporary password for lab accounts
$Password = Read-Host "Enter temporary password" -AsSecureString

foreach ($User in $Users) {
	$FirstName = $User.FirstName.Trim()
	$LastName = $User.LastName.Trim()
	$UserName = $User.UserName.Trim()
	$Department = $User.Department.Trim()
	$OU = $User.OU.Trim()

	$FullName = "$FirstName $LastName"
	$OUPath = "OU=$OU, $BaseOU"

	# Check if user already exists
	$ExistingUser = Get-ADUser -Filter {
		SamAccountName -eq $Username
	}

	if ($ExistingUser) {
		Write-Warning "User $Username already exists. Skipping."
		continue
	}

	# Verify target OU exists
	try {
	    Get-ADOrganizationalUnit -Identity $OUPath -ErrorAction Stop | Out-Null }

	catch {
	    Write-Warning "OU not found: $OUPath. Skipping $Username."
	    continue }

	# Create AD user
	try {
	    New-ADUser -Name $Fullname -GivenName $FirstName -Surname $LastName -SamAccountName $Username -UserPrincipalName "$Username@Domain" -Department $Department -Path $OUPath -AccountPassword $Password -Enabled $true -ChangePasswordAtLogon $true -ErrorAction Stop

	    Write-Host "Created: $Username" -ForegroundColor Green }
	catch {
	    Write-Warning "Failed to create $Username : $_" }
	}

Write-Host "Bulk user creation completed."