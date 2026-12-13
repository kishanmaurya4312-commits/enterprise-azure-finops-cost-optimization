<#
.SYNOPSIS
    Automates non-production Azure VM shutdown/startup and identifies orphaned disks, unattached NICs, and idle Public IPs.
.PARAMETER Action
    "Stop" or "Start" for VMs tagged AutoShutdown=true and Environment in (dev, uat, qa).
.PARAMETER WhatIfCleanup
    Dry-run mode for unused resource cleanup reporting.
#>
param(
    [ValidateSet("Stop", "Start", "AuditOrphans")]
    [string]$Action = "AuditOrphans",
    [switch]$WhatIfCleanup = $true
)

Import-Module Az.Compute -ErrorAction SilentlyContinue
Import-Module Az.Network -ErrorAction SilentlyContinue

if ($Action -in @("Stop", "Start")) {
    $nonProdEnvs = @("dev", "uat", "qa", "preprod")
    $vms = Get-AzVM -Status | Where-Object {
        $_.Tags["AutoShutdown"] -eq "true" -and
        $nonProdEnvs -contains ($_.Tags["Environment"] -as [string]).ToLower()
    }

    foreach ($vm in $vms) {
        if ($Action -eq "Stop" -and $vm.PowerState -eq "VM running") {
            Write-Output "Deallocating non-prod VM: $($vm.Name) ($($vm.ResourceGroupName))"
            Stop-AzVM -ResourceGroupName $vm.ResourceGroupName -Name $vm.Name -Force -NoWait | Out-Null
        }
        elseif ($Action -eq "Start" -and $vm.PowerState -ne "VM running") {
            Write-Output "Starting non-prod VM: $($vm.Name) ($($vm.ResourceGroupName))"
            Start-AzVM -ResourceGroupName $vm.ResourceGroupName -Name $vm.Name -NoWait | Out-Null
        }
    }
}

Write-Output "=== Orphaned Resource FinOps Audit ==="
$unattachedDisks = Get-AzDisk | Where-Object { $null -eq $_.ManagedBy }
$unattachedNics  = Get-AzNetworkInterface | Where-Object { $null -eq $_.VirtualMachine }
$idlePublicIps   = Get-AzPublicIpAddress | Where-Object { $null -eq $_.IpConfiguration }

Write-Output ("Unattached Managed Disks: {0}" -f $unattachedDisks.Count)
Write-Output ("Unattached NICs         : {0}" -f $unattachedNics.Count)
Write-Output ("Unassociated Public IPs : {0}" -f $idlePublicIps.Count)

if (-not $WhatIfCleanup) {
    foreach ($disk in $unattachedDisks) {
        Write-Output "Removing orphaned disk: $($disk.Name)"
        Remove-AzDisk -ResourceGroupName $disk.ResourceGroupName -DiskName $disk.Name -Force | Out-Null
    }
}
