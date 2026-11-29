<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Test-DattoBCDRAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Test-DattoBCDRAPIKey function

.DESCRIPTION
    Pester tests for the Test-DattoBCDRAPIKey function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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
    Add-FakeHttpException
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiKeys') {

    Context "[ $CommandName ] testing function" {

        It "Writes an error when the base uri or API keys are not set" {
            Remove-DattoBCDRAPIKey -WarningAction SilentlyContinue
            Remove-DattoBCDRBaseURI -WarningAction SilentlyContinue
            Test-DattoBCDRAPIKey -ErrorVariable testError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
        }

        It "Makes a single GET request to the /v1/bcdr/device endpoint with basic authentication & returns the status" {
            Add-DattoBCDRBaseURI -BaseUri 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public' -ApiKeySecret 'secret'

            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            $Result = Test-DattoBCDRAPIKey
            $Result.StatusCode | Should -Be 200
            $Result.URI | Should -Be 'https://api.example.org/v1/bcdr/device?_perPage=1'

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri -eq 'https://api.example.org/v1/bcdr/device?_perPage=1' -and $Headers['Authorization'] -eq ('Basic ' + [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes('public:secret')))
            }
        }

        It "Returns the status code when the request fails" {
            Add-DattoBCDRBaseURI -BaseUri 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public' -ApiKeySecret 'secret'

            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Unauthorized')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw $Ex
            }

            $Result = Test-DattoBCDRAPIKey
            $Result.StatusCode | Should -Be 401
            $Result.Method | Should -Be 'GET'
        }

        It "Allows a custom base uri" {
            Add-DattoBCDRBaseURI -BaseUri 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public' -ApiKeySecret 'secret'

            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            (Test-DattoBCDRAPIKey -BaseUri 'https://custom.example.org/').URI | Should -Be 'https://custom.example.org/v1/bcdr/device?_perPage=1'
        }

    }

}
