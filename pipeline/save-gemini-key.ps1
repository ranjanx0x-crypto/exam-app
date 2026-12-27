# The owner pastes the free Gemini key here. It is hidden while typing and saved
# only as this Windows user's GEMINI_API_KEY setting, never in the project.
$secret = Read-Host 'Paste your Gemini key here (it stays hidden), then press Enter' -AsSecureString
$key = (New-Object System.Net.NetworkCredential('', $secret)).Password.Trim()
if ($key.Length -lt 20 -or $key -match '\s') {
  Write-Host 'That does not look like a key. Nothing was saved. Run this again.' -ForegroundColor Red
  exit 1
}
[Environment]::SetEnvironmentVariable('GEMINI_API_KEY', $key, 'User')
Set-Clipboard -Value ' '
Write-Host 'Saved. Go back to the chat and say: saved' -ForegroundColor Green
