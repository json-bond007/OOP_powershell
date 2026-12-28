[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check')]
  [switch]$Check,
  # Obligatorio para check se mueve al main del script, más simple
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container})]
  [string]$Directory
)
# KISS
# Class Definitions
# Define class and method for integrity file with format HASH|SiZE|PATH
class Integrity
{
  # Clean up, simplify
  [string]$Directory
  [string]$ObjectPath
  [System.IO.FileInfo[]]$Files 
  # Define constructor
  Integrity([string]$Directory, [string]$ObjectPath)
  {
    $this.Directory=$Directory
    $this.ObjectPath=$ObjectPath

  }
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
      # Ugh So ugly 
      #  but for ps 5.1
      $this.Files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File| Where-Object { $_.FullName -ne $this.ObjectPath })
      $this.files|ForEach-Object{
        $Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
        '"' + $Hash + '"' +'|' + '"' + $($_.length) + '"' + '|' +'"'+ $($_.FullName) + '"'
      }|Set-Content $this.ObjectPath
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
      $this.Files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File| Where-Object { $_.FullName -ne $this.ObjectPath })

      # O(n + m) so cheap does the process by elimnation then if found checks, trims so much processing  :P
      [object[]]$IntegrityPSObject= @(Import-CSV  -LiteralPath $this.ObjectPath -ErrorAction stop -Delimiter '|' -Header @('Hash', 'Size', 'Path'))
      [object[]]$CurrentHash=(Get-FileHash -LiteralPath $this.files.FullName -Algorithm MD5)
      # Declare cases-sensitive lookup table
      $tmptable = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
      ## Append to hashtable
      foreach ($i in $IntegrityPSObject)
      {
        $tmptable[$i.Path]=$i
      }
      foreach ($j in $CurrentHash)
      {
        #Check file exist in the current filesystem
        if ($tmptable.ContainsKey($j.Path))
        {
          $tmpvalue = $tmptable[$j.Path]
          # Si no coinciden los hashes
          if ($tmpvalue.Hash -cne $j.hash)
          {
            Write-Host "FICHERO CAMBIADO:  $($j.Path),  $($tmpvalue.Size) -> $((Get-Item -LiteralPath $j.Path).Length)"
          }
          # Si no existe el path en el IntegrityPSObject pero si en disco
        } else
        {
          Write-Host "FICHERO CREADO:  $($j.Path)"
        }
      }
    } catch
    {
      Throw "Could not  Validate File $($this.ObjectPath): $($_.Exception.Message)"
    }
  }
}
$Directory = ( Resolve-Path -LiteralPath $Directory).Path
# Instantiate the class with values
# Main method	
if ($check)
{
  if(Test-Path -Path $IntegrityFile -PathType leaf)
  {
    $Integrity=[Integrity]::new($Directory,$IntegrityFile)
    $Integrity.Check()
  } else
  {
    Throw "Scrtipt requieres a integrity file to check"
  }
} elseif ($Generate)
{
  if ([string]::IsNullOrEmpty($IntegrityFile))
  {
    $IntegrityFile='ficheros.txt'
  }
  $Integrity=[Integrity]::new($Directory,$IntegrityFile)
  $Integrity.GenerateHash()
}
