# sorcerer-cli.ps1
# 🧙‍♂️ Cursed Sorcerer Game CLI | PowerShell Interface
$baseUrl = "https://cursed-sorcerer.base44.app/api"  # 🔁 Replace with your actual API base URL
$apiKey  = "your-api-key-or-token-here"               # 🔑 Remove or replace if not needed

function Format-Output {
    param([object]$Data)
    if ($Data) {
        try { $Data | ConvertTo-Json -Depth 3 -Compress } catch { $Data }
    }
}

Write-Host "🧙‍♂️ Cursed Sorcerer CLI v1.0" -ForegroundColor Cyan
Write-Host "Type 'help' for commands. Press Ctrl+C to exit.`n" -ForegroundColor Gray

while ($true) {
    $inputCmd = Read-Host "📜 sorcerer-cli>"
    if ([string]::IsNullOrWhiteSpace($inputCmd)) { continue }

    $parts = $inputCmd -split '\s+'
    $cmd   = $parts[0].ToLower()
    $args  = $parts[1..99]

    switch ($cmd) {
        "help" {
            Write-Host "`n📖 Available Commands:" -ForegroundColor Yellow
            Write-Host "  help              - Show this menu"
            Write-Host "  status            - Check server health"
            Write-Host "  play [args]       - Start or continue a game session"
            Write-Host "  chat [message]    - Send a message to the game AI"
            Write-Host "  api <path> [GET|POST] [json] - Custom API call"
            Write-Host "  quit              - Exit CLI" -ForegroundColor Gray
        }

        "status" {
            try {
                $uri = "$baseUrl/health"
                $res = Invoke-RestMethod -Uri $uri -Method Get -Headers @{"Authorization"="Bearer $apiKey"} -TimeoutSec 10
                Write-Host "`n✅ Server: $(Format-Output $res)`n" -ForegroundColor Green
            } catch { Write-Host "`n❌ Status check failed: $($_.Exception.Message)`n" -ForegroundColor Red }
        }

        "play" {
            $payload = '{}'
            if ($args.Count -gt 0) {
                $payload = $args -join ' '
                # Auto-wrap in JSON if it looks like a string
                if ($payload -notmatch '^\{.*\}$') { $payload = @{ action = $payload } | ConvertTo-Json }
            }
            try {
                Write-Host "🎮 Sending play request..." -ForegroundColor Cyan
                $res = Invoke-RestMethod -Uri "$baseUrl/game/play" -Method Post -ContentType "application/json" -Body $payload -Headers @{"Authorization"="Bearer $apiKey"}
                Write-Host "`n📜 Response:`n$(Format-Output $res)`n" -ForegroundColor Green
            } catch { Write-Host "`n❌ Play failed: $($_.Exception.Message)`n" -ForegroundColor Red }
        }

        "chat" {
            $msg = $args -join ' '
            if ([string]::IsNullOrWhiteSpace($msg)) { Write-Host "⚠️ Usage: chat <your message>" -ForegroundColor Yellow; continue }
            $payload = @{ message = $msg } | ConvertTo-Json
            try {
                $res = Invoke-RestMethod -Uri "$baseUrl/ai/chat" -Method Post -ContentType "application/json" -Body $payload -Headers @{"Authorization"="Bearer $apiKey"}
                Write-Host "`n🧞 Sorcerer says:`n$(Format-Output $res)`n" -ForegroundColor Magenta
            } catch { Write-Host "`n❌ Chat failed: $($_.Exception.Message)`n" -ForegroundColor Red }
        }

        "api" {
            if ($args.Count -lt 1) { Write-Host "⚠️ Usage: api <endpoint> [GET|POST] [json-body]" -ForegroundColor Yellow; continue }
            $path  = $args[0]
            $method = if ($args.Count -gt 1) { $args[1].ToUpper() } else { "GET" }
            $body   = if ($args.Count -gt 2) { $args[2] } else { $null }

            $params = @{
                Uri     = "$baseUrl/$path"
                Method  = $method
                Headers = @{"Authorization"="Bearer $apiKey"}
                ErrorAction = "Stop"
            }
            if ($body) {
                $params["ContentType"] = "application/json"
                $params["Body"] = $body
            }
            try {
                $res = Invoke-RestMethod @params
                Write-Host "`n📡 Response:`n$(Format-Output $res)`n" -ForegroundColor Cyan
            } catch { Write-Host "`n❌ API call failed: $($_.Exception.Message)`n" -ForegroundColor Red }
        }

        "quit" {
            Write-Host "`n👋 Exiting Cursed Sorcerer CLI." -ForegroundColor Cyan
            break
        }

        default {
            Write-Host "❌ Unknown command: '$cmd'. Type 'help'." -ForegroundColor Red
        }
    }
}
