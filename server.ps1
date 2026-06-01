# PowerShell Static File Server for IT Service Care App
# Created: 2026-06-01

$port = 8000
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:' + $port + '/')

try {
    $listener.Start()
    Write-Host '=========================================================='
    Write-Host '  IT Service Care - Server is running!'
    Write-Host ('  URL: http://localhost:' + $port + '/')
    Write-Host ('  Directory: ' + $pwd.Path)
    Write-Host '=========================================================='
    Write-Host '  * Press Ctrl+C in this terminal to stop the server.'
} catch {
    Write-Error ('Failed to start listener. Is port ' + $port + ' already in use? Details: ' + $_)
    exit 1
}

# Keep serving requests while listening
while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # Parse URL Path
        $urlPath = $request.Url.LocalPath
        if ($urlPath -eq '/') { 
            $urlPath = '/index.html' 
        }
        
        # Clean URL Path from slash prefix for file join
        $cleanPath = $urlPath.TrimStart('/')
        $filePath = [System.IO.Path]::Combine($pwd.Path, $cleanPath)
        
        # Check if file exists and serve it
        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            
            # Set appropriate Content-Type
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            $contentType = 'text/html; charset=utf-8'
            if ($ext -eq '.css') { 
                $contentType = 'text/css; charset=utf-8' 
            } elseif ($ext -eq '.js') { 
                $contentType = 'application/javascript; charset=utf-8' 
            } elseif ($ext -eq '.json') { 
                $contentType = 'application/json; charset=utf-8' 
            } elseif ($ext -eq '.png') { 
                $contentType = 'image/png' 
            } elseif ($ext -eq '.jpg' -or $ext -eq '.jpeg') { 
                $contentType = 'image/jpeg' 
            } elseif ($ext -eq '.svg') { 
                $contentType = 'image/svg+xml' 
            }
            
            $response.ContentType = $contentType
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            # File Not Found response
            $response.StatusCode = 404
            $errBytes = [System.Text.Encoding]::UTF8.GetBytes('404 - File Not Found in Project Workspace')
            $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
        }
        
        $response.Close()
    } catch {
        # Log error but don't crash loop
        Write-Host 'Error serving client: '
        Write-Host $_
    }
}
$listener.Stop()
