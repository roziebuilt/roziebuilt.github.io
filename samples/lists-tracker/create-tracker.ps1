<#
  Creates the "Project Tracker" list with columns, formatting and views.
  Built by Rozie Built (roziebuilt.com) as a sample. Review before running in a client tenant.

  Needs: PowerShell 7 and the PnP.PowerShell module (Install-Module PnP.PowerShell -Scope CurrentUser)
         plus an Entra ID app registration for PnP (pass its client id below).
  Run:   ./create-tracker.ps1 -SiteUrl https://contoso.sharepoint.com/sites/projects -ClientId <app id>
#>
param(
  [Parameter(Mandatory)] [string] $SiteUrl,
  [Parameter(Mandatory)] [string] $ClientId,
  [string] $ListTitle = "Project Tracker"
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive

if (Get-PnPList -Identity $ListTitle -ErrorAction SilentlyContinue) {
  Write-Host "List '$ListTitle' already exists. Nothing created." -ForegroundColor Yellow
  return
}
New-PnPList -Title $ListTitle -Template GenericList -OnQuickLaunch | Out-Null

function Add-Choice($name, $display, [string[]] $choices, $default) {
  $f = Add-PnPField -List $ListTitle -DisplayName $display -InternalName $name -Type Choice -Choices $choices -AddToDefaultView
  if ($default) { Set-PnPField -List $ListTitle -Identity $name -Values @{ DefaultValue = $default } }
}
Add-Choice "Project"  "Project"  @("Warehouse move","Point-of-sale rollout","Website refresh")
Add-Choice "Phase"    "Phase"    @("Plan","Build","Test","Go live")
Add-Choice "Status"   "Status"   @("Not started","In progress","In review","Blocked","Done") "Not started"
Add-Choice "Priority" "Priority" @("High","Medium","Low") "Medium"
Add-PnPField -List $ListTitle -DisplayName "Assigned to"      -InternalName "AssignedTo"      -Type User     -AddToDefaultView | Out-Null
Add-PnPField -List $ListTitle -DisplayName "Start"            -InternalName "Start"           -Type DateTime -AddToDefaultView | Out-Null
Add-PnPField -List $ListTitle -DisplayName "Due"              -InternalName "Due"             -Type DateTime -AddToDefaultView | Out-Null
Add-PnPField -List $ListTitle -DisplayName "Percent complete" -InternalName "PercentComplete" -Type Number   -AddToDefaultView | Out-Null
Add-PnPField -List $ListTitle -DisplayName "Notes"            -InternalName "Notes"           -Type Note | Out-Null
foreach ($d in "Start","Due") { Set-PnPField -List $ListTitle -Identity $d -Values @{ DisplayFormat = 0 } }  # date only
Set-PnPField -List $ListTitle -Identity "Status" -Values @{ Required = $true }
Set-PnPField -List $ListTitle -Identity "Due"    -Values @{ Required = $true }

# Column formatting (JSON files beside this script)
Set-PnPField -List $ListTitle -Identity "Status"          -Values @{ CustomFormatter = (Get-Content "$here/column-format-status.json" -Raw) }
Set-PnPField -List $ListTitle -Identity "Due"             -Values @{ CustomFormatter = (Get-Content "$here/column-format-due-date.json" -Raw) }
Set-PnPField -List $ListTitle -Identity "PercentComplete" -Values @{ CustomFormatter = (Get-Content "$here/column-format-percent.json" -Raw) }

# Views
$fields = @("LinkTitle","Project","Status","Priority","AssignedTo","Due","PercentComplete")
Add-PnPView -List $ListTitle -Title "Open items" -Fields $fields -SetAsDefault `
  -Query "<Where><Neq><FieldRef Name='Status'/><Value Type='Choice'>Done</Value></Neq></Where><OrderBy><FieldRef Name='Due'/></OrderBy>" | Out-Null
Add-PnPView -List $ListTitle -Title "By status" -Fields $fields `
  -Query "<GroupBy Collapse='FALSE'><FieldRef Name='Status'/></GroupBy><OrderBy><FieldRef Name='Due'/></OrderBy>" | Out-Null
Add-PnPView -List $ListTitle -Title "My items" -Fields $fields `
  -Query "<Where><Eq><FieldRef Name='AssignedTo'/><Value Type='Integer'><UserID/></Value></Eq></Where><OrderBy><FieldRef Name='Due'/></OrderBy>" | Out-Null
Add-PnPView -List $ListTitle -Title "Overdue" -Fields $fields `
  -Query "<Where><And><Lt><FieldRef Name='Due'/><Value Type='DateTime'><Today/></Value></Lt><Neq><FieldRef Name='Status'/><Value Type='Choice'>Done</Value></Neq></And></Where><OrderBy><FieldRef Name='Due'/></OrderBy>" | Out-Null

# Row highlight for blocked and overdue items on the default view
$view = Get-PnPView -List $ListTitle -Identity "Open items"
$view.CustomFormatter = (Get-Content "$here/row-format-blocked.json" -Raw)
$view.Update(); Invoke-PnPQuery

Write-Host "Created '$ListTitle' with 4 views and formatting." -ForegroundColor Green
