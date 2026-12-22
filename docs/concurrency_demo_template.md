# Concurrency demonstration record

No concurrency script or transcript was included in the supplied source. Complete this using a disposable test row/database and the course-approved environment.

- Database product/version:
- Isolation level:
- Test company identifier or safe fixture:
- Session A steps and timestamps:
- Session B steps and timestamps:
- Lock wait/conflict observed:
- Resolution (commit, rollback, retry, or other):
- Final company status:
- Audit rows created:
- Evidence file or screenshot location:

Suggested scenario: Session A begins a transaction and updates a test company's status without committing. Session B attempts a conflicting update to the same row. Record the wait, commit Session A, observe Session B resume, then inspect the final status and `company_status_audit`. Clean up the fixture after recording evidence.
