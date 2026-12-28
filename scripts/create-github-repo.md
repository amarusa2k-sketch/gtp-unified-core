# Create the private GitHub repository

1. Sign in to the GTP-owned GitHub organisation/account.
2. Create a **Private** repository named `gtp-unified-core`.
3. Do not initialize with a README (this package already contains one).
4. From this folder, run:

```bash
git init
git add .
git commit -m "Initial GTP Foundation v1.0 scaffold"
git branch -M main
git remote add origin git@github.com:YOUR_GTP_ORG/gtp-unified-core.git
git push -u origin main
```

5. Enable branch protection, required pull-request review, secret scanning and dependency alerts.
6. Replace `YOUR_GTP_ORG` with the actual GTP GitHub organisation. Never share a personal access token in chat or commit it to the repository.
