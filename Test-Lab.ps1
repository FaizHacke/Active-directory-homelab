[CmdletBinding()]
param([string]$Domain = 'corp.example.test')
$ErrorActionPreference = 'Stop'
$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.DomainRole -ge 4) { throw 'Run on the member workstation.' }
if (-not $computer.PartOfDomain -or $computer.Domain -ne $Domain) {
    throw "Expected a member of $Domain"
}
$records = @(Resolve-DnsName -Name "_ldap._tcp.dc._msdcs.$Domain" -Type SRV -DnsOnly |
    Where-Object { $_.Type -eq 'SRV' -and $_.NameTarget })
if ($records.Count -eq 0) { throw 'No domain controller SRV records returned.' }
if (-not (Test-ComputerSecureChannel)) { throw 'Machine trust check failed.' }
[pscustomobject]@{
    Domain = $computer.Domain
    Controllers = $records.NameTarget -join ', '
    SecureChannel = $true
}
