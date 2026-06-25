@echo off
REM Serve this folder over http:// and open the tool in your default browser.
REM Chrome/Edge block the WebAssembly engine when index.html is opened directly
REM from disk (file://), so it must be served over http.
cd /d "%~dp0"
start "" http://localhost:8123/
python -m http.server 8123
