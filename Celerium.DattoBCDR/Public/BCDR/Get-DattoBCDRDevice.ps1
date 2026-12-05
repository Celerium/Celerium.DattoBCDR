function Get-DattoBCDRDevice {
<#
    .SYNOPSIS
        Returns a list of your devices / Get device information by serial number

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRDevice cmdlet invokes the GET method of the /v1/bcdr/device endpoint (Returns a list of your devices)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ ById ] - The Get-DattoBCDRDevice cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber} endpoint (Get device information by serial number)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER ShowChildResellerDevices
        Whether child reseller devices should be included in your results

    .PARAMETER ShowHiddenDevices
        Whether hidden devices should be included in your results

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDevice

        Returns the result of the /v1/bcdr/device endpoint

    .EXAMPLE
        Get-DattoBCDRDevice -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device endpoint

    .EXAMPLE
        Get-DattoBCDRDevice -AllResults

        Returns every item from the /v1/bcdr/device endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRDevice -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber} endpoint

    .NOTES
        Endpoint : GET /v1/bcdr/device
        Endpoint : GET /v1/bcdr/device/{serialNumber}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$ShowChildResellerDevices,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$ShowHiddenDevices,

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
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber'
            }
            default {
                $ResourceUri = "/v1/bcdr/device"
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
