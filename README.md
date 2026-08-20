# Salesforce River Mile Marker Map

A Salesforce DX reference implementation for normalizing river-mile marker data and exploring it on Lightning maps. It demonstrates a compact end-to-end feature: custom objects, data-quality fields, Apex query services, Lightning Web Components, record-page metadata, list views, tabs, and least-privilege access metadata.

This repository is a sanitized portfolio edition. It contains no customer records, Salesforce organization identifiers, deployment logs, credentials, retrieved organization metadata, or production datasets.

## What it demonstrates

- A normalized `Waterway__c` and `River_Mile_Marker__c` data model.
- Data-quality status, source coordinates, and derived display/sort fields.
- A cacheable, sharing-aware Apex controller that filters by waterway and mile range.
- A focused record map and a multi-marker explorer Lightning Web Component.
- Guardrails for invalid ranges, incomplete coordinates, and large result sets.
- Synthetic Apex tests that create all required records at test time.

## Architecture

```text
Public or synthetic source data
          |
          v
 Waterway__c 1 ---- * River_Mile_Marker__c
                            |
                 Apex query/controller layer
                            |
             +--------------+--------------+
             |                             |
   Record location map          Multi-marker explorer
```

The explorer returns at most 100 map markers while also reporting the full matching count. This keeps the Lightning map usable and makes truncation visible to the user.

## Repository layout

- `force-app/main/default/objects` — reusable Salesforce data model.
- `force-app/main/default/classes` — Apex controller and synthetic unit tests.
- `force-app/main/default/lwc` — record-map and explorer components.
- `force-app/main/default/flexipages`, `layouts`, `tabs`, and `permissionsets` — UI and access metadata.
- `manifest/package.xml` — explicit deployment manifest.
- `docs/PRIVACY_AND_SANITIZATION.md` — what was removed from the portfolio edition.

## Validate in a Salesforce sandbox

Prerequisites: Salesforce CLI and an authenticated sandbox alias. Do not deploy an unfamiliar project directly to production.

```powershell
sf project deploy validate --manifest manifest/package.xml --target-org YOUR_SANDBOX_ALIAS --test-level RunSpecifiedTests --tests RiverMileMarkerMapControllerTest
```

After a successful validation, deploy to the same sandbox:

```powershell
sf project deploy start --manifest manifest/package.xml --target-org YOUR_SANDBOX_ALIAS --test-level RunSpecifiedTests --tests RiverMileMarkerMapControllerTest
```

Assign the `River Mile Markers Admin` permission set, add synthetic marker records, and open the `River Mile Marker Map` tab. A target org may require local permission adjustments based on its security model.

## Test coverage

`RiverMileMarkerMapControllerTest` creates synthetic waterways and markers, verifies range filtering and option aggregation, and confirms invalid ranges are rejected. This portfolio export is statically validated locally; Apex execution requires an authenticated Salesforce sandbox and is intentionally not run against a company org during publication.

## Safety

- No credentials or authentication state are committed.
- No real records or geographic production datasets are included.
- No customer-specific application or profile metadata is included.
- The project is not a managed package and should be reviewed before deployment.

## License

MIT. See `LICENSE`.
