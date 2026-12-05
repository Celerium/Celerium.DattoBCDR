<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-DattoBCDRAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-DattoBCDRAPIKey, Get-DattoBCDRAPIKey, & Remove-DattoBCDRAPIKey functions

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

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-DattoBCDRAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-DattoBCDRAPIKey ] testing function" {

        It "Should have an alias of [ Set-DattoBCDRAPIKey ]" {
            Get-Alias -Name Set-DattoBCDRAPIKey | Should -Not -BeNullOrEmpty
        }

        It "Stores the public key as plain text & the secret key as a SecureString" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'secret123'
            $Key = Get-DattoBCDRAPIKey
            $Key.PublicKey | Should -BeExactly 'public123'
            $Key.SecretKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Should accept the secret key from the pipeline" {
            'secret123' | Add-DattoBCDRAPIKey -ApiKeyPublic 'public123'
            (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'secret123'
        }

        It "Should accept the keys by position" {
            Add-DattoBCDRAPIKey 'public123' 'secret123'
            $Key = Get-DattoBCDRAPIKey -AsPlainText
            $Key.PublicKey | Should -Be 'public123'
            $Key.SecretKey | Should -Be 'secret123'
        }

        It "Should accept a SecureString secret key" {
            $Secure = ConvertTo-SecureString 'secure123' -AsPlainText -Force
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecretSecureString $Secure
            (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'secure123'
        }

        It "Prompts for the secret key when none is provided" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted' -AsPlainText -Force }
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123'
            (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'prompted'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requires the public key" {
            (Get-Command -Name Add-DattoBCDRAPIKey).Parameters['ApiKeyPublic'].Attributes.Mandatory | Should -Contain $true
        }

        It "Replaces existing keys" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public1' -ApiKeySecret 'first'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public2' -ApiKeySecret 'second'
            $Key = Get-DattoBCDRAPIKey -AsPlainText
            $Key.PublicKey | Should -Be 'public2'
            $Key.SecretKey | Should -Be 'second'
        }

    }

    Context "[ Get-DattoBCDRAPIKey ] testing function" {

        It "Warns when no keys are set" {
            Get-DattoBCDRAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the secret key as a SecureString by default" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'secret123'
            (Get-DattoBCDRAPIKey).SecretKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Returns plain text with -AsPlainText" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'secret123'
            $Key = Get-DattoBCDRAPIKey -AsPlainText
            $Key.PublicKey | Should -BeExactly 'public123'
            $Key.SecretKey | Should -BeExactly 'secret123'
        }

    }

    Context "[ Remove-DattoBCDRAPIKey ] testing function" {

        It "Removes both keys" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'secret123'
            Remove-DattoBCDRAPIKey
            Get-DattoBCDRAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name DattoBCDRModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name DattoBCDRModuleApiSecretKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-DattoBCDRAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'secret123'
            Remove-DattoBCDRAPIKey -WhatIf
            (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'secret123'
        }

    }

}
