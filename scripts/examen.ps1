[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf})]
  [Parameter(Mandatory=$true, ParameterSetName = 'Check')]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container})]
  [string]$Directory
)
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
# Define class and method for integrity file with format HASH|SiZE|PATH
class Integrity
{
  # Clean up, simplify
  [string]$Directory
  [string]$ObjectPath
  [System.IO.FileInfo[]]$Files = @(Get-ChildItem -LiteralPath $this.Directory -Recurse -File)
  ## define main method for -Generate
  [void]GenerateHash()
  {
    try
    { 
      # Unecessary since export-csv does clobber the original file
      # Keeping it for the exam answer
      if (Test-Path -Path $this.ObjectPath -PathType leaf)
      {
        Remove-Item -LiteralPath $this.ObjectPath -Force
        Write-Host "$($this.ObjectPath) Was removed"
      }
      $this.files|ForEach-Object{
        [pscustomobject]@{
          Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
          Size = $_.length
          path = $_.FullName
        }
      }|Export-Csv -Path $this.ObjectPath -Delimiter '|' -NoHeader
      Write-Host "One file: $($this.ObjectPath) was written"
    } catch
    { Write-Error "Could not write to File $($this.ObjectPath): $($_.Exception.Message)"
    } 
  }
  ## Define main method for -Check
  [void]Check()
  {
    try
    {
      
      [object[]]$IntegrityPSObject= @(Import-CSV  -LiteralPath $this.ObjectPath -ErrorAction stop -Delimiter '|' -Header Hash, Size, Path)
      [object[]]$CurrentHash=(Get-FileHash $this.Files.FullName -Algorithm MD5)
      # Declare cases-sensitive lookup table
      $tmptable = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
      ## Append to hashtable
      foreach ($i in $CurrentHash)
      {
        $tmptable[$i.Path]=$i
      }
      foreach ($j in $IntegrityPSObject)
      {
        $tmpvalue = $tmptable[$j.Path]
        #Check file exist in the current filesystem
        if ($tmptable.ContainsKey($j.Path))
        {
          # Si no coinciden los hashes
          if (-not $tmpvalue.Hash -ceq $j.hash)
          {
            Write-Host "FICHERO CAMBIADO:  $($j.Path),  $($j.size) -> $((Get-Item -LiteralPath $tmpvalue.path).Length)"
          }
          # Si no existe el path en CurrentHash 
        } else
        {
          Write-Host "FICHERO CREADO:  $tmpvalue"
        }
      }
    } catch
    {
      Throw "Could not  Validate File $($this.ObjectPath): $($_.Exception.Message)"
    }
  }
}

# Instantiate the class with values
# Main method	
if ($check)
{
  $Integrity=[Integrity]::new($Directory.Normalize(),$IntegrityFile.Normalize())
  $Integrity.Check()
} elseif ($Generate)
{
  if ([string]::IsNullOrEmpty($IntegrityFile) )
  {
    $IntegrityFile = 'ficheros.txt'
  }
  $Integrity=[Integrity]::new($Directory.Normalize(),$IntegrityFile.Normalize())
  $Integrity.GenerateHash()
}
