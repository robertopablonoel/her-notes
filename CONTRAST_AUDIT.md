# Text Contrast Audit Report

## WCAG Standards
- **AA Level:** 4.5:1 for normal text, 3:1 for large text (18pt+)
- **AAA Level:** 7:1 for normal text, 4.5:1 for large text

## Theme Analysis

### 1. Pink Blossom
**Good:**
- ✅ textPrimary (#2D2D2D) on background (#FFF8FA) - ~16:1 ratio
- ✅ textPrimary on backgroundSecondary (#FFF0F5) - ~15:1 ratio

**Issues:**
- ⚠️ textSecondary (#9E9E9E) on backgroundSecondary - ~3.8:1 (fails AA for small text)
- ⚠️ textTertiary (#BDBDBD) on backgrounds - ~2.5:1 (fails all standards)
- ⚠️ White text on primary (#E91E63) - ~3.2:1 (fails AA, borderline for large text)

### 2. Lavender Dreams
**Good:**
- ✅ textPrimary on backgrounds - excellent contrast

**Issues:**
- ⚠️ Same textSecondary/textTertiary issues as Pink Blossom
- ⚠️ White text on primary (#9C27B0) - ~4.8:1 (passes AA for large text only)

### 3. Mint Fresh
**Good:**
- ✅ textPrimary on all backgrounds - excellent

**Issues:**
- ⚠️ textSecondary (#9E9E9E) on backgroundSecondary (#E0F2F1) - ~3.5:1 (fails AA)
- ⚠️ textTertiary issues persist

### 4. Peachy Keen
**Good:**
- ✅ textPrimary contrast good

**Issues:**
- ⚠️ textSecondary on backgroundSecondary (#FFEBE5) - ~3.2:1 (fails AA)
- ⚠️ White text on primary (#FF7043) - ~3.1:1 (fails AA)

### 5. Rose Gold
**Good:**
- ✅ textPrimary excellent

**Issues:**
- ⚠️ Similar textSecondary issues
- ⚠️ Primary color (#D4AF37) with white text - ~2.8:1 (fails AA)

### 6. Starry Night
**Good:**
- ✅ textPrimary (#FFFFFF) on dark backgrounds - excellent contrast
- ✅ textSecondary (#E8E8F0) on backgroundSecondary - good contrast

**Issues:**
- ⚠️ textTertiary (#B0B0C8) might be borderline on very dark backgrounds

## Recommended Fixes

### Light Themes (All except Starry Night)
1. **textSecondary** should be darker: Change from #9E9E9E to **#6E6E6E** (better contrast)
2. **textTertiary** should be darker: Change from #BDBDBD to **#8E8E8E** (for tertiary/disabled text)

### Button Text
- Ensure primary buttons use dark text when primary color is too light
- Add check for luminance and switch text color accordingly

### Specific Theme Fixes
- **Rose Gold:** Primary color too light for white text - use dark text instead
- **Peachy Keen:** Consider darkening primary slightly or using dark text

## Action Items
1. Update textSecondary for all light themes
2. Update textTertiary for all light themes
3. Add dynamic text color logic for buttons based on background luminance
4. Test all themes in actual UI after changes
