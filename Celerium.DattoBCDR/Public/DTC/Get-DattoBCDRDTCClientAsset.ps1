function Get-DattoBCDRDTCClientAsset {
<#
    .SYNOPSIS
        Get all direct-to-cloud assets for a specified client

    .DESCRIPTION
        The Get-DattoBCDRDTCClientAsset cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets endpoint (Get all direct-to-cloud assets for a specified client)

    .PARAMETER ClientId
        The ID of the client

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345

        Returns the result of the /v1/dtc/{clientId}/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345 -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/dtc/{clientId}/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345 -AllResults

        Returns every item from the /v1/dtc/{clientId}/assets endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/dtc/{clientId}/assets

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCClientAsset.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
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

        $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }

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
