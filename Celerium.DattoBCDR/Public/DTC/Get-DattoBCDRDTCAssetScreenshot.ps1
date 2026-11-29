function Get-DattoBCDRDTCAssetScreenshot {
<#
    .SYNOPSIS
        Get the latest screenshot binary image data for a specific direct-to-cloud asset

    .DESCRIPTION
        The Get-DattoBCDRDTCAssetScreenshot cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific direct-to-cloud asset)

        Returns the binary image data (JPEG format) of the latest screenshot for the specified client and asset.

    .PARAMETER ClientId
        The ID of the client

    .PARAMETER AssetUuid
        The UUID of the asset

    .PARAMETER OutFile
        Saves the image to the defined file & returns the file object

        When not defined the image is returned as a byte array

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'

        Returns the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint as a byte array

    .EXAMPLE
        Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000' -OutFile '.\screenshot.jpg'

        Saves the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint to a file

    .NOTES
        Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAssetScreenshot.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$AssetUuid,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutFile,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets/$([System.Uri]::EscapeDataString($AssetUuid))/screenshot/latest"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId', 'AssetUuid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($OutFile) { $InvokeParams.OutFile = $OutFile }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
