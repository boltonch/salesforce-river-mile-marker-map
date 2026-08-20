# Privacy and sanitization

This public repository was created from a private operational workspace by selecting reusable source metadata only and giving it a new Git history.

Excluded from the public edition:

- Company and customer names, branded Salesforce applications, profiles, and logos.
- Salesforce organization IDs, user identifiers, validation/deployment IDs, and Bulk API job IDs.
- Production CSV files, record IDs, geographic datasets, import results, and verification reports.
- Retrieved production metadata and environment-specific deployment artifacts.
- Objects that depended on private organization-specific `Contract__c` and `Vessel__c` schemas.
- Local Codex configuration, agent notes, and filesystem paths.

The included Apex test data is synthetic (`Test River`, `TEST-WATERWAY`, and generated coordinates). The repository should still be subjected to the receiving organization's normal security, metadata, and deployment review.
