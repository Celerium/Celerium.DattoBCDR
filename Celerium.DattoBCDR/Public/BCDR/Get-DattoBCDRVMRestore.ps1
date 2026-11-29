function Get-DattoBCDRVMRestore {
<#
    .SYNOPSIS
        Get device VM restores by serial number

    .DESCRIPTION
        The Get-DattoBCDRVMRestore cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/vm-restores endpoint (Get device VM restores by serial number)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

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
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/vm-restores endpoint

    .EXAMPLE
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/vm-restores endpoint

    .EXAMPLE
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/vm-restores endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/vm-restores

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRVMRestore.html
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

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/vm-restores"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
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
