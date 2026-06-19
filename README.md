# Skyrim AE Modding Automation Suite

Comprehensive PowerShell scripts for automating Skyrim Anniversary Edition (AE 1.6.1170) mod installation and management.

## Features

- Automated mod installation from NexusMods API
- Batch installation from queue files
- SKSE verification and diagnostics
- Automated conflict resolution
- Comprehensive health checks

## Quick Start

1. Get your Nexus API key from https://www.nexusmods.com/users/myaccount?tab=api
2. Copy `Config/.nexus_config.template` to `Config/.nexus_config`
3. Replace `YOUR_NEXUS_API_KEY_HERE` with your actual API key
4. Run `Scripts/Utilities/NEXUS_DOWNLOADER.ps1` to install mods

Scripts resolve their own location, so you can run them from anywhere (e.g. `& "Scripts/Utilities/NEXUS_DOWNLOADER.ps1" -ModId 19`). Game files are read/written relative to your current directory, so run the scripts from your Skyrim install root when installing into `Data/`.

## Requirements

- Skyrim AE 1.6.1170
- PowerShell 5.1+
- Nexus Mods Account
- 7-Zip
- LOOT

## Documentation

See Docs/ folder for complete guides

## License

MIT License
