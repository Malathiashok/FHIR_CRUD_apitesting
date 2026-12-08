# FHIR API Testing (HAPI FHIR R4)

API testing of the public HAPI FHIR R4 server (https://hapi.fhir.org/baseR4) using Postman and Newman. Resource tested: Patient.

## What's covered
- CRUD: create, read, update, delete, verify deletion (410)
- Search parameters: family, gender, _id, birthdate (ge/lt), _count, _summary
- Negative cases: invalid JSON, wrong resource type, invalid values, unknown search parameter, delete twice, PUT to a deleted patient

## Folders
- collections/ - Postman collections (negative cases: before and after the fix)
- reports/ - Newman HTML, JUnit and JSON reports
- testcases/ - test case sheet and bug report (CSV)

## How to run
Install Newman and the HTML reporter:

npm install -g newman newman-reporter-htmlextra

Run a collection:

newman run "collections/<collection-file>.json" --env-var "baseUrl=https://hapi.fhir.org/baseR4" -r cli,htmlextra --reporter-htmlextra-export reports/report.html

## Bugs
Defects are tracked in GitHub Issues (BUG-001 to BUG-004):
- BUG-001: PUT test was sent as POST
- BUG-002: delete tests used the wrong variable and ran in the wrong order
- BUG-003: negative tests asserted 201 where the server correctly returns 400
- BUG-004: create requests returned 412 because test data was not unique

Each bug was reproduced in the "before" run and verified in the "after" run.
