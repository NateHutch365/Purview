# Microsoft 365 Advanced Auditing – Service Plan Report

This repository contains a PowerShell script that reports **per-user enablement of Microsoft 365 Advanced Auditing (Audit Premium)** by querying Microsoft Graph.

The script is designed to help administrators and security consultants validate:

* Which users have a licence that *includes* Advanced Auditing
* Whether the Advanced Auditing service plan is *enabled or disabled* per user

This is particularly useful when validating Microsoft 365 E5 deployments, audit readiness, and compliance posture.

---

## What the Script Does

At a high level, the script:

* Enumerates all users in the Microsoft 365 tenant
* Retrieves assigned licence details for each user
* Checks for the **`M365_ADVANCED_AUDITING`** service plan
* Determines whether the service plan is:

  * Available via an assigned SKU
  * Enabled or disabled at the user level
* Exports the results to a CSV file for further analysis

> ⚠️ **Important**
>
> This script validates **licence entitlement and service plan state only**. It does **not** confirm that premium audit events are actively being generated or retained. Workload-level auditing (Exchange, SharePoint, Entra, etc.) must be validated separately.

---

## Output Columns Explained

The CSV output contains the following key columns:

| Column                    | Description                                                        |
| ------------------------- | ------------------------------------------------------------------ |
| `DisplayName`             | User display name                                                  |
| `UserPrincipalName`       | User UPN                                                           |
| `HasAdvancedAuditingPlan` | `True` if the assigned licence SKU includes Advanced Auditing      |
| `ProvisioningStatus`      | `Success` = enabled, `Disabled` = turned off, blank = not licensed |
| `SourceSku`               | Licence SKU providing the service plan (e.g. E5)                   |

### How to Interpret Results

| HasAdvancedAuditingPlan | ProvisioningStatus | Meaning                                  |
| ----------------------- | ------------------ | ---------------------------------------- |
| `True`                  | `Success`          | Licensed and enabled (expected state)    |
| `True`                  | `Disabled`         | Licensed but disabled (misconfiguration) |
| `False`                 | *(blank)*          | Not licensed for Advanced Auditing       |

<img width="1821" height="325" alt="image" src="https://github.com/user-attachments/assets/07bcf314-c41f-4fca-8270-25231d242b88" />

---

## Prerequisites

### Roles

One of the following Entra ID roles is required:

* Global Administrator
* Global Reader
* Security Reader

### Microsoft Graph Permissions

Delegated permissions:

* `User.Read.All`
* `Directory.Read.All`

### PowerShell Modules

* Microsoft.Graph PowerShell SDK

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
```

---

## Usage

1. Clone or download this repository
2. Open PowerShell
3. Connect to Microsoft Graph when prompted
4. Run the script

The CSV output path is **hard-coded** in the script:

```powershell
C:\Temp\M365-AdvancedAuditing-ServicePlan-Report.csv
```

Ensure the directory exists before running the script.

---

## Limitations & Gotchas

* This script does **not** validate tenant-level audit configuration
* It does **not** confirm mailbox or workload audit events
* Service plan names may change over time; using the ServicePlanId GUID is more resilient for long-term tooling

---

## Author

**Nathan Hutchinson**

* Website: [https://natehutchinson.co.uk](https://natehutchinson.co.uk)
* GitHub: [https://github.com/NateHutch365](https://github.com/NateHutch365)

---

## Licence

This project is provided as-is, without warranty. You are free to use, modify, and adapt it for internal or customer-facing engagements.
