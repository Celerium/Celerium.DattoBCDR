<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-DeviceInventoryExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Creates an inventory of every Datto BCDR device & its protected assets

.DESCRIPTION
    The Invoke-DeviceInventoryExample script creates an inventory of every Datto BCDR device,
    the number of assets (agents & shares) each device protects, & the number of open alerts

    Every request is a read-only GET request

    The base URI & API keys can be defined with the parameters, the Add-DattoBCDRBaseURI &
    Add-DattoBCDRAPIKey cmdlets, a saved configuration (Export-DattoBCDRModuleSettings), or the
    DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables

.PARAMETER BaseUri
    The base URI of the Datto API

    By default the base URI that is already defined is used, otherwise https://api.datto.com

.PARAMETER ApiKeyPublic
    The Datto API public key

.PARAMETER ApiKeySecret
    The Datto API secret key as a SecureString

.PARAMETER SerialNumber
    Only creates an inventory of the defined device

.PARAMETER Path
    Saves the inventory to the defined CSV file

.EXAMPLE
    .\Invoke-DeviceInventoryExample.ps1

    Returns an inventory of every device using the base URI & API keys that are already defined

.EXAMPLE
    .\Invoke-DeviceInventoryExample.ps1 -ApiKeyPublic '12345' -ApiKeySecret (Read-Host -AsSecureString) -Path .\DeviceInventory.csv -Verbose

    Returns an inventory of every device & saves it to a CSV file

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://github.com/Celerium/Celerium.DattoBCDR

#>

#Requires -Version 5.1
<# #Requires -Modules @{ ModuleName='Celerium.DattoBCDR'; ModuleVersion='2.0.0' } #>

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$BaseUri,

        [Parameter()]
        [string]$ApiKeyPublic,

        [Parameter()]
        [securestring]$ApiKeySecret,

        [Parameter()]
        [string]$SerialNumber,

        [Parameter()]
        [string]$Path
    )

#EndRegion  [ Parameters ]

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/3) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    Import-Module Celerium.DattoBCDR -MinimumVersion 2.0.0 -Verbose:$false

    try {

        if ($BaseUri) { Add-DattoBCDRBaseURI -BaseURI $BaseUri }
        elseif (-not (Get-DattoBCDRBaseURI -WarningAction SilentlyContinue)) { Add-DattoBCDRBaseURI }

        if ($ApiKeyPublic -and $ApiKeySecret) { Add-DattoBCDRAPIKey -ApiKeyPublic $ApiKeyPublic -ApiKeySecretSecureString $ApiKeySecret }

        if ((Test-DattoBCDRAPIKey -ErrorAction Stop).StatusCode -ne 200) {
            throw "The Datto base uri or API keys are not correct. Run Add-DattoBCDRBaseURI & Add-DattoBCDRAPIKey to set them"
        }

    }
    catch {
        Write-Error $_
        exit 1
    }

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting devices"

#Region     [ Devices ]

    $Devices = if ($SerialNumber) { @(Get-DattoBCDRDevice -SerialNumber $SerialNumber) }
               else { @(Get-DattoBCDRDevice -AllResults) }

#EndRegion  [ Devices ]

    Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Building the inventory of [ $($Devices.Count) ] devices"

#Region     [ Inventory ]

    $Inventory = foreach ($Device in $Devices) {

        $Assets = @(Get-DattoBCDRAsset -SerialNumber $Device.serialNumber -AllResults)
        $Alerts = @(Get-DattoBCDRAlert -SerialNumber $Device.serialNumber -AllResults)

        [PSCustomObject]@{
            Organization    = $Device.organizationName
            Name            = $Device.name
            SerialNumber    = $Device.serialNumber
            Model           = $Device.model
            LastSeen        = $Device.lastSeenDate
            Hidden          = $Device.hidden
            ServicePlan     = $Device.servicePlan
            Agents          = @($Assets | Where-Object { $_.type -eq 'agent' }).Count
            Shares          = @($Assets | Where-Object { $_.type -eq 'share' }).Count
            Alerts          = $Alerts.Count
            LocalUsed       = "$($Device.localStorageUsed.size) $($Device.localStorageUsed.units)".Trim()
            OffsiteUsed     = "$($Device.offsiteStorageUsed.size) $($Device.offsiteStorageUsed.units)".Trim()
        }

    }

#EndRegion  [ Inventory ]

    Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Done, found [ $(@($Inventory).Count) ] devices"

#Region     [ Output ]

    if ($Path) { $Inventory | Export-Csv -Path $Path -NoTypeInformation }

    $Inventory

#EndRegion  [ Output ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
