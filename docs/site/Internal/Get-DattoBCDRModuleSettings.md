---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRModuleSettings.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRModuleSettings
---

# Get-DattoBCDRModuleSettings

## SYNOPSIS

Gets the saved DattoBCDR configuration settings

## SYNTAX

### Index (Default)

```
Get-DattoBCDRModuleSettings [[-DattoBCDRConfigPath] <string>] [[-DattoBCDRConfigFile] <string>]
 [-OpenConfigFile] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRModuleSettings cmdlet gets the saved DattoBCDR configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoBCDR

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-DattoBCDRModuleSettings

The default location of the DattoBCDR configuration file is:
    $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

### EXAMPLE 2

```powershell
Get-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

The location of the DattoBCDR configuration file in this example is:
    C:\Celerium.DattoBCDR\MyConfig.psd1

## PARAMETERS

### -DattoBCDRConfigFile

Define the name of the DattoBCDR configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- DattoBCDRConfFile
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DattoBCDRConfigPath

Define the location to store the DattoBCDR configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoBCDR

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) )
SupportsWildcards: false
Aliases:
- DattoBCDRConfPath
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

### -OpenConfigFile

Opens the DattoBCDR configuration file

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- OpenConfFile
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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRModuleSettings.html)
