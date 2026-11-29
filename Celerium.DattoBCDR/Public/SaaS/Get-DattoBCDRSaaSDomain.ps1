function Get-DattoBCDRSaaSDomain {
<#
    .SYNOPSIS
        Get SaaS Protection data about what domains are being protected

    .DESCRIPTION
        The Get-DattoBCDRSaaSDomain cmdlet invokes the GET method of the /v1/saas/domains endpoint (Get SaaS Protection data about what domains are being protected)

        Results are filtered if your API key is restricted to an organization.

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRSaaSDomain

        Returns the result of the /v1/saas/domains endpoint

    .NOTES
        Endpoint : GET /v1/saas/domains

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSDomain.html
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

        $ResourceUri = "/v1/saas/domains"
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
