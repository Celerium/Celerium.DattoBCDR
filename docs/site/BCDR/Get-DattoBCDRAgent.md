---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: BCDR
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAgent.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRAgent
---

# Get-DattoBCDRAgent

## SYNOPSIS

Returns a list of your clients (organizations) and their respective agents / Get agents for a given device

## SYNTAX

### List (Default)

```
Get-DattoBCDRAgent [-Page <long>] [-PerPage <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

### BySerialNumber

```
Get-DattoBCDRAgent [-SerialNumber] <string> [-Page <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/agent endpoint (Returns a list of your clients (organizations) and their respective agents)

Results are filtered if your API key is restricted to an organization.

Parameter set [ BySerialNumber ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint (Get agents for a given device)

If your API key is restricted to an organization, the device must belong to it.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRAgent
```

Returns the result of the /v1/bcdr/agent endpoint

### EXAMPLE 2

```powershell
Get-DattoBCDRAgent -Page 2 -PerPage 10
```

Returns the second page of 10 items from the /v1/bcdr/agent endpoint

### EXAMPLE 3

```powershell
Get-DattoBCDRAgent -AllResults
```

Returns every item from the /v1/bcdr/agent endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1'
```

Returns the result of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint

### EXAMPLE 5

```powershell
Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1' -AllResults
```

Returns every item from the /v1/bcdr/device/{serialNumber}/asset/agent endpoint by requesting every page of the results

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
- Name: BySerialNumber
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: BySerialNumber
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: BySerialNumber
  Position: 0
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

Endpoint : GET /v1/bcdr/agent
Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/agent


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAgent.html)
