#!/usr/bin/env bash
# Create labels + GitHub Issues. Run inside your repo after: gh auth login
set -e

gh label create bug --color d73a4a --force
gh label create test-defect --color fbca04 --force
gh label create test-data --color c5def5 --force
gh label create postman --color ff6c37 --force
gh label create validation --color 0e8a16 --force
gh label create severity:high --color b60205 --force
gh label create severity:medium --color d93f0b --force

gh issue create --title 'BUG-001: '"'"'PUT to a deleted patient'"'"' request is sent with POST instead of PUT' --label bug,test-defect,postman,severity:high --body '**Severity:** High | **Priority:** P1 | **Type:** Test script defect
**Collection:** FHIR-Negative_cases
**Request(s):** PUT to a deleted patient
**Environment:** HAPI FHIR R4 public sandbox (https://hapi.fhir.org/baseR4); Postman collection run via Newman/Postman CLI

### Steps to reproduce
1. Open FHIR-Negative_cases collection
2. Inspect request '"'"'PUT to a deleted patient'"'"'
3. Note method is POST, URL {{baseUrl}}/Patient/{{patientId}}
4. Run the request

### Expected
PUT {{baseUrl}}/Patient/{{patientId}} so the test exercises update-on-deleted-resource (200/201 or 409/410).

### Actual
CONFIRMED by Newman run: request sent as POST to /Patient/{id} returned 400; assertion '"'"'Status is 200/201 or 409/410'"'"' failed with '"'"'expected 400 to be one of [200,201,409,410]'"'"'.

### Suggested fix
Change method to PUT. Ensure the patient is deleted first (see BUG-002).

**Linked test cases:** NEG-06'
gh issue create --title 'BUG-002: Negative-collection delete/PUT cases use wrong variable and run in the wrong order' --label bug,test-defect,postman,severity:high --body '**Severity:** High | **Priority:** P1 | **Type:** Test script / data-flow defect
**Collection:** FHIR-Negative_cases
**Request(s):** Create patient for delete cases; first_delete; Delete same Patient twice; PUT to a deleted patient
**Environment:** HAPI FHIR R4 public sandbox (https://hapi.fhir.org/baseR4); Postman collection run via Newman/Postman CLI

### Steps to reproduce
1. Run FHIR-Negative_cases top to bottom in the Collection Runner/Newman
2. '"'"'create a patient to work with delete cases'"'"' stores the id in {{lifeId}}
3. '"'"'first_delete'"'"' and '"'"'Delete same Patient twice'"'"' call DELETE on {{patientId}}, not {{lifeId}}
4. Note execution order: '"'"'Delete same Patient twice'"'"' and '"'"'first_delete'"'"' run BEFORE the create-for-delete request; '"'"'PUT to a deleted patient'"'"' runs before any delete of its patient

### Expected
Create -> first_delete (lifeId) -> verify 410 -> second delete ('"'"'already deleted'"'"') -> PUT to deleted, all on the same id and in that order.

### Actual
CONFIRMED by Newman run (earlier '"'"'not reproduced'"'"' was premature): '"'"'Delete same Patient twice'"'"' deleted {{patientId}} but asserted the id {{lifeId}} (message had Patient/1117575, expected 1117576); '"'"'first_delete'"'"' deleted {{patientId}} but verified {{lifeId}}, so GET returned 200 instead of 410. Delete requests also ran before the create-for-delete request.

### Suggested fix
Use {{lifeId}} consistently for all delete-lifecycle requests; reorder: create-for-delete -> first_delete -> Delete twice -> PUT to deleted.

**Linked test cases:** NEG-06, NEG-14, NEG-15, NEG-16'
gh issue create --title 'BUG-003: Invalid gender/birthDate negative tests assert 201 Created together with an OperationOutcome error' --label bug,test-defect,validation,severity:medium --body '**Severity:** Medium | **Priority:** P2 | **Type:** Test assertion defect (server behaves correctly)
**Collection:** FHIR-Negative_cases
**Request(s):** invalid_gender; empty_birthdate
**Environment:** HAPI FHIR R4 public sandbox (https://hapi.fhir.org/baseR4); Postman collection run via Newman/Postman CLI

### Steps to reproduce
1. Run '"'"'invalid_gender'"'"' (gender='"'"'banana'"'"') and '"'"'empty_birthdate'"'"' (birthDate='"'"'not-a-date'"'"')
2. Compare assertions: '"'"'Status code is 201 Created'"'"' vs '"'"'Response is OperationOutcome with severity error'"'"'
3. Note empty_birthdate body also contains a trailing comma/blank line, i.e. it is malformed JSON, so the failure may be a parse error rather than a date-validation error

### Expected
Invalid values rejected with 400 (or 422) and an OperationOutcome with severity error/fatal. Test should assert 400/422.

### Actual
CONFIRMED by Newman run: server correctly returns 400 + OperationOutcome (severity error) for gender='"'"'banana'"'"' and birthDate='"'"'not-a-date'"'"'. Only the assertion '"'"'Status code is 201 Created'"'"' fails ('"'"'expected 400 but got 400'"'"' mismatch: got 400, expected 201). No server validation gap.

### Suggested fix
Change status assertion to 400 (or oneOf [400,422]); fix empty_birthdate body to valid JSON so only birthDate is invalid.

**Linked test cases:** NEG-07, NEG-08'
gh issue create --title 'BUG-004: Create requests return 412 (duplicate) because test data is not unique on re-run' --label bug,test-defect,test-data,severity:high --body '**Severity:** High | **Priority:** P1 | **Type:** Test data defect
**Collection:** FHIR-Negative_cases; FHIR CRUD - HAPI Sandbox
**Request(s):** Create Patient to work with PUT cases; create a patient to work with delete cases; 1. Create Patient
**Environment:** HAPI FHIR R4 public sandbox (https://hapi.fhir.org/baseR4); Postman collection run via Newman/Postman CLI

### Steps to reproduce
1. Run the collection once (creates Doe/Jeni and QaLifecycle patients)
2. Run it again with the same fixed names
3. Observe the Create requests

### Expected
201 Created with a new id on every run.

### Actual
412 Precondition Failed with an OperationOutcome (duplicate resource). No id is returned, patientId/lifeId keep stale values, and all dependent requests (Read, Update, Delete, PUT-to-deleted) fail. Cascades into BUG-002 symptoms.

### Suggested fix
Generate a unique family name in each Create request'"'"'s pre-request script (Date.now()), use it in the body and in later assertions, and clear patientId/lifeId before create.

**Linked test cases:** NEG-05, NEG-16, CRUD-01..05'
