# Agent 1: Component Pattern Auditor

**Type:** Explore Agent (Medium Thoroughness)

## Task

Search and audit all page components in form [FORM-NUMBER] for outdated patterns and schema errors.

## Scope

- **Directory:** [FORM-PATH]/pages/
- **Files:** All .js files in pages/ directory

## What to Find

### 1. Complex yesNoUI Patterns
Search for: `yesNoUI({`

**Pattern to find (WRONG):**
```javascript
yesNoUI({
  title: 'Question?',
  labelHeaderLevel: '3',
  labels: { Y: 'Yes', N: 'No' },
  errorMessages: { ... },
})
```

**Should be (CORRECT):**
```javascript
yesNoUI('Question text?')
```

### 2. Old Import Paths
Search for: `web-component-patterns/`

**Pattern to find (WRONG):**
```javascript
from 'platform/forms-system/src/js/web-component-patterns/yesNoPattern'
```

**Should be (CORRECT):**
```javascript
from 'platform/forms-system/src/js/web-component-patterns'
```

### 3. Uncalled radioSchema
Search for: `: radioSchema[,\s]`

**Pattern to find (WRONG):**
```javascript
properties: {
  fieldName: radioSchema,
}
```

**Should be (CORRECT):**
```javascript
properties: {
  fieldName: radioSchema(['option1', 'option2', 'option3']),
}
```

**Note:** `checkboxSchema` is used directly (not called) - that's correct.

### 4. Duplicate Imports
Look for duplicate import statements at the top of files.

## Deliverable

Provide a report in this format:

```markdown
# Agent 1 Report: Component Pattern Audit

## Files with Issues

### yesNoUI Pattern Issues
- [ ] pages/fileName1.js - Line X (complex object form)
- [ ] pages/fileName2.js - Line Y (complex object form)

### Import Path Issues
- [ ] pages/fileName3.js - Line X (old path: .../yesNoPattern)

### Schema Call Issues
- [ ] pages/fileName4.js - Line X (radioSchema not called)

### Duplicate Import Issues
- [ ] pages/fileName5.js - Lines X-Y (duplicate imports)

## Summary
- Total files with issues: X
- yesNoUI fixes needed: X
- Import path fixes needed: X
- Schema fixes needed: X
- Duplicate import fixes needed: X

## Next Steps
These files need to be fixed before the form will work correctly.
Recommend Agent 2 proceeds with architecture fixes while these are addressed.
```

## Search Commands

Use these grep patterns to find issues:

```bash
# Find complex yesNoUI
grep -rn "yesNoUI({" [FORM-PATH]/pages/

# Find old imports
grep -rn "web-component-patterns/" [FORM-PATH]/pages/

# Find uncalled radioSchema
grep -rn ": radioSchema[,\s]" [FORM-PATH]/pages/

# Find duplicate imports
grep -A 5 "^import" [FORM-PATH]/pages/*.js | grep -B 1 -A 1 "^--"
```

## Reference Form

Compare all patterns to: `src/applications/simple-forms/21p-601/pages/`

This is the source of truth for correct patterns.
