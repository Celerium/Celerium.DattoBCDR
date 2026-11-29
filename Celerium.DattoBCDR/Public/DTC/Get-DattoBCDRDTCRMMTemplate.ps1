function Get-DattoBCDRDTCRMMTemplate {
<#
    .SYNOPSIS
        Get RMM templates

    .DESCRIPTION
        The Get-DattoBCDRDTCRMMTemplate cmdlet invokes the GET method of the /v1/dtc/rmm-templates endpoint (Get RMM templates)

    .PARAMETER ClientId
        client ID to specify by

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCRMMTemplate

        Returns the result of the /v1/dtc/rmm-templates endpoint

    .NOTES
        Endpoint : GET /v1/dtc/rmm-templates

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCRMMTemplate.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ClientId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/rmm-templates"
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
