<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-DattoBCDRModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Import, Get, & Remove DattoBCDRModuleSettings functions

.DESCRIPTION
    Pester tests for the module settings functions

    The SecureString encryption cmdlets are mocked so that the tests behave the same on
    Windows, Linux, & macOS. A real DPAPI round trip is only tested on Windows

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

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.DattoBCDR_Test_$([guid]::NewGuid().ToString('N'))"
}

AfterAll {
    if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Remove-DattoBCDRAPIKey -WarningAction SilentlyContinue
        Remove-DattoBCDRBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-token' -AsPlainText -Force
        }
    }

    Context "[ Export-DattoBCDRModuleSettings ] testing function" {

        It "Throws when the required settings are not set" {
            { Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*not set*'
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Should export successfully" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue
            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & no plain text secret key" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'plain-text-token'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.DattoBCDRModuleBaseUri                | Should -Be 'https://api.example.org'
            $ConfigFile.DattoBCDRModuleBaseUriComplete        | Should -Be 'https://api.example.org/v1'
            $ConfigFile.DattoBCDRModuleApiKey                 | Should -Be 'public123'
            $ConfigFile.DattoBCDRModuleApiSecretKey           | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.DattoBCDRModuleJSONConversionDepth    | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'plain-text-token'
        }

        It "Uses a custom configuration file name" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -DattoBCDRConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "[ Get-DattoBCDRModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath | Should -BeNullOrEmpty
        }

        It "Returns the stored configuration" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath).DattoBCDRModuleBaseUri | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Import-DattoBCDRModuleSettings ] testing function" {

        It "Sets the user agent & JSON depth when there is no configuration file" {
            Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath
            $DattoBCDRModuleUserAgent | Should -Match '^Celerium.DattoBCDR/'
            $DattoBCDRModuleJSONConversionDepth | Should -Be 100
        }

        It "Imports the stored configuration" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-DattoBCDRAPIKey
            Remove-DattoBCDRBaseURI
            Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath

            Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
            (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'restored-token'
            (Get-DattoBCDRAPIKey -AsPlainText).PublicKey | Should -Be 'public123'
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value 'this is not a data file'
            Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningVariable importWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
        }

        It "Uses the environment variables" {
            $SavedBase   = $env:DATTOBCDR_BASE_URI
            $SavedPublic = $env:DATTOBCDR_API_KEY_PUBLIC
            $SavedSecret = $env:DATTOBCDR_API_KEY_SECRET
            try {
                $env:DATTOBCDR_BASE_URI         = 'https://env.example.org/'
                $env:DATTOBCDR_API_KEY_PUBLIC   = 'env-public'
                $env:DATTOBCDR_API_KEY_SECRET   = 'env-secret'
                Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath

                Get-DattoBCDRBaseURI | Should -Be 'https://env.example.org'
                (Get-DattoBCDRAPIKey -AsPlainText).PublicKey | Should -Be 'env-public'
                (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'env-secret'
            }
            finally {
                $env:DATTOBCDR_BASE_URI         = $SavedBase
                $env:DATTOBCDR_API_KEY_PUBLIC   = $SavedPublic
                $env:DATTOBCDR_API_KEY_SECRET   = $SavedSecret
            }
        }

        It "Warns & does not load the keys when only one key environment variable is set" {
            $SavedPublic = $env:DATTOBCDR_API_KEY_PUBLIC
            $SavedSecret = $env:DATTOBCDR_API_KEY_SECRET
            try {
                $env:DATTOBCDR_API_KEY_PUBLIC   = 'env-public'
                $env:DATTOBCDR_API_KEY_SECRET   = $null
                Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningVariable KeyWarning -WarningAction SilentlyContinue

                $KeyWarning | Should -Not -BeNullOrEmpty
                Get-DattoBCDRAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            }
            finally {
                $env:DATTOBCDR_API_KEY_PUBLIC   = $SavedPublic
                $env:DATTOBCDR_API_KEY_SECRET   = $SavedSecret
            }
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Import-DattoBCDRModuleSettings -DattoBCDRConfPath $ExportPath -DattoBCDRConfFile 'config.psd1' } | Should -Not -Throw
        }

        It "Warns when the base uri environment variable is not valid" {
            $SavedBase = $env:DATTOBCDR_BASE_URI
            try {
                $env:DATTOBCDR_BASE_URI = 'http://insecure.example.org'
                Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningVariable envWarning -WarningAction SilentlyContinue
                $EnvWarning | Should -Not -BeNullOrEmpty
                Get-DattoBCDRBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            }
            finally { $env:DATTOBCDR_BASE_URI = $SavedBase }
        }

    }

    Context "[ Remove-DattoBCDRModuleSettings ] testing function" {

        It "Warns when the configuration folder does not exist" {
            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WhatIf
            Test-Path -Path $ExportPath | Should -BeTrue
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-DattoBCDRAPIKey -ModuleName $ModuleName { }
            Mock Remove-DattoBCDRBaseURI -ModuleName $ModuleName { }

            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-DattoBCDRAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-DattoBCDRBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-DattoBCDRAPIKey -ModuleName $ModuleName { }
            Mock Remove-DattoBCDRBaseURI -ModuleName $ModuleName { }

            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-DattoBCDRAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-DattoBCDRBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Removes the configuration folder" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath | Out-Null
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Removes the module variables with -AndVariables" {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret '12345'
            New-Item -Path $ExportPath -ItemType Directory -Force > $null

            Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -AndVariables | Out-Null

            Get-DattoBCDRBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-DattoBCDRAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Remove-DattoBCDRAPIKey -WarningAction SilentlyContinue
        Remove-DattoBCDRBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    }

    It "Encrypts & restores the API secret key without mocks" {
        Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
        Add-DattoBCDRAPIKey -ApiKeyPublic 'public123' -ApiKeySecret 'dpapi-token'

        Export-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath -WarningAction SilentlyContinue
        Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-token'

        Remove-DattoBCDRAPIKey
        Remove-DattoBCDRBaseURI
        Import-DattoBCDRModuleSettings -DattoBCDRConfigPath $ExportPath

        (Get-DattoBCDRAPIKey -AsPlainText).SecretKey | Should -Be 'dpapi-token'
        Get-DattoBCDRBaseURI | Should -Be 'https://api.example.org'
    }

}
