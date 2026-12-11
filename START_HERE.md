# Coffee Tasting - Startup Guide

## 🚀 For AI Agents on the Team

Hey! When you need to access or work on **Coffee Tasting**, here's what you need to know:

---

## Quick Start

### **Option 1: One Click (Easiest)**
Double-click **`start_pos.bat`** in the project root.

### **Option 2: Command Line**
```powershell
powershell -ExecutionPolicy Bypass -File start_pos.ps1
```

---

## What It Does

The `start_pos.ps1` script automatically:

1. ✅ Checks if **Tailscale** is running and connected
2. ✅ Kills any old dev servers
3. ✅ Starts the **dev server** on all network interfaces
4. ✅ Shows you all the access URLs

---

## Access URLs (After Startup)

Once running, you'll see output like:

```
Access URLs:
  Local (this PC):        http://localhost:3000/
  Tailscale (100.87.136.79): http://100.87.136.79:3000/
  Network (LAN):          http://192.168.1.27:3000/
```

**Use the Tailscale URL to access from anywhere on the network.**

---

## Setup (First Time Only)

If you're the first to run this, you'll need to set up **Tailscale**:

1. Run **`setup-tailscale.ps1`** once
   ```powershell
   powershell -ExecutionPolicy Bypass -File setup-tailscale.ps1
   ```

2. Click **"Authorize"** in the browser when prompted

3. After that, just use `start_pos.bat` or `start_pos.ps1` anytime

---

## Stopping the Server

The script keeps running to keep the dev server alive. To stop:
- Press **Ctrl+C** in the PowerShell window
- Close the PowerShell window

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| "Tailscale not found" | Run `setup-tailscale.ps1` first |
| "Port already in use" | The server will auto-use the next available port (3001, 3002, etc.) |
| "Cannot connect to 100.87.136.79" | Make sure the dev server window is still open |
| "npm not found" | Install Node.js from https://nodejs.org |

---

## Directory Map

- **`start_pos.bat`** — Windows batch launcher (double-click this!)
- **`start_pos.ps1`** — PowerShell startup script
- **`setup-tailscale.ps1`** — Initial Tailscale setup
- **`tailscale-ip.txt`** — Saves your current Tailscale IP

---

## For Remote Access

**Share your Tailscale IP** (from `tailscale-ip.txt`) with other team members, and they can access:

```
http://100.87.136.79:3000/
```

---

**Questions?** Check the console output from `start_pos.ps1` — it's usually very clear about what's happening.

Happy tasting! 🎯
