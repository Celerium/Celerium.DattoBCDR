---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: BCDR
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAsset.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRAsset
---

# Get-DattoBCDRAsset

## SYNOPSIS

Get assets (agents and shares) for a given device / Get an asset(s)(agent or share) for a specific volume on a device

## SYNTAX

### List (Default)

```
Get-DattoBCDRAsset [-SerialNumber] <string> [-Page <long>] [-PerPage <long>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

### ById

```
Get-DattoBCDRAsset [-SerialNumber] <string> [-VolumeName] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-DattoBCDRVolume

## DESCRIPTION

Parameter set [ List ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset endpoint (Get assets (agents and shares) for a given device)

If your API key is restricted to an organization, the device must belong to it.

Parameter set [ ById ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint (Get an asset(s)(agent or share) for a specific volume on a device)

If your API key is restricted to an organization, the device must belong to it.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1'
```

Returns the result of the /v1/bcdr/device/{serialNumber}/asset endpoint

### EXAMPLE 2

```powershell
Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10
```

Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/asset endpoint

### EXAMPLE 3

```powershell
Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -AllResults
```

Returns every item from the /v1/bcdr/device/{serialNumber}/asset endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -VolumeName 'C'
```

Returns the result of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

When PerPage is not defined 500 items are requested with each page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Page

Defines the page number to return

Default value: 1

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -PerPage

Defines the number of items to return with each page

Default value: 25

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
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
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: List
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
- Name: ById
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

Endpoint : GET /v1/bcdr/device/{serialNumber}/asset
Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAsset.html)
