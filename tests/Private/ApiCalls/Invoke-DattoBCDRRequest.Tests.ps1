<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-DattoBCDRRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-DattoBCDRRequest function

.DESCRIPTION
    Pester tests for the Invoke-DattoBCDRRequest function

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

    Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
    Add-DattoBCDRAPIKey -ApiKeyPublic 'public' -ApiKeySecret 'secret'

    $ExpectedAuthorization = 'Basic ' + [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes('public:secret'))

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/json; charset=utf-8', [byte[]]$Bytes)
        if (-not $Bytes) { $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Content) }
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new($Bytes)
        }
    }

    function New-PagedResponse {
        # Creates a paged response such as the /v1/bcdr/device endpoint returns
        param ([int]$Page, [int]$TotalPages, [string]$DataName = 'items')
        $Body = [ordered]@{
            pagination  = [ordered]@{ page = $Page; perPage = 2; totalPages = $TotalPages; count = $TotalPages * 2 }
            $DataName   = @( @{ id = "$Page-a" }, @{ id = "$Page-b" } )
        }
        New-FakeResponse -Content ($Body | ConvertTo-Json -Depth 5 -Compress)
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] write requests" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"agentUuid":"1"}' }
        }

        It "Exposes every method" {
            $Attribute = (Get-Command Invoke-DattoBCDRRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET', 'POST', 'PUT', 'PATCH', 'DELETE')
        }

        It "Sends the [ <_> ] method with the body & query string" -ForEach 'POST', 'PUT', 'PATCH', 'DELETE' {
            Invoke-DattoBCDRRequest -Method $_ -ResourceURI '/v1/dtc/agent/1/bandwidth' -UriFilter @{ clientId = 5 } -Data @{ a = 1 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $_ -and "$Uri" -eq 'https://api.example.org/v1/dtc/agent/1/bandwidth?clientId=5' -and $Body -eq '{"a":1}' -and $ContentType -like 'application/json*'
            }
        }

        It "Sends a JSON string body as is" {
            Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -Data '{"x":[1,2]}' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body -eq '{"x":[1,2]}' }
        }

        It "Never retries a write request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -WarningAction SilentlyContinue } | Should -Throw '*503*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Ignores -AllResults for a write request" {
            Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -AllResults > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"serialNumber":"ABC"}' }
        }

        AfterEach {
            Add-DattoBCDRBaseURI -BaseURI 'https://api.example.org'
            Add-DattoBCDRAPIKey -ApiKeyPublic 'public' -ApiKeySecret 'secret'
        }

        It "Throws when the base uri or API keys are not set" {
            Remove-DattoBCDRAPIKey
            { Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' } | Should -Throw '*Add-DattoBCDRAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with basic authentication, the user agent, & the query string" {
            Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -UriFilter @{ _page = 2; _perPage = 10 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq 'https://api.example.org/v1/bcdr/device?_page=2&_perPage=10' -and
                $Headers['Authorization'] -eq $ExpectedAuthorization -and $Headers['Accept'] -eq 'application/json' -and $UserAgent -match '^Celerium.DattoBCDR/'
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-DattoBCDRRequest -ResourceURI 'v1/bcdr/device' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/v1/bcdr/device' }
        }

        It "Sends additional headers but never overwrites the Authorization header" {
            Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -Headers @{ 'X-Test' = '1'; 'Authorization' = 'other' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['X-Test'] -eq '1' -and $Headers['Authorization'] -eq $ExpectedAuthorization
            }
        }

        It "Sends the data parameter as a JSON body" {
            Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -Data @{ pauseWhileMetered = $true } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body -eq '{"pauseWhileMetered":true}' }
        }

        It "Does not store the API keys in the debug variable" {
            Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' > $null
            $DebugValue = Get-Variable -Name 'Invoke_DattoBCDRRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Headers['Authorization'] | Should -Be 'Basic *******'
            ($DebugValue.Headers.Values -join ' ') | Should -Not -Match ([regex]::Escape($ExpectedAuthorization))
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns the items of a paged response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 }
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device'
            @($Result).Count | Should -Be 2
            $Result[0].id | Should -Be '1-a'
        }

        It "Returns the clients of the /v1/bcdr/agent response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 1 -DataName 'clients' }
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/agent'
            @($Result).Count | Should -Be 2
            $Result[1].id | Should -Be '1-b'
        }

        It "Returns the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 }
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -Raw
            $Result.pagination.totalPages | Should -Be 3
            @($Result.items).Count | Should -Be 2
        }

        It "Returns the items of a response that only has an items property" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"items":[{"poolName":"a"},{"poolName":"b"}]}' }
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/dtc/storage-pool').poolName | Should -Be @('a', 'b')
        }

        It "Returns an object response as is" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"serialNumber":"ABC","name":"Device"}' }
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC'
            $Result.serialNumber | Should -Be 'ABC'
            $Result.name | Should -Be 'Device'
        }

        It "Returns the items of an array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"saasCustomerId":1},{"saasCustomerId":2}]' }
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/saas/domains').saasCustomerId | Should -Be @(1, 2)
        }

        It "Returns an array response with one item" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"saasCustomerId":1}]' }
            $Result = @(Invoke-DattoBCDRRequest -ResourceURI '/v1/saas/domains')
            $Result.Count | Should -Be 1
            $Result[0].saasCustomerId | Should -Be 1
        }

        It "Returns nothing for an empty array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[]' }
            Invoke-DattoBCDRRequest -ResourceURI '/v1/saas/domains' | Should -BeNullOrEmpty
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            $Result = Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth'
            $Result | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It "Returns text responses as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            Invoke-DattoBCDRRequest -ResourceURI '/v1/example' | Should -Be 'OK'
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"name":"Caf' + [char]0x00E9 + '"}') -ContentType 'application/json' }
            (Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC').name | Should -Be ('Caf' + [char]0x00E9)
        }

        It "Returns binary data as a byte array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Bytes ([byte[]](137, 80, 78, 71)) -ContentType 'image/png' }
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC/asset/C/screenshot/latest'
            $Result.GetType().Name | Should -Be 'Byte[]'
            $Result.Count | Should -Be 4
        }

        It "Saves the response to a file with -OutFile" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Bytes ([byte[]](137, 80, 78, 71)) -ContentType 'image/png' }
            $OutFile = Join-Path -Path $TestDrive -ChildPath 'screenshot.png'

            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC/asset/C/screenshot/latest' -OutFile $OutFile

            $Result.FullName | Should -Be (Get-Item -LiteralPath $OutFile).FullName
            [System.IO.File]::ReadAllBytes($OutFile) | Should -Be ([byte[]](137, 80, 78, 71))
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Headers['Accept'] -eq '*/*' }
        }

    }

    Context "[ $CommandName ] paging" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Page = if ("$Uri" -match '_page=(\d+)') { [int]$Matches[1] } else { 1 }
                New-PagedResponse -Page $Page -TotalPages 3
            }
        }

        It "Returns only the first page by default" {
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device').Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests every page with -AllResults" {
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -UriFilter @{ _perPage = 2 } -AllResults

            @($Result).Count | Should -Be 6
            $Result.id | Should -Be @('1-a', '1-b', '2-a', '2-b', '3-a', '3-b')
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            foreach ($Page in 1..3) {
                Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "https://api.example.org/v1/bcdr/device?_page=$Page&_perPage=2" }
            }
        }

        It "Starts at the _page query parameter" {
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -UriFilter @{ _page = 2 } -AllResults).Count | Should -Be 4
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Returns every item & the pagination with -AllResults -Raw" {
            $Result = Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -AllResults -Raw
            @($Result.items).Count | Should -Be 6
            $Result.pagination.totalPages | Should -Be 3
            $Result.pagination.count | Should -Be 6
        }

        It "Pages the clients of the /v1/bcdr/agent response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Page = if ("$Uri" -match '_page=(\d+)') { [int]$Matches[1] } else { 1 }
                New-PagedResponse -Page $Page -TotalPages 2 -DataName 'clients'
            }
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/agent' -AllResults).Count | Should -Be 4
        }

        It "Stops when the response does not have pagination" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"id":1},{"id":2}]' }
            @(Invoke-DattoBCDRRequest -ResourceURI '/v1/saas/domains' -AllResults).Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when there are no pages" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"pagination":{"page":1,"perPage":25,"totalPages":0,"count":0},"items":[]}' }
            Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -AllResults | Should -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 401; Message = '*401*Unauthorized*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*not found*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('unavailable')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                    throw $Ex
                }
                New-FakeResponse -Content '{"serialNumber":"ABC"}'
            }

            (Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC' -WarningAction SilentlyContinue).serialNumber | Should -Be 'ABC'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('rate limited')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = 429; Headers = @{ 'Retry-After' = '7' } }
                    throw $Ex
                }
                New-FakeResponse -Content '{"serialNumber":"ABC"}'
            }

            Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device/ABC' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Uses the API error detail in the exception message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Bad Request')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 400; Headers = @{} }
                $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'BadRequest', 'InvalidOperation', $null)
                $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"message":"The since value is not valid"}')
                throw $Record
            }
            { Invoke-DattoBCDRRequest -ResourceURI '/v1/report/activity-log' -WarningAction SilentlyContinue } | Should -Throw '*The since value is not valid*'
        }

    }

}
