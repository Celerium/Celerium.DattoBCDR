---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: DTC
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCRMMTemplate.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRDTCRMMTemplate
---

# Get-DattoBCDRDTCRMMTemplate

## SYNOPSIS

Get RMM templates

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRDTCRMMTemplate [[-ClientId] <string>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRDTCRMMTemplate cmdlet invokes the GET method of the /v1/dtc/rmm-templates endpoint (Get RMM templates)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRDTCRMMTemplate
```

Returns the result of the /v1/dtc/rmm-templates endpoint

## PARAMETERS

### -ClientId

client ID to specify by

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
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

## OUTPUTS

## NOTES

Endpoint : GET /v1/dtc/rmm-templates


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCRMMTemplate.html)
