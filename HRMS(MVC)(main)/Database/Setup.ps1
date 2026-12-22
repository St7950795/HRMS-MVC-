param([ValidatePattern('^[A-Za-z0-9_]{1,100}$')][string]$Database = 'Pulse360_FinalDb')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Data
$db = New-Object System.Data.SqlClient.SqlConnection 'Server=(localdb)\MSSQLLocalDB;Database=master;Integrated Security=True;Connect Timeout=45'
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $db.Open()
    $cmd = $db.CreateCommand()
    $cmd.CommandText = "IF DB_ID(N'$Database') IS NULL CREATE DATABASE [$Database];"
    $null = $cmd.ExecuteNonQuery()
    $db.ChangeDatabase($Database)
    $tx = $db.BeginTransaction()
    $cmd.Transaction = $tx
    $cmd.CommandText = "IF EXISTS (SELECT 1 FROM sys.objects WHERE is_ms_shipped=0) THROW 51000, 'Database is not empty. Setup stopped without changing existing objects.', 1;"
    $null = $cmd.ExecuteNonQuery()
    foreach ($file in '01-Schema.sql','02-Routines.sql','03-Seed.sql') {
        Write-Host "Installing $file"
        if ($file -eq '03-Seed.sql') {
            $index = 0
            foreach ($line in (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'DemoAccounts.txt'))) {
                $email, $password = $line -split '\s+'
                $index++
                $null = $cmd.Parameters.AddWithValue("@Email$index",$email)
                $salt = New-Object byte[] 16
                $rng.GetBytes($salt)
                $derive = [Security.Cryptography.Rfc2898DeriveBytes]::new($password,$salt,600000,[Security.Cryptography.HashAlgorithmName]::SHA256)
                try {
                    $hash = 'pbkdf2-sha256:' + [Convert]::ToBase64String($salt) + ':' + [Convert]::ToBase64String($derive.GetBytes(32))
                } finally { $derive.Dispose() }
                $null = $cmd.Parameters.AddWithValue("@Password$index",$hash)
            }
        }
        $sql = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $PSScriptRoot $file)
        foreach ($batch in ($sql -split '(?im)^GO[ \t]*\r?$')) {
            if ($batch.Trim()) {
                $cmd.CommandText = $batch
                $null = $cmd.ExecuteNonQuery()
            }
        }
    }
    $tx.Commit()
    Write-Host "Created $Database. Demo logins are in Database/DemoAccounts.txt."
} finally {
    # Closing the connection rolls back any uncommitted setup.
    $db.Dispose()
    $rng.Dispose()
}
