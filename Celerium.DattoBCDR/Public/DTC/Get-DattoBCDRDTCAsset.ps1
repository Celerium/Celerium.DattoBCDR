function Get-DattoBCDRDTCAsset {
<#
    .SYNOPSIS
        Get details for direct-to-cloud assets / Get further details for a specific direct-to-cloud asset

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/assets endpoint (Get details for direct-to-cloud assets)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ ById ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint (Get further details for a specific direct-to-cloud asset)

    .PARAMETER ClientId
        The ID of the client to filter by

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AssetUuid
        The UUID of the asset

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCAsset

        Returns the result of the /v1/dtc/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCAsset -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/dtc/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCAsset -AllResults

        Returns every item from the /v1/dtc/assets endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRDTCAsset -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint

    .NOTES
        Endpoint : GET /v1/dtc/assets
        Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$AssetUuid,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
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
            'ById' {
                $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets/$([System.Uri]::EscapeDataString($AssetUuid))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId', 'AssetUuid'
            }
            default {
                $ResourceUri = "/v1/dtc/assets"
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
