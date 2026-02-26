# fapp - Complete Setup Guide

## What This App Does

fapp is an iOS voice assistant that lets you chat with GPT-4o using your voice.
You hold a button to talk, the AI listens, thinks, and speaks back to you.
It works even when you switch to other apps (background audio + Live Activity on Lock Screen).

---

## Prerequisites

- An iPhone running iOS 17 or later (you have iPhone 13 Pro Max on iOS 26.3 - perfect)
- An OpenAI API key (you have this)
- A Mac (cloud Mac service works) with Xcode 16+ installed
- A free Apple ID (no paid developer account needed)
- Git and GitHub CLI (`gh`) installed on your Windows PC

---

## Step 1: Push Code to GitHub (on your Windows PC)

Open a terminal (Git Bash, PowerShell, or Command Prompt) and run:

```bash
cd C:/Users/abdul/Desktop/fapp

# Set your git identity
git config user.name "muhammadclaudecode-blip"
git config user.email "muhammadclaudecode@gmail.com"

# Commit all files
git commit -m "Initial fapp - iOS voice agent app"

# Login to GitHub CLI (if not already)
gh auth login

# Create repo and push in one command
gh repo create fapp --public --source=. --push
```

If `gh` doesn't work, create the repo manually:
1. Go to https://github.com/new
2. Name it `fapp`, make it Public, don't add README
3. Then run:
```bash
git remote add origin https://github.com/muhammadclaudecode-blip/fapp.git
git push -u origin main
```

---

## Step 2: Set Up Cloud Mac

Use whichever cloud Mac service you have. Popular options:
- **MacinCloud** (macincloud.com) - rent a Mac by the hour
- **MacStadium** (macstadium.com) - dedicated Mac minis
- **AWS EC2 Mac** - Mac instances on AWS
- **Codemagic** (codemagic.io) - CI/CD, can build and generate .ipa files

Once you have terminal access to the Mac:

### Install XcodeGen
```bash
brew install xcodegen
```

### Clone your repo
```bash
git clone https://github.com/muhammadclaudecode-blip/fapp.git
cd fapp
```

### Generate the Xcode project
```bash
xcodegen generate
```

This creates `fapp.xcodeproj` from `project.yml`.

### Open in Xcode
```bash
open fapp.xcodeproj
```

---

## Step 3: Set Up Signing in Xcode (Free Apple ID)

1. In Xcode, go to **Xcode > Settings > Accounts** (or Xcode > Preferences > Accounts on older versions)
2. Click the **+** button at bottom left
3. Choose **Apple ID**
4. Sign in with your Apple ID (the same one you use for iCloud/App Store - it's free)

Now set up signing for both targets:

### Main App Target
1. In the left sidebar, click the **fapp** project (blue icon at top)
2. Select the **fapp** target
3. Click **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Under **Team**, select your name (it shows as "Your Name (Personal Team)")
6. If it asks to change the bundle ID, accept it (free accounts need a unique ID)

### Live Activity Extension Target
1. Select the **FappLiveActivity** target
2. Click **Signing & Capabilities** tab
3. Check **Automatically manage signing**
4. Select the same **Personal Team**
5. Accept any bundle ID changes if prompted

If you get signing errors about capabilities, the Live Activity extension might
not work on a free account. In that case:
1. Select the **fapp** target > **General** tab
2. Under **Frameworks, Libraries, and Embedded Content**, remove FappLiveActivity if needed
3. The core voice chat still works perfectly without it

---

## Step 4: Connect Your iPhone

### Option A: USB (Recommended for first time)
1. Plug your iPhone into the Mac via USB/Lightning cable
2. On your iPhone, tap **Trust** when prompted
3. In Xcode, click the device selector at the top (says "Any iOS Device")
4. Select your iPhone from the list

### Option B: Wi-Fi (After first USB connection)
1. After connecting via USB once, go to **Window > Devices and Simulators**
2. Select your iPhone, check **Connect via network**
3. Now you can build wirelessly

---

## Step 5: Build and Install

1. Make sure your iPhone is selected as the build destination
2. Press **Cmd + R** (or click the Play button) to build and run
3. First time will take a minute to compile

### First Run - Trust the Developer Profile
The first time you install, your iPhone will block the app. Fix it:

1. On your iPhone, go to **Settings > General > VPN & Device Management**
   (on iOS 16+: Settings > General > Device Management)
2. You'll see a profile under "Developer App" with your Apple ID email
3. Tap it, then tap **Trust "[your email]"**
4. Tap **Trust** again to confirm
5. Now open fapp - it should launch!

---

## Step 6: Using the App

### First Launch
1. Open fapp on your iPhone
2. You'll see the **Settings screen** asking for your OpenAI API key
3. Paste your API key (starts with `sk-...`)
4. Tap **Save**

### Having a Conversation
1. You'll see the conversation screen with a blue mic button at the bottom
2. **Press and hold** the mic button to start talking
3. The button turns red and shows "Listening..."
4. **Release** when you're done talking
5. Watch the status change:
   - "Processing speech..." (Whisper is transcribing your audio)
   - "Thinking..." (GPT-4o is generating a response - text streams in live)
   - "Speaking..." (the AI talks back to you through your speaker)
6. When it's done, status returns to "Tap and hold to talk"
7. Repeat! The AI remembers the conversation context.

### While in Other Apps
1. Start a conversation in fapp
2. Switch to another app (swipe home, open Messages, Safari, whatever)
3. If the AI is currently speaking, you'll keep hearing it
4. Check your **Lock Screen** - the Live Activity shows the current status
5. Tap the Live Activity banner to jump back into fapp

### Tips
- You can **interrupt** the AI while it's speaking by pressing the mic button again
- The conversation history is kept in memory (resets when you close the app)
- If you get an error, it auto-recovers after 3 seconds
- To change your API key, tap the **gear icon** in the top right

---

## Troubleshooting

### "Microphone permission denied"
- Go to Settings > fapp > Microphone and enable it
- Or delete and reinstall the app, grant permission when prompted

### App won't install - "Unable to install"
- Free accounts can only have 3 sideloaded apps at a time
- Delete one of your other sideloaded apps and try again

### App crashes on launch after 7 days
- Free signing certificates expire after 7 days
- Just reconnect to Xcode and hit Cmd+R to reinstall
- Your API key persists in Keychain (no need to re-enter)

### "OpenAI API Error"
- Check your API key is correct (Settings > gear icon)
- Make sure you have credits/balance on your OpenAI account
- Check you have internet connectivity

### No sound from AI response
- Make sure your phone isn't on silent mode
- Check volume is turned up
- The app routes to speaker by default; if Bluetooth is connected it goes there

### Live Activity not showing
- Go to Settings > fapp > Live Activities and enable it
- Live Activities must be enabled in Settings > Face ID & Passcode > Live Activities
- Note: On iPhone 13 Pro Max it shows as a Lock Screen banner, not Dynamic Island

### Build errors in Xcode
- Make sure you ran `xcodegen generate` before opening the project
- Check both targets have signing configured
- Try Product > Clean Build Folder (Shift+Cmd+K) then rebuild

---

## How It Works (Technical Overview)

```
You hold mic button
        |
        v
AVAudioEngine records your voice (16kHz mono PCM)
        |
        v
Audio wrapped in WAV format
        |
        v
POST to OpenAI Whisper API --> returns text transcription
        |
        v
POST to OpenAI Chat API (streaming) --> GPT-4o response streams back
        |
        v  (text appears in real-time on screen)
        |
        v
POST to OpenAI TTS API --> returns MP3 audio
        |
        v
AVAudioPlayer plays the response through your speaker
        |
        v
Back to idle, ready for next message
```

### API Costs (approximate)
- **Whisper**: ~$0.006 per minute of audio
- **GPT-4o**: ~$0.01-0.03 per conversation turn
- **TTS**: ~$0.015 per 1000 characters
- **Total per exchange**: roughly $0.02-0.05

A casual conversation of 20 exchanges costs about $0.50-1.00.

---

## Project Structure

```
fapp/
├── project.yml                    # XcodeGen config (generates .xcodeproj)
├── .gitignore                     # Git ignore rules
├── SETUP.md                       # This file
│
├── fapp/                          # Main app target
│   ├── FappApp.swift              # App entry point
│   ├── Info.plist                 # Permissions (mic, background audio)
│   ├── fapp.entitlements          # App entitlements
│   ├── Assets.xcassets/           # App icon & colors
│   │
│   ├── Models/
│   │   ├── Message.swift          # Chat message model
│   │   ├── ConversationState.swift # State machine (idle/recording/etc)
│   │   └── OpenAIModels.swift     # API request/response types
│   │
│   ├── Services/
│   │   ├── KeychainService.swift      # Secure API key storage
│   │   ├── AudioRecordingService.swift # Mic recording + PCM->WAV
│   │   ├── AudioPlaybackService.swift  # MP3 playback
│   │   ├── OpenAIService.swift         # Whisper + Chat + TTS APIs
│   │   └── LiveActivityService.swift   # Lock Screen presence
│   │
│   ├── ViewModels/
│   │   └── ConversationViewModel.swift # Orchestrates the voice pipeline
│   │
│   ├── Views/
│   │   ├── ConversationView.swift     # Main chat screen
│   │   ├── SettingsView.swift         # API key entry
│   │   ├── MessageBubbleView.swift    # Chat bubbles
│   │   └── PushToTalkButton.swift     # The big mic button
│   │
│   └── Shared/
│       └── FappAttributes.swift       # Live Activity data (shared)
│
└── FappLiveActivity/              # Widget extension
    ├── FappLiveActivityBundle.swift # Extension entry point
    ├── FappLiveActivity.swift      # Lock Screen banner UI
    ├── Info.plist                  # Extension config
    └── Assets.xcassets/            # Extension assets
```
