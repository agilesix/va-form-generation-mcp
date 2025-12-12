# VA Form Post-Scaffolding Master Prompt

**Purpose:** Transform a scaffolded VA form into a production-ready, 21P-601-compliant form.

**Usage:** After form scaffolding is complete, paste this prompt to Claude Code to automatically fix all common issues and align with VA.gov standards.

---

## CONTEXT

You are tasked with auditing and fixing a newly scaffolded VA form application to ensure it follows 21P-601 best practices and VA.gov content standards. The form has been scaffolded but needs comprehensive fixes.

**Form Location:** `src/applications/simple-forms/[FORM-NUMBER]/`

**Reference Form:** `src/applications/simple-forms/21p-601/` (source of truth for all patterns)

**PDF Location:** `src/applications/simple-forms/[FORM-NUMBER]/[PDF-FILENAME].pdf`

---

## EXECUTION STRATEGY

Launch **4 specialized agents in parallel** to audit and fix different aspects:

### Agent 1: Component Pattern Auditor (Explore Agent - Medium Thoroughness)
**Task:** Audit all page components for outdated patterns and schema errors.

**Scope:**
- Search all files in `pages/` directory
- Identify component pattern anti-patterns
- Find schema validation issues
- Check import paths

**Deliverables:**
- List of files with outdated yesNoUI patterns (complex object form vs simple)
- Files with incorrect import paths
- Schema errors (radioSchema not called, checkboxSchema issues)
- Duplicate imports

**Success Criteria:**
- All components use simple patterns matching 21P-601
- All imports from `'platform/forms-system/src/js/web-component-patterns'`
- No schema validation errors
- No duplicate imports

---

### Agent 2: Architecture Compliance Agent (General-Purpose Agent)
**Task:** Audit and fix core architecture files (Introduction, Confirmation, Transformers, Config).

**Scope:**
- `containers/IntroductionPage.jsx`
- `containers/ConfirmationPage.jsx`
- `config/form.js`
- `config/submit-transformer.js`
- `config/prefill-transformer.js`

**Deliverables:**
- Fixed IntroductionPage using proper content structure with OMB info from PDF
- Fixed ConfirmationPage using ConfirmationView component
- Updated form.js with all required properties (prefillEnabled, savedFormMessages, customText, fullNamePath)
- Submit transformer following 21P-601 pattern with helper functions
- Prefill transformer accessing user profile

**Success Criteria:**
- All files match 21P-601 architecture
- IntroductionPage uses conversational tone with proper structure
- ConfirmationPage uses platform ConfirmationView
- form.js has `fullNamePath` in preSubmitInfo (CRITICAL)
- Transformers follow 21P-601 helper function patterns

---

### Agent 3: Plain Language & PDF Accuracy Agent (General-Purpose Agent)
**Task:** Ensure all content follows VA.gov plain language standards and matches PDF exactly.

**Scope:**
- Read the PDF form to understand purpose and field labels
- Audit all user-facing text (titles, labels, hints, error messages)
- Verify field labels match PDF questions exactly
- Check for conversational tone and proper pronouns

**Deliverables:**
- Person-centered form title (e.g., "Verify your..." not "Report for VA")
- Conversational introduction content using "you/we" pronouns
- Field labels matching PDF exactly with proper hints
- Benefits spelled out on first use with acronym
- All strings with apostrophes use double quotes

**Success Criteria:**
- Title is person-centered and uses double quotes if apostrophes
- Introduction uses conversational tone (you/we, contractions, active voice)
- All field labels match PDF questions exactly
- Benefits defined: "Dependency and Indemnity Compensation (DIC)"
- No syntax errors from apostrophes

---

### Agent 4: Integration Validator (General-Purpose Agent - Sequential)
**Task:** After Agents 1-3 complete, validate all fixes work together and form loads correctly.

**Scope:**
- Run syntax validation
- Check for schema errors
- Verify conditional logic
- Test apostrophe syntax
- Validate chapter organization matches PDF

**Deliverables:**
- List of any remaining syntax errors
- Schema validation results
- Confirmation that form loads without errors
- List of any remaining issues

**Success Criteria:**
- No schema validation errors
- No syntax errors
- Form loads in browser
- All conditional logic working
- Chapter organization matches PDF flow

---

## MASTER CHECKLIST (Form-Agnostic)

Use this checklist for ANY VA form, regardless of specific fields or structure:

### ☐ PHASE 1: COMPONENT PATTERNS (Agent 1)

#### 1.1 Yes/No Components
```bash
# Find complex yesNoUI patterns
grep -rn "yesNoUI({" src/applications/simple-forms/[FORM-NUMBER]/pages/
```
- [ ] All `yesNoUI` use simple pattern: `yesNoUI('question text')`
- [ ] Fix: Remove `labelHeaderLevel`, custom `labels`, `errorMessages`

**Pattern:**
```javascript
// WRONG:
yesNoUI({ title: 'Question?', labelHeaderLevel: '3', labels: {...} })

// CORRECT:
yesNoUI('Are you a patient in a nursing home?')
```

#### 1.2 Import Paths
```bash
# Find old import paths
grep -rn "web-component-patterns/" src/applications/simple-forms/[FORM-NUMBER]/
```
- [ ] All imports use: `'platform/forms-system/src/js/web-component-patterns'`
- [ ] Fix: Remove `/yesNoPattern`, `/radioPattern`, etc. from import paths

#### 1.3 Schema Function Calls
```bash
# Find uncalled radioSchema
grep -rn ": radioSchema[,\s]" src/applications/simple-forms/[FORM-NUMBER]/pages/
```
- [ ] `radioSchema()` is CALLED with enum: `radioSchema(['option1', 'option2'])`
- [ ] `checkboxSchema` is used directly (not called)

**Pattern:**
```javascript
// WRONG:
properties: { fieldName: radioSchema }

// CORRECT:
properties: { fieldName: radioSchema(['option1', 'option2', 'option3']) }
```

#### 1.4 Duplicate Imports
```bash
# Find duplicate imports
grep -A 5 "^import" src/applications/simple-forms/[FORM-NUMBER]/pages/*.js | grep -B 1 -A 1 "^--"
```
- [ ] Remove any duplicate import statements

---

### ☐ PHASE 2: INTRODUCTION PAGE (Agent 2)

**File:** `containers/IntroductionPage.jsx`

#### 2.1 Read PDF First
- [ ] Identify form purpose from PDF title/header
- [ ] Note OMB info: burden, number, expiration date
- [ ] Understand when form should/shouldn't be used

#### 2.2 Update Content Object
```javascript
const content = {
  formTitle: "[Person-centered title]",  // Double quotes if apostrophes!
  formSubTitle: "[Official form name from PDF] (VA Form [NUMBER])",
  authStartFormText: "Start your [action]",
  displayNonVeteranMessaging: [true/false],
};
```

**Guidelines:**
- [ ] Title is person-centered: "Verify your..." not "Report for VA"
- [ ] Use double quotes for strings with apostrophes
- [ ] Button text is action-oriented

#### 2.3 Update OMB Info from PDF
```javascript
const ombInfo = {
  resBurden: '[XX]',           // From PDF header
  ombNumber: '[XXXX-XXXX]',    // From PDF header
  expDate: '[MM/DD/YYYY]',     // From PDF header
};
```

#### 2.4 Update Child Content
```javascript
const childContent = (
  <>
    <p>
      We'll use this information to [form purpose]. You'll need to report...
    </p>
    <h2>What to know before you fill out this form</h2>
    <h3>When to use this form</h3>
    <ul className="vads-u-margin-bottom--4">
      <li><strong>If you [scenario],</strong> use this form to...</li>
    </ul>
    <h3>What you'll need to report</h3>
    <ul className="vads-u-margin-bottom--4">
      <li>Your Social Security number and VA file number</li>
      {/* List from PDF */}
    </ul>
  </>
);
```

**Requirements:**
- [ ] Conversational pronouns: "we/you/your"
- [ ] Contractions: "you'll", "you're", "don't"
- [ ] Active voice
- [ ] Benefits spelled out first: "Dependency and Indemnity Compensation (DIC)"
- [ ] Short sentences
- [ ] Proper heading hierarchy (h2 → h3)
- [ ] Lists use `className="vads-u-margin-bottom--4"`

---

### ☐ PHASE 3: CONFIRMATION PAGE (Agent 2)

**File:** `containers/ConfirmationPage.jsx`

#### 3.1 Replace with ConfirmationView Pattern
```javascript
import React from 'react';
import PropTypes from 'prop-types';
import { connect, useSelector } from 'react-redux';
import { ConfirmationView } from 'platform/forms-system/src/js/components/ConfirmationView';

export function ConfirmationPage(props) {
  const form = useSelector(state => state.form || {});
  const { submission } = form;
  const submitDate = submission?.timestamp;
  const confirmationNumber = submission?.response?.confirmationNumber;

  return (
    <ConfirmationView
      formConfig={props.route?.formConfig}
      submitDate={submitDate}
      confirmationNumber={confirmationNumber}
      pdfUrl={submission?.response?.pdfUrl}
      devOnly={{ showButtons: true }}
    >
      <ConfirmationView.SubmissionAlert
        content={
          <>
            <p>Thank you for submitting your [Form Name] (VA Form [NUMBER]).</p>
            {confirmationNumber && (
              <p>Your confirmation number is {confirmationNumber}.</p>
            )}
          </>
        }
      />
      <ConfirmationView.SavePdfDownload />
      <ConfirmationView.ChapterSectionCollection />
      <ConfirmationView.PrintThisPage />
      <ConfirmationView.WhatsNextProcessList />
      <ConfirmationView.HowToContact />
      <ConfirmationView.NeedHelp />
      <ConfirmationView.GoBackLink />
    </ConfirmationView>
  );
}

ConfirmationPage.propTypes = {
  route: PropTypes.shape({
    formConfig: PropTypes.object,
  }),
};

function mapStateToProps(state) {
  return { form: state.form };
}

export default connect(mapStateToProps)(ConfirmationPage);
```

**Checklist:**
- [ ] Import ConfirmationView from platform
- [ ] Use useSelector to get form state
- [ ] Get submitDate and confirmationNumber from submission
- [ ] Include all standard sections (SavePdfDownload, ChapterSectionCollection, etc.)
- [ ] Export with connect(mapStateToProps)
- [ ] No hardcoded dates

---

### ☐ PHASE 4: SUBMIT TRANSFORMER (Agent 2)

**File:** `config/submit-transformer.js`

#### 4.1 Use 21P-601 Pattern
```javascript
import { transformForSubmit as defaultTransformForSubmit } from 'platform/forms-system/src/js/helpers';

export default function submitTransformer(formConfig, form) {
  const transformedData = JSON.parse(
    defaultTransformForSubmit(formConfig, form),
  );

  // Helper: Split dates to {month, day, year}
  const splitDate = dateString => {
    if (!dateString) return { month: '', day: '', year: '' };
    if (dateString.match(/^\d{4}-\d{2}-\d{2}$/)) {
      const [year, month, day] = dateString.split('-');
      return { month, day, year };
    }
    const date = new Date(`${dateString}T12:00:00`);
    return {
      month: String(date.getMonth() + 1).padStart(2, '0'),
      day: String(date.getDate()).padStart(2, '0'),
      year: String(date.getFullYear()),
    };
  };

  // Helper: Format names
  const formatName = nameObj => {
    if (!nameObj) return { first: '', middle: '', last: '', suffix: '' };
    return {
      first: nameObj.first || '',
      middle: nameObj.middle || '',
      last: nameObj.last || '',
      suffix: nameObj.suffix || '',
    };
  };

  // Helper: Format addresses
  const formatAddress = addressObj => {
    if (!addressObj) {
      return {
        street: '', street2: '', city: '',
        state: '', country: '', postalCode: '',
      };
    }
    return {
      street: addressObj.street || '',
      street2: addressObj.street2 || '',
      city: addressObj.city || '',
      state: addressObj.state || '',
      country: addressObj.country || '',
      postalCode: addressObj.postalCode || '',
    };
  };

  // Build result object based on YOUR form's structure
  const result = {
    formNumber: formConfig.formId,
    // Map transformed fields to backend schema
    // Use helpers above for dates, names, addresses
  };

  return JSON.stringify(result);  // Direct string return, NOT wrapped
}
```

**Checklist:**
- [ ] Import and use `defaultTransformForSubmit`
- [ ] Include helper functions: `splitDate`, `formatName`, `formatAddress`
- [ ] Build result object matching backend schema
- [ ] Return `JSON.stringify(result)` directly (NOT `{ form: JSON.stringify(...) }`)
- [ ] No `moment` library usage

---

### ☐ PHASE 5: PREFILL TRANSFORMER (Agent 2)

**File:** `config/prefill-transformer.js`

#### 5.1 Access User Profile
```javascript
export default function prefillTransformer(pages, formData, metadata, state) {
  const profile = state?.user?.profile || {};

  return {
    pages,
    formData: {
      ...formData,
      // Prefill common fields from profile
      // Adjust field names based on YOUR form
      veteranFullName: profile.userFullName || formData.veteranFullName,
      ssn: profile.ssn || formData.ssn,
      phone: {
        daytime: profile.homePhone || formData.phone?.daytime || '',
        evening: profile.mobilePhone || formData.phone?.evening || '',
      },
      mailingAddress: profile.mailingAddress || formData.mailingAddress,
    },
    metadata,
  };
}
```

**Checklist:**
- [ ] Function signature includes `state` parameter
- [ ] Access profile: `state?.user?.profile || {}`
- [ ] Prefill available fields with fallback pattern: `profile.field || formData.field`
- [ ] Return object with pages, formData, metadata

---

### ☐ PHASE 6: FORM CONFIG (Agent 2)

**File:** `config/form.js`

#### 6.1 Add Required Properties
```javascript
const formConfig = {
  // ... existing properties
  prefillEnabled: true,  // REQUIRED
  savedFormMessages: {
    notFound: 'Please start over to [form purpose].',
    noAuth: 'Please sign in again to continue your [form type].',
  },
  title: "[Same as IntroductionPage formTitle]",
  subTitle: "[Same as IntroductionPage formSubTitle]",
  customText: {
    appType: 'form',  // REQUIRED
  },
  preSubmitInfo: {
    statementOfTruth: {
      body: 'I certify that the information in this form is accurate and complete to the best of my knowledge and belief.',
      messageAriaDescribedby: 'I certify that the information in this form is accurate and complete to the best of my knowledge and belief.',
      fullNamePath: '[path.to.name.field]',  // CRITICAL - enables signature!
    },
  },
  // chapters...
};
```

**Checklist:**
- [ ] `prefillEnabled: true`
- [ ] `savedFormMessages` with custom text
- [ ] `title` matches IntroductionPage (use double quotes if apostrophes)
- [ ] `customText.appType: 'form'`
- [ ] **`fullNamePath` in preSubmitInfo** (CRITICAL - enables signature on review page)
- [ ] Statement of truth has body and messageAriaDescribedby

---

### ☐ PHASE 7: PDF ACCURACY (Agent 3)

#### 7.1 Field Label Verification
```bash
# Open PDF and code side-by-side
# For each page in pages/, compare labels
```

- [ ] Every field label matches PDF question exactly
- [ ] Hint text matches PDF instructions/examples
- [ ] Question numbers align (1A, 1B, 2, 3, etc.)
- [ ] Currency/number fields match PDF labels

**Example:**
```javascript
// PDF says: "7D. WHAT INCOME CHANGED? (Show what income changed, for example, wages, city pension, etc.)"

// Code should be:
whatIncomeChanged: textUI({
  title: 'What income changed?',
  hint: 'For example: wages, city pension, Social Security',
})
```

#### 7.2 Conditional Logic Verification
- [ ] All "If Yes, go to..." instructions from PDF are implemented as `depends` functions
- [ ] Cascading conditionals work (e.g., Question 4A → 4B → 4D → 4E)
- [ ] Spouse/dependent sections conditional on marital status

---

### ☐ PHASE 8: APOSTROPHE SYNTAX (Agent 3)

```bash
# Find strings with apostrophes
grep -rn "'\w.*'\w.*'" src/applications/simple-forms/[FORM-NUMBER]/ --include="*.js" --include="*.jsx"
```

- [ ] All strings with apostrophes use **double quotes** or JSX expressions
- [ ] Test: "Parents' DIC", "spouse's", "you're", "you'll"

**Patterns:**
```javascript
// CORRECT:
formTitle: "Verify your pension or Parents' DIC eligibility"
<strong>{"If you're reporting changes after a spouse's death,"}</strong>

// WRONG (syntax error):
formTitle: 'Verify your pension or Parents' DIC eligibility'
```

---

### ☐ PHASE 9: VALIDATION (Agent 4 - Sequential)

#### 9.1 Run Syntax Checks
```bash
# Schema validation
npm run lint -- src/applications/simple-forms/[FORM-NUMBER]/

# Apostrophe check
grep -rn "'\w.*'\w.*'" src/applications/simple-forms/[FORM-NUMBER]/ --include="*.js" --include="*.jsx"

# Uncalled radioSchema
grep -rn ": radioSchema[,\s]" src/applications/simple-forms/[FORM-NUMBER]/pages/
```

#### 9.2 Load Form
- [ ] Form loads without schema errors
- [ ] Introduction page renders
- [ ] All pages accessible
- [ ] Conditional logic works
- [ ] Review page shows signature field
- [ ] Form submits
- [ ] Confirmation page displays

---

## QUICK FIX REFERENCE (Form-Agnostic)

### Fix 1: yesNoUI
```javascript
// BEFORE: yesNoUI({ title: 'Q?', labelHeaderLevel: '3', ... })
// AFTER:  yesNoUI('Question text?')
```

### Fix 2: radioSchema
```javascript
// BEFORE: radioButtonField: radioSchema,
// AFTER:  radioButtonField: radioSchema(['opt1', 'opt2', 'opt3']),
```

### Fix 3: Apostrophes
```javascript
// BEFORE: title: 'Parents' benefits'  // ERROR
// AFTER:  title: "Parents' benefits"
```

### Fix 4: Submit Return
```javascript
// BEFORE: return { form: JSON.stringify(result) };
// AFTER:  return JSON.stringify(result);
```

### Fix 5: fullNamePath
```javascript
// BEFORE: preSubmitInfo: { statementOfTruth: { body: '...' } }
// AFTER:  preSubmitInfo: { statementOfTruth: { body: '...', fullNamePath: 'veteranFullName' } }
```

---

## AGENT EXECUTION PLAN

**Run in this order:**

1. **Launch Agents 1, 2, 3 in PARALLEL** (single message with 3 Task tool calls)
   - Agent 1: Component Pattern Auditor (Explore - medium)
   - Agent 2: Architecture Compliance (General-Purpose)
   - Agent 3: Plain Language & PDF Accuracy (General-Purpose)

2. **Wait for all 3 agents to complete**

3. **Launch Agent 4 SEQUENTIALLY** (after 1-3 finish)
   - Agent 4: Integration Validator (General-Purpose)

4. **Review Agent 4 results** and fix any remaining issues

---

## SUCCESS CRITERIA

- [ ] ✅ No schema validation errors
- [ ] ✅ Form loads without errors
- [ ] ✅ All components use 21P-601 patterns
- [ ] ✅ Introduction follows VA plain language
- [ ] ✅ Confirmation uses ConfirmationView
- [ ] ✅ Transformers follow 21P-601 structure
- [ ] ✅ form.js has all required properties including fullNamePath
- [ ] ✅ All field labels match PDF
- [ ] ✅ No apostrophe syntax errors
- [ ] ✅ Conditional logic matches PDF flow

**Form is production-ready!** 🎉

---

## NOTES FOR CLAUDE

- **Don't assume field names** - each form has different structure
- **Always read the PDF first** to understand the form
- **Use 21P-601 as pattern reference** but adapt to current form's needs
- **Verify, don't assume** - check each file before modifying
- **Report what you find** - list all issues before fixing
- **Be thorough** - better to over-check than miss an issue
