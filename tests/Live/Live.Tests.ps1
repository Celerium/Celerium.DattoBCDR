<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real Datto BCDR API

.DESCRIPTION
    Pester tests that make real GET requests against the Datto BCDR API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    all of the following environment variables are set:

        DATTOBCDR_API_KEY_PUBLIC    A Datto API public key
        DATTOBCDR_API_KEY_SECRET    A Datto API secret key
        DATTOBCDR_BASE_URI          Optional, by default https://api.datto.com is used

    Every request is a read-only GET request, no write function is ever called. Tests that need
    data (a device, an asset, a SaaS customer, etc.) are skipped when the account does not have any

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.DattoBCDR',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]($env:DATTOBCDR_API_KEY_PUBLIC -and $env:DATTOBCDR_API_KEY_SECRET)
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if ($env:DATTOBCDR_API_KEY_PUBLIC -and $env:DATTOBCDR_API_KEY_SECRET) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment
        if (-not $env:DATTOBCDR_BASE_URI) { Add-DattoBCDRBaseURI }

        # Data used by the tests that need an existing item, $null when the account does not have any
        $FirstDevice    = Get-DattoBCDRDevice -PerPage 1 | Select-Object -First 1
        $FirstAsset     = if ($FirstDevice) { Get-DattoBCDRAsset -SerialNumber $FirstDevice.serialNumber | Select-Object -First 1 }
        $FirstDomain    = Get-DattoBCDRSaaSDomain | Select-Object -First 1
        $FirstDTCAsset  = Get-DattoBCDRDTCAsset -PerPage 1 | Select-Object -First 1

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Authentication" {

        It "Test-DattoBCDRAPIKey returns a 200 status code" {
            (Test-DattoBCDRAPIKey).StatusCode | Should -Be 200
        }

        It "Rejects an invalid API key with a 401 status code" {
            $Saved = Get-DattoBCDRAPIKey -AsPlainText
            try {
                Add-DattoBCDRAPIKey -ApiKeyPublic 'invalid' -ApiKeySecret 'invalid'
                { Get-DattoBCDRDevice -PerPage 1 -WarningAction SilentlyContinue } | Should -Throw '*401*'
            }
            finally { Add-DattoBCDRAPIKey -ApiKeyPublic $Saved.PublicKey -ApiKeySecret $Saved.SecretKey }
        }

    }

    Context "BCDR" {

        It "Get-DattoBCDRDevice returns the requested page size" {
            $Devices = @(Get-DattoBCDRDevice -PerPage 2)
            $Devices.Count | Should -BeLessOrEqual 2
            if ($Devices.Count) { $Devices[0].serialNumber | Should -Not -BeNullOrEmpty }
        }

        It "Get-DattoBCDRDevice -Raw returns the pagination" {
            $Response = Get-DattoBCDRDevice -PerPage 1 -Raw
            $Response.PSObject.Properties.Name | Should -Contain 'pagination'
            $Response.PSObject.Properties.Name | Should -Contain 'items'
        }

        It "Get-DattoBCDRDevice -AllResults returns every device" {
            $Total  = (Get-DattoBCDRDevice -PerPage 1 -Raw).pagination.count
            $All    = @(Get-DattoBCDRDevice -AllResults -PerPage 50)
            $All.Count | Should -Be $Total
            @($All.serialNumber | Select-Object -Unique).Count | Should -Be $Total
        }

        It "Get-DattoBCDRDevice gets a single device" {
            if (-not $FirstDevice) { Set-ItResult -Skipped -Because 'the account does not have a device'; return }
            (Get-DattoBCDRDevice -SerialNumber $FirstDevice.serialNumber).serialNumber | Should -Be $FirstDevice.serialNumber
        }

        It "Gets the assets, agents, shares, alerts, & VM restores of a device" {
            if (-not $FirstDevice) { Set-ItResult -Skipped -Because 'the account does not have a device'; return }
            { Get-DattoBCDRAsset -SerialNumber $FirstDevice.serialNumber -AllResults } | Should -Not -Throw
            { Get-DattoBCDRAgent -SerialNumber $FirstDevice.serialNumber } | Should -Not -Throw
            { Get-DattoBCDRShare -SerialNumber $FirstDevice.serialNumber } | Should -Not -Throw
            { Get-DattoBCDRAlert -SerialNumber $FirstDevice.serialNumber } | Should -Not -Throw
            { Get-DattoBCDRVMRestore -SerialNumber $FirstDevice.serialNumber } | Should -Not -Throw
        }

        It "Get-DattoBCDRAsset gets the asset of a volume" {
            if (-not $FirstAsset -or -not $FirstAsset.volume) { Set-ItResult -Skipped -Because 'the account does not have an asset with a volume'; return }
            $Asset = @(Get-DattoBCDRAsset -SerialNumber $FirstDevice.serialNumber -VolumeName $FirstAsset.volume)
            $Asset.Count | Should -BeGreaterThan 0
        }

        It "Get-DattoBCDRAgent -AllResults returns the clients & their agents" {
            { Get-DattoBCDRAgent -AllResults } | Should -Not -Throw
        }

    }

    Context "Direct-to-Cloud" {

        It "Get-DattoBCDRDTCAsset -AllResults returns every asset" {
            $Total  = (Get-DattoBCDRDTCAsset -PerPage 1 -Raw).pagination.count
            @(Get-DattoBCDRDTCAsset -AllResults).Count | Should -Be $Total
        }

        It "Get-DattoBCDRDTCAsset gets a single asset" {
            if (-not $FirstDTCAsset -or -not $FirstDTCAsset.assetUuid -or -not $FirstDTCAsset.organizationId) { Set-ItResult -Skipped -Because 'the account does not have a direct-to-cloud asset'; return }
            { Get-DattoBCDRDTCAsset -ClientId $FirstDTCAsset.organizationId -AssetUuid $FirstDTCAsset.assetUuid } | Should -Not -Throw
        }

        It "Get-DattoBCDRDTCStoragePool & Get-DattoBCDRDTCRMMTemplate return without an error" {
            { Get-DattoBCDRDTCStoragePool } | Should -Not -Throw
            { Get-DattoBCDRDTCRMMTemplate } | Should -Not -Throw
        }

    }

    Context "SaaS Protection & Reporting" {

        It "Get-DattoBCDRSaaSDomain returns the protected domains" {
            { Get-DattoBCDRSaaSDomain } | Should -Not -Throw
        }

        It "Get-DattoBCDRSaaSSeat & Get-DattoBCDRSaaSApplication return the data of a customer" {
            if (-not $FirstDomain) { Set-ItResult -Skipped -Because 'the account does not have a SaaS Protection customer'; return }
            { Get-DattoBCDRSaaSSeat -SaasCustomerId $FirstDomain.saasCustomerId -SeatType 'User' } | Should -Not -Throw
            { Get-DattoBCDRSaaSApplication -SaasCustomerId $FirstDomain.saasCustomerId } | Should -Not -Throw
        }

        It "Get-DattoBCDRActivityLog returns the activity log of the last day" {
            { Get-DattoBCDRActivityLog -Since 1 -SinceUnits 'days' -PerPage 5 } | Should -Not -Throw
        }

    }

}
