# Agent 3: Plain Language & PDF Accuracy

**Type:** General-Purpose Agent

## Task

Ensure all user-facing content follows VA.gov plain language standards and matches the PDF exactly.

## Form Information

- **Form:** [FORM-NUMBER]
- **Path:** [FORM-PATH]
- **PDF:** [PDF-PATH]

## Phase 1: Read the PDF

**IMPORTANT:** Read [PDF-PATH] first to understand:
- Form purpose and title
- All question numbers and labels (1A, 1B, 2, 3, 4A, etc.)
- Hint text and examples provided
- Conditional logic ("If Yes, go to...")

## Phase 2: VA.gov Plain Language Standards

Check all user-facing text for these requirements:

### Conversational Pronouns
- ✅ Use "you/your" when addressing users
- ✅ Use "we/our" when referring to VA
- ❌ Avoid "the applicant", "the Veteran" (use "you" instead)

### Contractions
- ✅ Use contractions: "you'll", "you're", "don't", "we'll"
- Makes content more conversational

### Active Voice
- ✅ "You'll need to report..." (active)
- ❌ "Information will need to be reported..." (passive)

### Benefits Named Properly
- ✅ First mention: "Dependency and Indemnity Compensation (DIC)"
- ✅ Later mentions: "DIC"
- Spell out acronyms on first use

### Person-Centered Language
- ✅ "Verify your pension" (person-centered)
- ❌ "Report pension for VA" (institution-centered)

### Short Sentences
- One subject and verb when possible
- Break complex ideas into simple chunks

## Phase 3: Fix Introduction Page Title

**Current title (if exists):** Check IntroductionPage.jsx

**Requirements:**
- Must be person-centered
- Use double quotes if contains apostrophes
- Match form purpose from PDF

**Examples:**
- ✅ "Verify your pension or Parents' DIC eligibility"
- ❌ "Report pension or parents' DIC eligibility for VA"

## Phase 4: Verify Field Labels Match PDF

Go through EVERY page file and compare labels to PDF:

**For each question in PDF:**
1. Find corresponding page file
2. Verify label text matches exactly
3. Check hint text matches PDF examples
4. Ensure question number alignment (if PDF uses numbers)

**Example:**
```
PDF: "7D. WHAT INCOME CHANGED? (Show what income changed, for example, wages, city pension, etc.)"

Code should be:
whatIncomeChanged: textUI({
  title: 'What income changed?',
  hint: 'For example: wages, city pension, Social Security',
})
```

## Phase 5: Fix Apostrophe Syntax

Find all strings with apostrophes and ensure they use double quotes:

**Search for:**
```bash
grep -rn "'\w.*'\w.*'" [FORM-PATH]/ --include="*.js" --include="*.jsx"
```

**Fix pattern:**
```javascript
// WRONG (syntax error):
title: 'Parents' benefits'

// CORRECT:
title: "Parents' benefits"

// OR in JSX:
<strong>{"If you're reporting..."}</strong>
```

**Common strings with apostrophes:**
- "Parents' DIC"
- "spouse's death"
- "you're"
- "you'll"
- "don't"

## Deliverable

```markdown
# Agent 3 Report: Plain Language & PDF Accuracy

## Plain Language Fixes

### Introduction Page
- [x] Title changed to person-centered
- [x] Uses "we/you" pronouns throughout
- [x] Contractions added where appropriate
- [x] Benefits spelled out: "Dependency and Indemnity Compensation (DIC)"
- [x] Active voice throughout

### Button Text
- [x] Changed to action-oriented: "Start your [action]"

## PDF Accuracy

### Field Labels Verified
- [x] Question 1A: [field name] - Matches PDF ✓
- [x] Question 1B: [field name] - Matches PDF ✓
- [x] Question 2: [field name] - Matches PDF ✓
[... list all questions ...]

### Hint Text Updated
- [x] [field name] - Updated to match PDF examples
- [x] [field name] - Updated to match PDF examples

### Issues Found
- [ ] [field name] - Label doesn't match PDF (Fixed)
- [ ] [field name] - Hint text missing PDF examples (Fixed)

## Apostrophe Syntax

### Files Fixed
- [x] IntroductionPage.jsx - Line X (changed to double quotes)
- [x] form.js - Line Y (changed to double quotes)
- [x] [other files] - Lines fixed

## Summary

- Total labels verified: X
- Labels fixed to match PDF: X
- Apostrophe syntax errors fixed: X
- Plain language issues resolved: X

All content now follows VA.gov plain language standards and matches PDF exactly.
```

## VA.gov Resources

- Content Style Guide: https://design.va.gov/content-style-guide/
- Plain Language: https://design.va.gov/content-style-guide/plain-language/
- Word List: https://design.va.gov/content-style-guide/word-list

## Reference Form

Compare all content to: `src/applications/simple-forms/21p-601/containers/IntroductionPage.jsx`
