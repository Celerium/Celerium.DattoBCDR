---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: DTC
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAssetScreenshot.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRDTCAssetScreenshot
---

# Get-DattoBCDRDTCAssetScreenshot

## SYNOPSIS

Get the latest screenshot binary image data for a specific direct-to-cloud asset

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRDTCAssetScreenshot [-ClientId] <long> [-AssetUuid] <string> [-OutFile <string>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRDTCAssetScreenshot cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific direct-to-cloud asset)

Returns the binary image data (JPEG format) of the latest screenshot for the specified client and asset.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'
```

Returns the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint as a byte array

### EXAMPLE 2

```powershell
Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000' -OutFile '.\screenshot.jpg'
```

Saves the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint to a file

## PARAMETERS

### -AssetUuid

The UUID of the asset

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

### -ClientId

The ID of the client

```yaml
Type: System.Int64
DefaultValue: 0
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Int64

{{ Fill in the Description }}

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAssetScreenshot.html)
