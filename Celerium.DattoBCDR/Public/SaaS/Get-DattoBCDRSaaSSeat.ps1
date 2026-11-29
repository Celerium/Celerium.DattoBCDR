function Get-DattoBCDRSaaSSeat {
<#
    .SYNOPSIS
        Get SaaS Protection seats data for the given customer

    .DESCRIPTION
        The Get-DattoBCDRSaaSSeat cmdlet invokes the GET method of the /v1/saas/{saasCustomerId}/seats endpoint (Get SaaS Protection seats data for the given customer)

        If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

    .PARAMETER SaasCustomerId
        The ID of the SaaS Protection customer

    .PARAMETER SeatType
        Type of a seat or comma-separate list of seat types to filter for in the query

        Allowed values:
        'User', 'Site', 'TeamSite', 'SharedMailbox', 'Team', 'SharedDrive'

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRSaaSSeat -SaasCustomerId 12345

        Returns the result of the /v1/saas/{saasCustomerId}/seats endpoint

    .NOTES
        Endpoint : GET /v1/saas/{saasCustomerId}/seats

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSSeat.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$SaasCustomerId,

        [Parameter(Mandatory = $false)]
        [ValidateSet('User', 'Site', 'TeamSite', 'SharedMailbox', 'Team', 'SharedDrive')]
        [string[]]$SeatType,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/saas/$([System.Uri]::EscapeDataString($SaasCustomerId))/seats"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SaasCustomerId'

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
