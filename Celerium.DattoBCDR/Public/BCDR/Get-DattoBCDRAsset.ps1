function Get-DattoBCDRAsset {
<#
    .SYNOPSIS
        Get assets (agents and shares) for a given device / Get an asset(s)(agent or share) for a specific volume on a device

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset endpoint (Get assets (agents and shares) for a given device)

        If your API key is restricted to an organization, the device must belong to it.

        Parameter set [ ById ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint (Get an asset(s)(agent or share) for a specific volume on a device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER VolumeName
        Name of the protected volume. (The content of the 'volume' field when calling '/v1/bcdr/device/{serialNumber}/asset')

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset endpoint

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/asset endpoint

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/asset endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -VolumeName 'C'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    [Alias('Get-DattoBCDRVolume')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$VolumeName,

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
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/$([System.Uri]::EscapeDataString($VolumeName))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber', 'VolumeName'
            }
            default {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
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
