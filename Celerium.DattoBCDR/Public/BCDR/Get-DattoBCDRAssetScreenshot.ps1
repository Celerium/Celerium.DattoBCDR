function Get-DattoBCDRAssetScreenshot {
<#
    .SYNOPSIS
        Get the latest screenshot binary image data for a specific volume on a device

    .DESCRIPTION
        The Get-DattoBCDRAssetScreenshot cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific volume on a device)

        Returns the binary image data (PNG format) of the latest screenshot for the specified device and volume. If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER VolumeName
        Name of the protected volume. (The content of the 'volume' field when calling '/v1/bcdr/device/{serialNumber}/asset')

    .PARAMETER OutFile
        Saves the image to the defined file & returns the file object

        When not defined the image is returned as a byte array

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C'

        Returns the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint as a byte array

    .EXAMPLE
        Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C' -OutFile '.\screenshot.jpg'

        Saves the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint to a file

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAssetScreenshot.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$VolumeName,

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

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/$([System.Uri]::EscapeDataString($VolumeName))/screenshot/latest"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber', 'VolumeName'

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
