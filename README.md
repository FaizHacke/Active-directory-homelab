# Active Directory homelab

Practice isolating DNS, domain membership and policy problems on a private virtual network. This repository provides a build exercise and a read-only client check. It contains no VM images or captured production results.

## Build the lab

| Machine | Role | IPv4 address | DNS server |
|---|---|---|---|
| DC01 | Windows Server with AD DS and DNS | 10.77.0.10/24 | 10.77.0.10 |
| CLIENT01 | Windows 11 Pro domain member | 10.77.0.20/24 | 10.77.0.10 |

1. Connect both VMs to the same isolated virtual switch. Assign names and addresses as listed. Take a clean snapshot.
2. In Server Manager add AD DS and DNS. Promote DC01 to the first controller of a new lab forest named corp.example.test. Store the recovery password outside this repository.
3. Create a Workstations OU, a LabUsers OU, one standard test user and a Helpdesk security group. Join CLIENT01 to the domain, restart it and move its computer object into Workstations.
4. Link a test Group Policy Object to Workstations. Configure a computer-side interactive logon message with a recognizable lab title. Run `gpupdate /force` on the client and verify the applied computer policy in an elevated session with `gpresult /r /scope computer`.
5. Run `.\Test-Lab.ps1` from Windows PowerShell on CLIENT01. The script checks domain membership, DNS service discovery and the machine trust relationship. A successful result does not establish policy application.

## Controlled fault

Record the working client DNS setting. In the isolated client only, point DNS to an unused lab address, clear the DNS cache and repeat the check. Restore 10.77.0.10, clear the cache and retest. Cached sign-in can still work during a DNS failure. Compare the SRV lookup and policy result before considering a domain rejoin.

Record expected and observed results separately. Redact real names and addresses from any evidence you publish.
