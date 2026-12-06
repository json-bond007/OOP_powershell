[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf -IsValid})]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container -IsValid})]
  [string]$Directory
)
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
## Convert Integrity file to pscustomobject
$headers = "Hash","Size","Path"
# Define class and method for integrity file with format HASH|SiZE|PATH
class IntegrityFile
{
  [string]$Directory
  [string]$OutputFile
  [string[]]$headers=@()
  [object[]]$IntegrityFile=@{}
  [object[]]$files=@()
  # Asign default values, cosntructor for the class
  IntegrityFile([string]$Directory)
  {
    $this.files = @()
    (Get-ChildItem $this.Directory -Recurse -File).FullName| ForEach-Object {$this.files += "$_"}
    $this.Directory = $Directory
    $this.OutputFile = $PWD + 'IntegrityUwU.txt'
    $this.files|ForEach-Object
    {
      $this.IntegrityFile = [pscustomobject]@{
        md5 = Get-FileHash $_ -Algorithm MD5
        size = ($_).length
        path = "$_"
      }
    }

  }
  ## define main method for -Generate
  [void]GenerateHash([string]$Directory,[object[]]$files)
  {
    if ($IntegrityFile &&[string]::IsNullOrWhiteSpace($this.files)) 
    {
      Remove-Item -LiteralPath $this.OutputFile
      $this.Integrityfile|Export-Csv -Path $this.OutputFIle -NoClobber -Delimiter '|' -Noheaders
    }
  }
  ## Define main method for -Check
  # [object[]]

}

# Instatiate the class with default cosntruct
$IntegrityFile=[IntegrityFile]::new()
# Main method	
if ($check)
{
  $IntegrityPSObject= @(Import-CSV -LiteralPath $IntegrityFile -Delimiter '|' )
  $IntegrityPSObject |Format-Table Hash, Size , Path
  $integrityFile.Check
} elseif ($Generate)
{
  $IntegrityFile.GenerateHash
}
