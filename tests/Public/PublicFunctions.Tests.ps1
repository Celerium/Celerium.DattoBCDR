<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for every generated public function

.DESCRIPTION
    Pester tests that verify every endpoint in the endpoints.csv file has a public function
    and that each function calls the expected endpoint with the expected method

    Invoke-DattoBCDRRequest is mocked in every test, & Invoke-WebRequest is mocked to throw, so
    no real API calls are ever made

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

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName    = (Get-Item -Path $PSCommandPath).Name

    $EndpointData       = Get-TestEndpointData
    $Implemented        = $EndpointData.Implemented

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Mock Invoke-DattoBCDRRequest -ModuleName $ModuleName { }
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

    $ModulePath         = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $EndpointData       = Get-TestEndpointData

    $SpecPath           = Get-TestSpecPath
    $Spec               = if ($SpecPath) { Get-Content -Path $SpecPath -Raw | ConvertFrom-Json } else { $null }

    function Get-TestQueryName {
        # Returns the API names of the query parameters of an endpoint in the spec
        param ([string]$Path, [string]$Method)

        $Operation = $Spec.paths.$Path.($Method.ToLowerInvariant())
        foreach ($Parameter in @($Operation.parameters)) {
            if ($Parameter.'$ref') {
                $Name = $Parameter.'$ref' -replace '^#/components/parameters/', ''
                $Parameter = $Spec.components.parameters.$Name
            }
            if ($Parameter.in -eq 'query') { $Parameter.name }
        }
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Has a function for every endpoint" {
            $EndpointData.NotImplemented.Count | Should -Be 0
            $EndpointData.Implemented.Count | Should -BeGreaterOrEqual 22
        }

        It "Tracks the GET & PUT methods" {
            $EndpointData.Implemented.httpMethod | Select-Object -Unique | Should -Contain 'GET'
            $EndpointData.Implemented.httpMethod | Select-Object -Unique | Should -Contain 'PUT'
        }

        It "Combines endpoints into one function with parameter sets" {
            $Combined = $EndpointData.Implemented | Group-Object { $_.functionName } | Where-Object { $_.Count -gt 1 }
            $Combined.Name | Should -Contain 'Get-DattoBCDRDevice'
            $Combined.Name | Should -Contain 'Get-DattoBCDRAgent'
            $Combined.Name | Should -Contain 'Get-DattoBCDRAsset'
            $Combined.Name | Should -Contain 'Get-DattoBCDRDTCAsset'
            foreach ($Group in $Combined) { $Group.Group.parameterSet | Should -Contain 'List' }
        }

        It "Exports a function for every tracked function" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in ($EndpointData.Implemented.functionName | Select-Object -Unique)) { $Exported | Should -Contain $Function }
        }

        It "Tracks every other exported function as Internal" {
            $Tracked = $EndpointData.Implemented.functionName
            $Other = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -notin $Tracked }
            foreach ($Function in $Other) { $EndpointData.Internal.Function | Should -Contain $Function }
        }

        It "Marks the write endpoints" {
            @($EndpointData.Implemented | Where-Object { $_.isWrite }).functionName | Sort-Object | Should -Be @('Set-DattoBCDRDTCBandwidth', 'Set-DattoBCDRSaaSBulkSeatChange')
        }

        It "Marks the endpoints that return binary data" {
            @($EndpointData.Implemented | Where-Object { $_.isBinary }).functionName | Sort-Object | Should -Be @('Get-DattoBCDRAssetScreenshot', 'Get-DattoBCDRDTCAssetScreenshot')
        }

        It "Uses Get- for GET, New- for POST, Set- for PUT\PATCH, & Remove- for DELETE" {
            $Bad = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function -and -not (
                ($_.Method -eq 'GET' -and $_.Function -like 'Get-*') -or
                ($_.Method -eq 'POST' -and $_.Function -like 'New-*') -or
                ($_.Method -in 'PUT', 'PATCH' -and $_.Function -like 'Set-*') -or
                ($_.Method -eq 'DELETE' -and $_.Function -like 'Remove-*')
            ) }
            $Bad | Should -BeNullOrEmpty
        }

        It "Tracks every endpoint of the spec" {
            if (-not $Spec) { Set-ItResult -Skipped -Because 'the spec was not found in the docs folder'; return }

            $Expected = foreach ($Path in $Spec.paths.PSObject.Properties) { foreach ($Method in $Path.Value.PSObject.Properties.Name) { if ($Method -in 'get', 'post', 'put', 'patch', 'delete', 'head') { "$($Method.ToUpper()) $($Path.Name)" } } }
            $Tracked  = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" }
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

    }

    Context "[ <functionName> ] <httpMethod> <endpointUri>" -ForEach $Implemented {

        It "[ <functionName> ] is exported by the module" {
            Get-Command -Name $FunctionName -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "[ <functionName> ] calls the endpoint with the expected request" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -match $PathPattern -and $ResourceURI -notmatch '[{}]'
            }
        }

        It "[ <functionName> ] sends every query parameter of the endpoint & nothing else" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet -All
            if ($IsWrite) { $Parameters.Confirm = $false }

            $ExpectedNames = (@(Get-TestQueryName -Path $EndpointUri -Method $HttpMethod) | Sort-Object) -join ','

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (@($UriFilter.Keys) | Sort-Object) -join ',' -eq $ExpectedNames }
        }

        It "[ <functionName> ] has a -Raw parameter" {
            (Get-Command -Name $FunctionName -Module $ModuleName).Parameters.Keys | Should -Contain 'Raw'
        }

        It "[ <functionName> ] does not send anything with -WhatIf" -Skip:(-not $IsWrite) {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet

            & $FunctionName @Parameters -WhatIf > $null

            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $ModuleName ] behavior" {

        It "Passes -AllResults to the request & requests the maximum page size" {
            Get-DattoBCDRDevice -AllResults > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $AllResults -eq $true -and $UriFilter['_perPage'] -eq 500 }
        }

        It "Keeps the page size defined by -PerPage with -AllResults" {
            Get-DattoBCDRDevice -AllResults -PerPage 50 > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['_perPage'] -eq 50 }
        }

        It "Sends -Page & -PerPage as _page & _perPage" {
            Get-DattoBCDRDevice -Page 2 -PerPage 10 > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter['_page'] -eq 2 -and $UriFilter['_perPage'] -eq 10 -and $UriFilter.Count -eq 2
            }
        }

        It "Passes -Raw to the request" {
            Get-DattoBCDRDevice -Raw > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Raw -eq $true }
        }

        It "Only has -AllResults on functions that return pages" {
            (Get-Command -Name Get-DattoBCDRDevice).Parameters.Keys | Should -Contain 'AllResults'
            (Get-Command -Name Get-DattoBCDRDTCStoragePool).Parameters.Keys | Should -Not -Contain 'AllResults'
            (Get-Command -Name Get-DattoBCDRSaaSDomain).Parameters.Keys | Should -Not -Contain 'AllResults'
        }

        It "Lists the devices when no serial number is used" {
            Get-DattoBCDRDevice -ShowHiddenDevices 0 > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device' -and $UriFilter['showHiddenDevices'] -eq 0 }
        }

        It "Gets a single device when the serial number is used" {
            Get-DattoBCDRDevice -SerialNumber 'ABC123' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device/ABC123' }
        }

        It "Gets every agent or the agents of a device with Get-DattoBCDRAgent" {
            Get-DattoBCDRAgent > $null
            Get-DattoBCDRAgent -SerialNumber 'ABC123' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/agent' }
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device/ABC123/asset/agent' }
        }

        It "Filters the direct-to-cloud assets by client or gets a single asset" {
            Get-DattoBCDRDTCAsset -ClientId 5 > $null
            Get-DattoBCDRDTCAsset -ClientId 5 -AssetUuid 'abc' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/dtc/assets' -and $UriFilter['clientId'] -eq 5 }
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/dtc/5/assets/abc' -and $UriFilter.Count -eq 0 }
        }

        It "Keeps the name of the 1.x Get-DattoBCDRVolume function as an alias" {
            (Get-Alias -Name Get-DattoBCDRVolume).ResolvedCommandName | Should -Be 'Get-DattoBCDRAsset'
            Get-DattoBCDRVolume -SerialNumber 'ABC123' -VolumeName 'C' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device/ABC123/asset/C' }
        }

        It "Does not allow the list & single item parameters to be mixed" {
            { Get-DattoBCDRDevice -SerialNumber 'ABC123' -AllResults } | Should -Throw
        }

        It "Escapes path parameters" {
            Get-DattoBCDRDevice -SerialNumber 'a/b c' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device/a%2Fb%20c' }
        }

        It "Accepts the path parameter from the pipeline by property name" {
            [PSCustomObject]@{ serialNumber = 'ABC123' } | Get-DattoBCDRAlert > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/bcdr/device/ABC123/alert' }
        }

        It "Sends an array query parameter" {
            Get-DattoBCDRSaaSSeat -SaasCustomerId 1 -SeatType 'User', 'Site' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v1/saas/1/seats' -and ($UriFilter['seatType'] -join ',') -eq 'User,Site' }
        }

        It "Passes -OutFile to the request of a screenshot function" {
            Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123' -VolumeName 'C' -OutFile 'screenshot.png' > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/v1/bcdr/device/ABC123/asset/C/screenshot/latest' -and $OutFile -eq 'screenshot.png' -and $UriFilter.Count -eq 0
            }
        }

        It "Sends the bandwidth settings as a JSON body" {
            Set-DattoBCDRDTCBandwidth -AgentUuid 'abc' -PauseWhileMetered $false -MaximumBandwidthInBits 5242880 -Confirm:$false > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/v1/dtc/agent/abc/bandwidth' -and $Data['pauseWhileMetered'] -eq $false -and
                $Data['pauseWhileMetered'] -is [bool] -and $Data['maximumBandwidthInBits'] -eq 5242880 -and -not $Data.ContainsKey('maximumThrottledBandwidthInBits')
            }
        }

        It "Sends a null bandwidth limit to remove the limit" {
            Set-DattoBCDRDTCBandwidth -AgentUuid 'abc' -MaximumBandwidthInBits $null -Confirm:$false > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Data.ContainsKey('maximumBandwidthInBits') -and $null -eq $Data['maximumBandwidthInBits']
            }
        }

        It "Sends the bulk seat change as a JSON body" {
            Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 1 -ExternalSubscriptionId 'sub' -SeatType 'User' -ActionType 'License' -Ids 'a', 'b' -Confirm:$false > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/v1/saas/1/sub/bulkSeatChange' -and $Data['seat_type'] -eq 'User' -and
                $Data['action_type'] -eq 'License' -and ($Data['ids'] -join ',') -eq 'a,b' -and $UriFilter.Count -eq 0
            }
        }

        It "Keeps the 1.x -RemoteId parameter name as an alias" {
            Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 1 -ExternalSubscriptionId 'sub' -SeatType 'User' -ActionType 'Pause' -RemoteId 'a' -Confirm:$false > $null
            Should -Invoke Invoke-DattoBCDRRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { ($Data['ids'] -join ',') -eq 'a' }
        }

        It "Validates the allowed values of a body property" {
            { Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 1 -ExternalSubscriptionId 'sub' -SeatType 'NotValid' -ActionType 'License' -Ids 'a' -Confirm:$false } | Should -Throw
        }

    }

    Context "[ $ModuleName ] write function wiring" {

        BeforeAll {
            $WriteNames     = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
            $ReadNames      = @($EndpointData.Implemented | Where-Object { -not $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
        }

        It "Every write function asks for confirmation (SupportsShouldProcess & ConfirmImpact High)" {
            $WriteNames.Count | Should -BeGreaterThan 0
            $Bad = foreach ($Name in $WriteNames) {
                $Binding = (Get-Command -Name $Name -Module $ModuleName).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
                if (-not $Binding.SupportsShouldProcess -or $Binding.ConfirmImpact -ne 'High') { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every write function uses ShouldProcess before it sends a request" {
            $Bad = foreach ($Name in $WriteNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                $Should = $Definition.IndexOf('$PSCmdlet.ShouldProcess(')
                $Send   = $Definition.IndexOf('Invoke-DattoBCDRRequest @InvokeParams')
                if ($Should -lt 0 -or $Send -lt $Should) { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every read function only sends GET requests" {
            $Bad = foreach ($Name in $ReadNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                if ($Definition -notmatch "Method\s*=\s*'GET'" -or $Definition -match "ShouldProcess") { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every alias points to an exported function" {
            $Aliases = (Get-Module -Name $ModuleName).ExportedAliases
            foreach ($Name in $Aliases.Keys) { (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Aliases[$Name].ReferencedCommand.Name }
        }

    }

}

Describe "Testing that nothing in the repository sends a write request automatically with [ $PesterTestName ]" -Tag @('public', 'writeSafety') {

    BeforeAll {

        $WriteFunctions = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)

        $RootPath   = Get-TestRootPath
        $Scripts    = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'examples') -Filter '*.ps1' -File -Recurse) + @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'tests\Live') -Filter '*.ps1' -File)

        $ModuleFiles = @(Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1' -Recurse)

    }

    It "The example scripts & the live tests do not call a write function" {
        $Scripts.Count | Should -BeGreaterThan 2
        $Calls = foreach ($Script in $Scripts) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($Script.FullName, [ref]$null, [ref]$null)
            $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ -in $WriteFunctions }
        }
        $Calls | Should -BeNullOrEmpty
    }

    It "Only the request & test functions call the web cmdlets" {
        $Callers = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Calls = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -in 'Invoke-WebRequest', 'Invoke-RestMethod', 'Invoke-Expression', 'iex' }, $true)
            if ($Calls) { $File.Name }
        }

        if ($BuildTarget -eq 'built') { $Callers | Should -Be "$ModuleName.psm1" }
        else { $Callers | Sort-Object | Should -Be @('Invoke-DattoBCDRRequest.ps1', 'Test-DattoBCDRAPIKey.ps1') }
    }

    It "The only function that sends a request that is not a GET request is Invoke-DattoBCDRRequest" {
        $Hits = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Hashtables = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.HashtableAst] }, $true)
            foreach ($Hashtable in $Hashtables) {
                foreach ($Pair in $Hashtable.KeyValuePairs) {
                    if ($Pair.Item1.Extent.Text.Trim('"', "'") -eq 'Method') {
                        $Value = $Pair.Item2.Extent.Text.Trim().Trim('"', "'")
                        if ($Value -notin 'GET', 'POST', 'PUT', 'PATCH', 'DELETE', '$Method') { "$($File.Name)=$Value" }
                    }
                }
            }
        }
        $Hits | Should -BeNullOrEmpty
    }

}
