# Agent 2: Architecture Compliance

**Type:** General-Purpose Agent

## Task

Audit and rewrite core architecture files to follow 21P-601 patterns exactly.

## Scope

Fix these 5 critical files:
1. `containers/IntroductionPage.jsx`
2. `containers/ConfirmationPage.jsx`
3. `config/submit-transformer.js`
4. `config/prefill-transformer.js`
5. `config/form.js`

## Form Information

- **Form:** [FORM-NUMBER]
- **Path:** [FORM-PATH]
- **PDF:** [PDF-PATH]
- **Reference:** `src/applications/simple-forms/21p-601/`

## Tasks

### 1. IntroductionPage.jsx

**Read PDF first** to understand:
- Form purpose
- OMB burden info
- When to use / not use

**Then rewrite following 21P-601 pattern:**

```javascript
import React from 'react';
import PropTypes from 'prop-types';
import { IntroductionPageView } from '../../shared/components/IntroductionPageView';

const content = {
  formTitle: "[Person-centered title from PDF]",  // Use double quotes!
  formSubTitle: "[Official name] (VA Form [NUMBER])",
  authStartFormText: "Start your [action]",
  displayNonVeteranMessaging: false,
};

const ombInfo = {
  resBurden: '[XX]',        // From PDF
  ombNumber: '[XXXX-XXXX]', // From PDF
  expDate: '[MM/DD/YYYY]',  // From PDF
};

const childContent = (
  <>
    <p>
      We'll use this information to [purpose]. You'll need to report...
    </p>
    <h2>What to know before you fill out this form</h2>
    <h3>When to use this form</h3>
    <ul className="vads-u-margin-bottom--4">
      {/* Bulleted list from PDF */}
    </ul>
    <h3>What you'll need to report</h3>
    <ul className="vads-u-margin-bottom--4">
      {/* List from PDF */}
    </ul>
  </>
);

export const IntroductionPage = ({ route }) => (
  <IntroductionPageView route={route} content={content} ombInfo={ombInfo} childContent={childContent} />
);

// PropTypes...
export default IntroductionPage;
```

**Requirements:**
- Title is person-centered ("Verify your..." not "Report for VA")
- Use double quotes if apostrophes
- Conversational tone (you/we, contractions, active voice)
- Benefits spelled out first: "Dependency and Indemnity Compensation (DIC)"

### 2. ConfirmationPage.jsx

**Replace with ConfirmationView pattern from 21P-601:**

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
      <ConfirmationView.SubmissionAlert content={<>...</>} />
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

ConfirmationPage.propTypes = { /* ... */ };

function mapStateToProps(state) {
  return { form: state.form };
}

export default connect(mapStateToProps)(ConfirmationPage);
```

### 3. submit-transformer.js

**Follow 21P-601 pattern exactly:**

```javascript
import { transformForSubmit as defaultTransformForSubmit } from 'platform/forms-system/src/js/helpers';

export default function submitTransformer(formConfig, form) {
  const transformedData = JSON.parse(defaultTransformForSubmit(formConfig, form));

  // Copy these helper functions from 21P-601:
  const splitDate = dateString => { /* ... */ };
  const formatName = nameObj => { /* ... */ };
  const formatAddress = addressObj => { /* ... */ };

  // Build result based on THIS form's structure
  const result = {
    formNumber: formConfig.formId,
    // Transform fields...
  };

  return JSON.stringify(result);  // Direct return, NOT wrapped!
}
```

**Critical:**
- No `moment` library
- Return `JSON.stringify(result)` NOT `{ form: JSON.stringify(result) }`
- Include all three helper functions

### 4. prefill-transformer.js

```javascript
export default function prefillTransformer(pages, formData, metadata, state) {
  const profile = state?.user?.profile || {};

  return {
    pages,
    formData: {
      ...formData,
      // Prefill from profile with fallbacks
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

### 5. form.js

**Add ALL required properties:**

```javascript
const formConfig = {
  // ... existing properties
  prefillEnabled: true,  // REQUIRED
  savedFormMessages: {
    notFound: 'Please start over to [form purpose].',
    noAuth: 'Please sign in again to continue your [form type].',
  },
  title: "[Match IntroductionPage formTitle]",  // Use double quotes!
  subTitle: "[Match IntroductionPage formSubTitle]",
  customText: {
    appType: 'form',  // REQUIRED
  },
  preSubmitInfo: {
    statementOfTruth: {
      body: 'I certify that the information in this form is accurate and complete to the best of my knowledge and belief.',
      messageAriaDescribedby: 'I certify that the information in this form is accurate and complete to the best of my knowledge and belief.',
      fullNamePath: '[path.to.name.field]',  // CRITICAL!!!
    },
  },
  // chapters...
};
```

**CRITICAL:** The `fullNamePath` enables the signature field on the review page. Without it, there's no signature!

## Deliverable

```markdown
# Agent 2 Report: Architecture Compliance

## Files Fixed

- [x] containers/IntroductionPage.jsx
  - Person-centered title
  - OMB info from PDF
  - Conversational content

- [x] containers/ConfirmationPage.jsx
  - Uses ConfirmationView
  - All standard sections included

- [x] config/submit-transformer.js
  - Uses defaultTransformForSubmit
  - Helper functions from 21P-601
  - Direct string return

- [x] config/prefill-transformer.js
  - Accesses user profile
  - Proper fallbacks

- [x] config/form.js
  - prefillEnabled: true
  - savedFormMessages
  - customText.appType
  - fullNamePath in preSubmitInfo ✅

## Summary

All core architecture files now follow 21P-601 patterns.
Form should be ready for Agent 4 validation.
```

## Reference

Compare all changes to `src/applications/simple-forms/21p-601/`
