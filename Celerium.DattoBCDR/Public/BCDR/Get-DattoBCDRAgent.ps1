function Get-DattoBCDRAgent {
<#
    .SYNOPSIS
        Returns a list of your clients (organizations) and their respective agents / Get agents for a given device

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/agent endpoint (Returns a list of your clients (organizations) and their respective agents)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ BySerialNumber ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint (Get agents for a given device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAgent

        Returns the result of the /v1/bcdr/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -AllResults

        Returns every item from the /v1/bcdr/agent endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/asset/agent endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/agent
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/agent

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAgent.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'BySerialNumber')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'BySerialNumber')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'BySerialNumber')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'BySerialNumber' {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/agent"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page' }
            }
            default {
                $ResourceUri = "/v1/bcdr/agent"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
