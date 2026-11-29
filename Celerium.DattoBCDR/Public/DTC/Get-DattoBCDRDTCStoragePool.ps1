function Get-DattoBCDRDTCStoragePool {
<#
    .SYNOPSIS
        Get storage pool usage by pool name

    .DESCRIPTION
        The Get-DattoBCDRDTCStoragePool cmdlet invokes the GET method of the /v1/dtc/storage-pool endpoint (Get storage pool usage by pool name)

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCStoragePool

        Returns the result of the /v1/dtc/storage-pool endpoint

    .NOTES
        Endpoint : GET /v1/dtc/storage-pool

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCStoragePool.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/storage-pool"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
