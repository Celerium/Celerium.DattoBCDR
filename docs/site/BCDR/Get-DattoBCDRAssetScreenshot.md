---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: BCDR
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAssetScreenshot.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRAssetScreenshot
---

# Get-DattoBCDRAssetScreenshot

## SYNOPSIS

Get the latest screenshot binary image data for a specific volume on a device

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRAssetScreenshot [-SerialNumber] <string> [-VolumeName] <string> [-OutFile <string>]
 [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRAssetScreenshot cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific volume on a device)

Returns the binary image data (PNG format) of the latest screenshot for the specified device and volume.
If your API key is restricted to an organization, the device must belong to it.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C'
```

Returns the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint as a byte array

### EXAMPLE 2

```powershell
Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C' -OutFile '.\screenshot.jpg'
```

Saves the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint to a file

## PARAMETERS

### -OutFile

Saves the image to the defined file & returns the file object

When not defined the image is returned as a byte array

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full API response (pagination & data) instead of only the data

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SerialNumber

Device's serial number

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -VolumeName

Name of the protected volume.
(The content of the 'volume' field when calling '/v1/bcdr/device/{serialNumber}/asset')

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAssetScreenshot.html)
