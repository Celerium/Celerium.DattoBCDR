---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Import-DattoBCDRModuleSettings.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-DattoBCDRModuleSettings
---

# Import-DattoBCDRModuleSettings

## SYNOPSIS

Imports the DattoBCDR BaseURI, API, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-DattoBCDRModuleSettings [[-DattoBCDRConfigPath] <string>] [[-DattoBCDRConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-DattoBCDRModuleSettings cmdlet imports the DattoBCDR BaseURI, API, & JSON configuration
information stored in the DattoBCDR configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoBCDR

The DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables
are also supported and take precedence over the values stored in the configuration file

## EXAMPLES

### EXAMPLE 1

```powershell
Import-DattoBCDRModuleSettings
```

Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the DattoBCDR configuration file is:
    $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

### EXAMPLE 2

```powershell
Import-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
then imports the stored data into the current users session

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

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Import-DattoBCDRModuleSettings.html)
