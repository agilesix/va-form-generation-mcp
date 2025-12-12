# Agent 4: Integration Validator

**Type:** General-Purpose Agent (Sequential - runs AFTER agents 1-3)

## Task

Validate all fixes from Agents 1-3 and ensure the form loads correctly.

## Form Information

- **Form:** [FORM-NUMBER]
- **Path:** [FORM-PATH]
- **PDF:** [PDF-PATH]

## Prerequisites

**WAIT until Agents 1, 2, 3 have completed their tasks before running this validation.**

## Validation Checks

### 1. Schema Validation

**Check for uncalled radioSchema:**
```bash
grep -rn ": radioSchema[,\s]" [FORM-PATH]/pages/
```

**Expected:** No results (all radioSchema should be called)

**If found:**
```javascript
// WRONG:
properties: { field: radioSchema }

// Should be:
properties: { field: radioSchema(['opt1', 'opt2']) }
```

### 2. Apostrophe Syntax

**Check for syntax errors:**
```bash
grep -rn "'\w.*'\w.*'" [FORM-PATH]/ --include="*.js" --include="*.jsx"
```

**Expected:** Only results should be from JSON files or array elements

**If found in strings:** Fix to use double quotes

### 3. Import Paths

**Check for old patterns:**
```bash
grep -rn "web-component-patterns/" [FORM-PATH]/
```

**Expected:** No results with `/yesNoPattern`, `/radioPattern`, etc.

**Should all be:**
```javascript
from 'platform/forms-system/src/js/web-component-patterns'
```

### 4. Lint Check

**Run linter:**
```bash
npm run lint -- [FORM-PATH]/
```

**Expected:** No errors (warnings are OK)

### 5. Form Config Validation

**Check critical properties exist in form.js:**

```javascript
// Must have:
prefillEnabled: true
savedFormMessages: { ... }
customText: { appType: 'form' }
preSubmitInfo: {
  statementOfTruth: {
    body: '...',
    messageAriaDescribedby: '...',
    fullNamePath: '...',  // CRITICAL!
  }
}
```

**Verify fullNamePath:**
- [ ] fullNamePath property exists
- [ ] Points to correct field name (matches form structure)
- [ ] Field contains name data

### 6. Transformer Validation

**Check submit-transformer.js:**
```javascript
// Must import:
import { transformForSubmit as defaultTransformForSubmit } from 'platform/forms-system/src/js/helpers';

// Must return:
return JSON.stringify(result);  // NOT { form: JSON.stringify(result) }
```

**Check prefill-transformer.js:**
```javascript
// Must have state parameter:
function prefillTransformer(pages, formData, metadata, state)

// Must access profile:
const profile = state?.user?.profile || {};
```

### 7. Component Pattern Validation

**Verify yesNoUI patterns:**
```bash
grep -rn "yesNoUI({" [FORM-PATH]/pages/
```

**Expected:** No results (all should be simple `yesNoUI('question')`)

### 8. Conditional Logic Check

**Review form.js chapters:**
- [ ] Spouse chapters have `depends` on marital status
- [ ] Conditional pages have proper `depends` functions
- [ ] Cascading conditionals work (e.g., nursing home → dates → Medicaid)

### 9. PDF Alignment

**Verify chapter organization matches PDF sections:**
- [ ] Questions appear in same order as PDF
- [ ] All PDF questions are represented
- [ ] Conditional branching matches PDF flow

### 10. Load Test (Manual)

**If possible, attempt to load form:**
```bash
cd [WORKSPACE-PATH]
npm run watch
# Navigate to form in browser
```

**Check:**
- [ ] Form loads without errors
- [ ] Introduction page renders
- [ ] All pages accessible
- [ ] Conditional logic works
- [ ] Review page shows signature field
- [ ] Can navigate through entire form

## Deliverable

```markdown
# Agent 4 Report: Integration Validation

## Validation Results

### ✅ Schema Validation
- No uncalled radioSchema found
- All schema objects properly configured

### ✅ Apostrophe Syntax
- No syntax errors found
- All apostrophe strings use double quotes

### ✅ Import Paths
- All imports use modern path
- No old pattern imports found

### ✅ Lint Check
- No errors
- [X warnings - acceptable]

### ✅ Form Config
- prefillEnabled: true ✓
- savedFormMessages: configured ✓
- customText.appType: 'form' ✓
- fullNamePath: '[field path]' ✓

### ✅ Transformers
- submit-transformer uses defaultTransformForSubmit ✓
- Returns stringified JSON directly ✓
- prefill-transformer accesses user profile ✓

### ✅ Component Patterns
- All yesNoUI use simple pattern ✓
- No complex object forms found ✓

### ✅ Conditional Logic
- Spouse chapters conditional on marital status ✓
- All conditional pages have proper depends ✓
- Cascading conditionals implemented ✓

### ✅ PDF Alignment
- Chapter order matches PDF ✓
- All questions represented ✓
- Conditional flow matches PDF ✓

### ⚠️ Load Test
[If able to test:]
- Form loads: [✓ / ✗]
- Introduction renders: [✓ / ✗]
- Signature field present: [✓ / ✗]

## Issues Found

[If any issues remain:]
- [ ] Issue 1: Description (Priority: High/Medium/Low)
- [ ] Issue 2: Description

## Summary

**Status:** [PASS / NEEDS FIXES]

**Ready for:**
- [x] Commit
- [x] PR submission
- [ ] Manual testing (recommended)

All automated checks passed. Form follows 21P-601 patterns and VA.gov standards.
```

## On Failure

If validation fails:
1. **Document the issue clearly**
2. **Identify which agent's work needs fixing**
3. **Suggest specific fixes**
4. **Re-run after fixes applied**

## Success Criteria

All of these must be true:
- ✅ No schema errors
- ✅ No syntax errors
- ✅ Lint passes
- ✅ fullNamePath exists
- ✅ Transformers follow 21P-601
- ✅ Components use modern patterns
- ✅ Content follows plain language
- ✅ Labels match PDF
