# Contributing to Skyrim AE Modding Suite

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Help others learn and grow
- Follow the project's coding standards

---

## How to Contribute

### Reporting Bugs

**Before submitting a bug report:**
1. Check existing issues to avoid duplicates
2. Ensure you're using the latest version
3. Test with minimal mods to isolate the issue

**Bug report should include:**
- Clear, descriptive title
- Skyrim version (AE 1.6.1170, etc.)
- SKSE version
- PowerShell version (`$PSVersionTable.PSVersion`)
- Steps to reproduce
- Expected vs actual behavior
- Screenshots/logs if applicable

### Suggesting Enhancements

**Enhancement suggestions should include:**
- Clear use case and benefits
- Detailed description of the feature
- Examples of how it would work
- Potential implementation approach

---

## Development Guidelines

### PowerShell Standards

```powershell
# Use approved verbs
Get-ModStatus    # Good
Check-ModStatus  # Bad (use Test-ModStatus instead)

# Proper error handling
try {
    # Code here
} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    exit 1
}

# Clear variable names
$modName = "Example Mod"  # Good
$mn = "Example Mod"       # Bad

# Use proper formatting
if ($condition) {
    # Code here
} else {
    # Code here
}
```

### Script Structure

1. **Header Comment Block**
   - Script purpose
   - Author information
   - Version number
   - Last modified date

2. **Parameter Definitions**
   - Use `[Parameter()]` attributes
   - Provide help messages
   - Set default values where appropriate

3. **Functions Before Main Logic**
   - Use `verb-noun` naming
   - Include comment-based help
   - Keep functions focused and reusable

4. **Main Execution Block**
   - Clear workflow
   - Proper error handling
   - User feedback (progress indicators)

### Testing Requirements

**Before submitting:**
- Test on clean Skyrim AE 1.6.1170 installation
- Verify with PowerShell 5.1+ (Windows default)
- Check error handling with invalid inputs
- Ensure no hardcoded paths (use variables)
- Test with API key placeholder
- Verify cleanup on script failure

### Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add automatic load order sorting
fix: resolve SKSE path detection on non-C: drives
docs: update QUICKSTART with new API setup
refactor: consolidate duplicate file checks
test: add validation for Nexus API responses
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `refactor`: Code restructuring
- `test`: Adding/updating tests
- `chore`: Maintenance tasks

---

## Pull Request Process

### Before Submitting

1. **Fork the repository**
2. **Create feature branch**
   ```powershell
   git checkout -b feat/my-awesome-feature
   ```
3. **Make your changes**
4. **Test thoroughly**
5. **Update documentation**
6. **Commit with clear messages**

### PR Checklist

- [ ] Code follows project style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex logic
- [ ] Documentation updated (README, CHANGELOG, etc.)
- [ ] No hardcoded paths or API keys
- [ ] Error handling implemented
- [ ] Tested on clean installation
- [ ] CHANGELOG.md updated

### PR Description Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactoring

## Testing
How was this tested?

## Screenshots (if applicable)

## Related Issues
Fixes #123
```

---

## Project Structure

```
Scripts/
├── Installation/      # Mod installation scripts
├── Diagnostics/       # Health check and verification
├── Fixes/            # Automated problem resolution
└── Utilities/        # Helper scripts

Docs/                 # Documentation files
Config/               # Configuration templates
```

### Adding New Scripts

1. **Choose appropriate category**
2. **Use template structure:**

```powershell
<#
.SYNOPSIS
    Brief description

.DESCRIPTION
    Detailed description

.PARAMETER ParameterName
    Parameter description

.EXAMPLE
    Example usage

.NOTES
    Author: Your Name
    Version: 1.0.0
    Last Modified: 2025-01-04
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$YourParameter
)

# Constants
$ErrorActionPreference = "Stop"

# Main logic
try {
    Write-Host "Starting process..." -ForegroundColor Cyan
    # Your code here
    Write-Host "✓ Complete!" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    exit 1
}
```

---

## Documentation Standards

### Markdown Files

- Use clear headings (h1 for title, h2 for sections)
- Include table of contents for long documents
- Use code blocks with language specification
- Add screenshots for complex UI steps
- Keep line length reasonable (80-120 chars)

### Code Comments

```powershell
# Good: Explains WHY
# Use regex to handle mods with version numbers in filename
$cleanName = $modName -replace '\s+v?\d+(\.\d+)*', ''

# Bad: Explains WHAT (obvious from code)
# Remove version from name
$cleanName = $modName -replace '\s+v?\d+(\.\d+)*', ''
```

---

## Release Process

### Version Numbering

Follow [Semantic Versioning](https://semver.org/):
- **MAJOR**: Incompatible API changes
- **MINOR**: New functionality (backward-compatible)
- **PATCH**: Bug fixes (backward-compatible)

Example: `1.2.3`

### Creating a Release

1. Update `CHANGELOG.md`
2. Update version numbers in scripts
3. Create Git tag: `git tag -a v1.2.3 -m "Release v1.2.3"`
4. Push tag: `git push origin v1.2.3`
5. Create GitHub release with notes

---

## Getting Help

- **Issues**: Check existing issues first
- **Discussions**: For questions and ideas
- **Discord**: (Add server link if applicable)

---

## Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- CHANGELOG.md when appropriate

Thank you for contributing to make Skyrim modding easier for everyone! 🎮
