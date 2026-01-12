<#
.SYNOPSIS
    Reports per-user enablement of Microsoft 365 Advanced Auditing (Audit Premium).

.DESCRIPTION
    This script queries Microsoft Graph to enumerate all member users (guests excluded) in the tenant and
    evaluates whether the Microsoft 365 Advanced Auditing service plan
    (M365_ADVANCED_AUDITING) is:
      - Available to the user via an assigned licence (SKU capability)
      - Enabled or disabled at the service plan level

    The output is exported to a CSV file and can be used to validate licence
    assignment, detect misconfigurations (e.g. E5 assigned but Audit Premium disabled),
    and support security or compliance assessments.

    NOTE:
    This script validates licence entitlement and service plan state only.
    It does NOT confirm that premium audit events are being generated or retained.
    Workload-level auditing must be validated separately.

.VERSION
    1.0

.REQUIRED ROLE / PERMISSIONS
    One of the following is required:
      - Global Reader
      - Global Administrator
      - Security Reader

    Microsoft Graph delegated permissions:
      - User.Read.All
      - Directory.Read.All

.AUTHOR
    Nathan Hutchinson

.WEBSITE
    https://natehutchinson.co.uk

.GITHUB
    https://github.com/NateHutch365
#>

# Requires: Microsoft.Graph PowerShell SDK
Connect-MgGraph -Scopes "User.Read.All","Directory.Read.All"

# Service plan name for Microsoft 365 Advanced Auditing (Audit Premium)
$targetPlan = "M365_ADVANCED_AUDITING"

# HARD-CODED CSV OUTPUT PATH
$csvPath = "C:\Temp\M365-AdvancedAuditing-ServicePlan-Report.csv"

# Get only Member users (exclude Guests)
$users = Get-MgUser -All -Property "id,displayName,userPrincipalName,userType" |
         Where-Object { $_.UserType -eq "Member" }

$report = foreach ($u in $users) {
    $licenseDetails = Get-MgUserLicenseDetail -UserId $u.Id

    # Flatten service plans across all assigned SKUs
    $servicePlans = $licenseDetails | ForEach-Object { $_.ServicePlans }

    $advancedAuditPlan = $servicePlans |
        Where-Object { $_.ServicePlanName -eq $targetPlan }

    [pscustomobject]@{
        DisplayName             = $u.DisplayName
        UserPrincipalName       = $u.UserPrincipalName
        HasAdvancedAuditingPlan = [bool]$advancedAuditPlan
        ProvisioningStatus      = ($advancedAuditPlan |
                                    Select-Object -ExpandProperty ProvisioningStatus -First 1)
        SourceSku               = ($licenseDetails |
                                    Where-Object {
                                        $_.ServicePlans.ServicePlanName -contains $targetPlan
                                    } |
                                    Select-Object -ExpandProperty SkuPartNumber -First 1)
    }
}

$report | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "Export complete: $csvPath" -ForegroundColor Green
Write-Host "Rows written (members only): $($report.Count)"