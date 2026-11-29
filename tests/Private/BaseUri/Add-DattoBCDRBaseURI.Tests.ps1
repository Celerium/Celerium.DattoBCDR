<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-DattoBCDRBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-DattoBCDRBaseURI, Get-DattoBCDRBaseURI, & Remove-DattoBCDRBaseURI functions

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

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

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing the base uri functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-DattoBCDRBaseURI -WarningAction SilentlyContinue
    }

    Context "[ Add-DattoBCDRBaseURI ] testing function" {

        It "Should have an alias of [ Set-DattoBCDRBaseURI ]" {
            Get-Alias -Name Set-DattoBCDRBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Uses https://api.datto.com by default" {
            Add-DattoBCDRBaseURI
            Get-DattoBCDRBaseURI | Should -Be 'https://api.datto.com'
        }

        It "Uses the US data center" {
            Add-DattoBCDRBaseURI -DataCenter US
            Get-DattoBCDRBaseURI | Should -Be 'https://api.datto.com'
        }

        It "Accepts the base uri of the 1.x module versions" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.datto.com/v1'
            Get-DattoBCDRBaseURI | Should -Be 'https://api.datto.com'
        }

        It "Sets the base uri" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
        }

        It "Should accept a value from the pipeline" {
            'https://api.example.org' | Add-DattoBCDRBaseURI
            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
        }

        It "Removes a trailing slash" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org/'
            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
        }

        It "Only keeps the scheme & host" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org/v1/bcdr/device?_perPage=1'
            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
        }

        It "Rejects an invalid uri <_>" -ForEach 'http://api.example.org', 'api.example.org', 'ftp://api.example.org', 'not a uri' {
            { Add-DattoBCDRBaseURI -BaseURI $_ } | Should -Throw '*not valid*'
            Get-DattoBCDRBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-DattoBCDRBaseURI ] testing function" {

        It "Warns when the base uri is not set" {
            Get-DattoBCDRBaseURI -WarningVariable uriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the complete api uri with -AndApiUri" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Get-DattoBCDRBaseURI -AndApiUri | Should -Be 'https://api.example.org/v1'
        }

    }

    Context "[ Remove-DattoBCDRBaseURI ] testing function" {

        It "Removes the base uri" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Remove-DattoBCDRBaseURI
            Get-DattoBCDRBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-DattoBCDRBaseURI -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Remove-DattoBCDRBaseURI -WhatIf
            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
        }

    }

}
