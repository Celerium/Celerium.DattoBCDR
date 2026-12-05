function Set-DattoBCDRSaaSBulkSeatChange {
<#
    .SYNOPSIS
        Bulk seats assignment

    .DESCRIPTION
        The Set-DattoBCDRSaaSBulkSeatChange cmdlet invokes the PUT method of the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint (Bulk seats assignment)

        If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

        This is a write function. It changes data in Datto. Use -WhatIf to see the request without sending it

    .PARAMETER SaasCustomerId
        The ID of the desired SaaS Protection customer

    .PARAMETER ExternalSubscriptionId
        The external subscription ID of the desired customer

    .PARAMETER ActionType
        The action to apply to the seats

        Allowed values:
        'License', 'Unlicense', 'Pause'

    .PARAMETER Ids
        The remote IDs of the seats to change

    .PARAMETER SeatType
        The type of seat to change

        Allowed values:
        'User', 'SharedMailbox', 'Site', 'TeamSite', 'SharedDrive', 'Team'

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 12345 -ExternalSubscriptionId '1234567890' -ActionType 'License' -Ids '1234567890' -SeatType 'User' -WhatIf

        Shows the PUT request to the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint without sending it

    .NOTES
        Endpoint : PUT /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Set-DattoBCDRSaaSBulkSeatChange.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$SaasCustomerId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ExternalSubscriptionId,

        [Parameter(Mandatory = $true)]
        [Alias('action_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('License', 'Unlicense', 'Pause')]
        [string]$ActionType,

        [Parameter(Mandatory = $true)]
        [Alias('RemoteId')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true)]
        [Alias('seat_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'SharedMailbox', 'Site', 'TeamSite', 'SharedDrive', 'Team')]
        [string]$SeatType,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v1/saas/$([System.Uri]::EscapeDataString($SaasCustomerId))/$([System.Uri]::EscapeDataString($ExternalSubscriptionId))/bulkSeatChange"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SaasCustomerId', 'ExternalSubscriptionId', 'ActionType', 'Ids', 'SeatType'
        if ($PSBoundParameters.ContainsKey('ActionType')) { $HasData = $true; $RequestData['action_type'] = $ActionType }
        if ($PSBoundParameters.ContainsKey('Ids')) { $HasData = $true; $RequestData['ids'] = $Ids }
        if ($PSBoundParameters.ContainsKey('SeatType')) { $HasData = $true; $RequestData['seat_type'] = $SeatType }

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-DattoBCDRRequest @InvokeParams
        }

    }

    end {}

}
