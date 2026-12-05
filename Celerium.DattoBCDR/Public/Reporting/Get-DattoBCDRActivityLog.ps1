function Get-DattoBCDRActivityLog {
<#
    .SYNOPSIS
        Gets a filtered list of activity logs ordered by date

    .DESCRIPTION
        The Get-DattoBCDRActivityLog cmdlet invokes the GET method of the /v1/report/activity-log endpoint (Gets a filtered list of activity logs ordered by date)

        Results are filtered if your API key is restricted to an organization.

    .PARAMETER ClientName
        A client name with which to do a partial/prefix match

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER Since
        The number of days (unless overridden with sinceUnits), up until now, for which to produce logs

        Default value: 1

    .PARAMETER SinceUnits
        The units to use for the since filter

        Default value: days

        Allowed values:
        'days', 'hours', 'minutes'

    .PARAMETER Target
        A comma-separated array of targetType:targetId tuples

    .PARAMETER TargetType
        The type of target for which to find activity logs

    .PARAMETER User
        A username with which to do a partial/prefix match

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRActivityLog

        Returns the result of the /v1/report/activity-log endpoint

    .EXAMPLE
        Get-DattoBCDRActivityLog -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/report/activity-log endpoint

    .EXAMPLE
        Get-DattoBCDRActivityLog -AllResults

        Returns every item from the /v1/report/activity-log endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/report/activity-log

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Reporting/Get-DattoBCDRActivityLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ClientName,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
        [int64]$Since,

        [Parameter(Mandatory = $false)]
        [ValidateSet('days', 'hours', 'minutes')]
        [string]$SinceUnits,

        [Parameter(Mandatory = $false)]
        [string[]]$Target,

        [Parameter(Mandatory = $false)]
        [string]$TargetType,

        [Parameter(Mandatory = $false)]
        [string]$User,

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

        $ResourceUri = "/v1/report/activity-log"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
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
