function Get-DattoBCDRAlert {
<#
    .SYNOPSIS
        Get alerts for a given device

    .DESCRIPTION
        The Get-DattoBCDRAlert cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/alert endpoint (Get alerts for a given device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAlert -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/alert endpoint

    .EXAMPLE
        Get-DattoBCDRAlert -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/alert endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/alert

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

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

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/alert"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page' }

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
