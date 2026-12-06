[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf})]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container})]
  [string]$Directory
)
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
## Convert Integrity file to pscustomobject
# Define class and method for integrity file with format HASH|SiZE|PATH
class Integrity
{
  [string]$Directory
  [string]$ObjectPath
  ## define main method for -Generate
  [void]GenerateHash()
  {
    [object[]]$files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File) 
    try
    {
      Remove-Item -LiteralPath $this.ObjectPath
    } finally
    {
      $files|ForEach-Object
      {
        [pscustomobject]@{
          Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
          Size = $_.length
          path = "$_.FullName"
        }
      }|Export-Csv -Path $this.ObjectPath -NoClobber -Delimiter '|' -Noheaders
    }
  }
  ## Define main method for -Check
  [void]Check()
  {
    if($this.ObjectPath)
    {
      $headers =@( "Hash", "Size", "Path")
      [object[]]$IntegrityPSObject= @(Import-CSV -LiteralPath $this.ObjectPath -Delimiter '|' -Headers $headers )
      $md5=($IntegrityPSObject).Hash
      $files=($IntegrityPSObject).path
      ForEach($i in $files)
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
}

# Instantiate the class with default construct
$Integrity=[Integrity]::new()
$Integrity.Directory = $Directory 
$Integrity.ObjectPath = $IntegrityFile
# Main method	
if ($check)
{
  $Integrity.Check()
} elseif ($Generate)
{
  $Integrity.GenerateHash()
}
