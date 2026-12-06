[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf -IsValid})]
  [string]$IntegrityFileUWU,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container -IsValid})]
  [string]$Directory
)
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
## Convert Integrity file to pscustomobject
# Define class and method for integrity file with format HASH|SiZE|PATH
class IntegrityFile
{
  [string]$Directory
  [string]$OutputFile
  [string[]]$headers=@("Hash","Size","Path")
  [object[]]$IntegrityFile=@{}
  [object[]]$files=@()
  # Asign default values, cosntructor for the class
  IntegrityFile([string]$Directory,[string]$IntegrityFileUwU)
  {
    (Get-ChildItem $this.Directory -Recurse -File).FullName| ForEach-Object {$this.files += "$_"}
    $this.Directory = $Directory
    if([string]::IsNullOrWhiteSpace($this.OutputFile))
    {
      $this.OutputFile = $PWD + 'IntegrityFileUwU.txt'
    } else
    {
      $this.OutputFile = $IntegrityFileUWU
    }
    $this.files|ForEach-Object
    {
      $this.IntegrityFile = [pscustomobject]@{
        Hash = (Get-FileHash $_ -Algorithm MD5).Hash
        Size = ($_).length
        path = "$_"
      }
    }

  }
  ## define main method for -Generate
  [void]GenerateHash([string]$Directory,[object[]]$IntegrityFile)
  {
    if ( -not [string]::IsNullOrWhiteSpace($this.files)) 
    {
      Remove-Item -LiteralPath $this.OutputFile
      $this.Integrityfile|Export-Csv -Path $this.OutputFIle -NoClobber -Delimiter '|' -Noheaders
    }
  }
  ## Define main method for -Check
  [void]Check()
  {
    $IntegrityPSObject= @(Import-CSV -LiteralPath $this.OutputFile -Delimiter '|' )
    $md5=($IntegrityPSObject).Hash
    $filesUWU=($IntegrityPSObject).path
    ForEach($i in $filesUWU)
    {
      $md5UwU=(Get-FileHash $i -Algorithm MD5).hash
      foreach ($j in $md5)
      {
        <# $j is the current item #>
        if($md5UwU -eq $j)
        {
          Write-Host 'Files match'
        }
      }
    }
  }
}

# Instatiate the class with default cosntruct
$IntegrityFile=[IntegrityFile]::new($Directory,$IntegrityFileUWU)
# Main method	
if ($check)
{
  $IntegrityPSObject |Format-Table Hash, Size , Path
  $integrityFile.Check()
} elseif ($Generate)
{
  $IntegrityFile.GenerateHash()
}
