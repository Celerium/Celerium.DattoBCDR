function Set-DattoBCDRDTCBandwidth {
<#
    .SYNOPSIS
        Update the bandwidth settings for a single direct-to-cloud agent

    .DESCRIPTION
        The Set-DattoBCDRDTCBandwidth cmdlet invokes the PUT method of the /v1/dtc/agent/{agentUuid}/bandwidth endpoint (Update the bandwidth settings for a single direct-to-cloud agent)

        This is a write function. It changes data in Datto. Use -WhatIf to see the request without sending it

    .PARAMETER AgentUuid
        The UUID of the agent

    .PARAMETER MaximumBandwidthInBits
        The maximum bandwidth the agent can use in bits per second, $null removes the limit

    .PARAMETER MaximumThrottledBandwidthInBits
        The maximum bandwidth the agent can use while it is throttled in bits per second, $null removes the limit

    .PARAMETER PauseWhileMetered
        Whether the backups of the agent are paused while the agent uses a metered connection

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Set-DattoBCDRDTCBandwidth -AgentUuid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v1/dtc/agent/{agentUuid}/bandwidth endpoint without sending it

    .NOTES
        Endpoint : PUT /v1/dtc/agent/{agentUuid}/bandwidth

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Set-DattoBCDRDTCBandwidth.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [string]$AgentUuid,

        [Parameter(Mandatory = $false)]
        [System.Nullable[int64]]$MaximumBandwidthInBits,

        [Parameter(Mandatory = $false)]
        [System.Nullable[int64]]$MaximumThrottledBandwidthInBits,

        [Parameter(Mandatory = $false)]
        [bool]$PauseWhileMetered,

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

        $ResourceUri = "/v1/dtc/agent/$([System.Uri]::EscapeDataString($AgentUuid))/bandwidth"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'AgentUuid', 'MaximumBandwidthInBits', 'MaximumThrottledBandwidthInBits', 'PauseWhileMetered'
        if ($PSBoundParameters.ContainsKey('MaximumBandwidthInBits')) { $HasData = $true; $RequestData['maximumBandwidthInBits'] = $MaximumBandwidthInBits }
        if ($PSBoundParameters.ContainsKey('MaximumThrottledBandwidthInBits')) { $HasData = $true; $RequestData['maximumThrottledBandwidthInBits'] = $MaximumThrottledBandwidthInBits }
        if ($PSBoundParameters.ContainsKey('PauseWhileMetered')) { $HasData = $true; $RequestData['pauseWhileMetered'] = $PauseWhileMetered }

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
