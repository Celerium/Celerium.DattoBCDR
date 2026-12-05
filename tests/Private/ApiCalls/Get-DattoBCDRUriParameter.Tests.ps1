<#
.NOTES
    Copyright 1990-2025 Celerium

    NAME: Get-DattoBCDRUriParameter.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Get-DattoBCDRUriParameter function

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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] parameter filtering" {

        It "Removes common parameters & module switches" {
            $Bound = @{ Limit = 10; Verbose = $true; Debug = $true; ErrorAction = 'Stop'; AllResults = $true; Raw = $true; WhatIf = $true }
            $Result = Get-DattoBCDRUriParameter -BoundParameter $Bound
            $Result.Keys | Should -Be @('limit')
        }

        It "Removes excluded parameters" {
            $Result = Get-DattoBCDRUriParameter -BoundParameter @{ AccountId = '1'; Limit = 10 } -Exclude 'AccountId'
            $Result.Keys | Should -Not -Contain 'accountId'
            $Result.Limit | Should -Be 10
        }

        It "Lowercases the first letter of PascalCase parameters to match the API name" {
            $Result = Get-DattoBCDRUriParameter -BoundParameter @{ Filter = '{}'; PageSize = 5 }
            ($Result.Keys | Sort-Object) -join ',' | Should -BeExactly 'filter,pageSize'
        }

        It "Maps renamed parameters to the API name" {
            $Result = Get-DattoBCDRUriParameter -BoundParameter @{ AgentTypeFilter = 'windows' } -NameMap @{ AgentTypeFilter = 'agentType' }
            $Result.Keys | Should -Contain 'agentType'
            $Result.Keys | Should -Not -Contain 'agentTypeFilter'
        }

        It "Returns an empty hashtable when nothing is left" {
            $Result = Get-DattoBCDRUriParameter -BoundParameter @{ Verbose = $true }
            $Result | Should -BeOfType [hashtable]
            $Result.Count | Should -Be 0
        }

    }

}
