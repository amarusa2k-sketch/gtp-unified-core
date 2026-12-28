# GTP Admin Portal

Private staff portal, separate from customer authentication and public navigation.

Initial routes:
- `/admin/login`
- `/admin/overview`
- `/admin/customers`
- `/admin/accounts`
- `/admin/transactions`
- `/admin/fiat`
- `/admin/crypto`
- `/admin/exchange`
- `/admin/cards`
- `/admin/compliance`
- `/admin/risk`
- `/admin/reports`
- `/admin/staff`
- `/admin/settings`

AM is the Super Admin display identity. Do not hardcode an admin account or bypass MFA/RBAC. Provision identities through the approved identity provider and controlled invitation process.
