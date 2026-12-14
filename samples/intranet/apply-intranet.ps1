<#
  Registers the Cedar Ridge theme and the intranet site design, then applies it to a site.
  Sample by Rozie Built (roziebuilt.com). Review before running in a client tenant.

  Needs: SharePoint Online Management Shell (Install-Module Microsoft.Online.SharePoint.PowerShell)
         and the SharePoint Administrator role.
  Run:   ./apply-intranet.ps1 -AdminUrl https://contoso-admin.sharepoint.com -SiteUrl https://contoso.sharepoint.com/sites/intranet
#>
param(
  [Parameter(Mandatory)] [string] $AdminUrl,
  [Parameter(Mandatory)] [string] $SiteUrl
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Connect-SPOService -Url $AdminUrl

# 1. Theme (shows under Change the look > Themes > From your organization)
$theme = Get-Content "$here/theme-cedar-ridge.json" -Raw | ConvertFrom-Json
$palette = @{}
$theme.palette.PSObject.Properties | ForEach-Object { $palette[$_.Name] = $_.Value }
Add-SPOTheme -Identity $theme.name -Palette $palette -IsInverted $false -Overwrite

# 2. Site script and site design (communication site template = 68)
$script = Add-SPOSiteScript -Title "Cedar Ridge intranet" -Content (Get-Content "$here/site-script.json" -Raw)
$design = Add-SPOSiteDesign -Title "Cedar Ridge intranet" -WebTemplate "68" -SiteScripts $script.Id `
          -Description "Theme, regional settings, Announcements, Policies and Quick Links"

# 3. Apply to the existing site
Invoke-SPOSiteDesign -Identity $design.Id -WebUrl $SiteUrl
Write-Host "Applied '$($design.Title)' to $SiteUrl" -ForegroundColor Green
