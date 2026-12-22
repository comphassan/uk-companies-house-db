# Create the GitHub repository

## 1. Create an empty remote repository

1. Sign in at [GitHub](https://github.com/).
2. Select **New repository**.
3. Name it `uk-companies-house-db` (or the name required by your course).
4. Choose **Private** or **Public** according to course policy. Private is a sensible default while coursework and team details are being prepared; switch to public only if required and approved.
5. Leave **Add a README**, **.gitignore** and **license** unchecked. The local project already has a README and `.gitignore`, and a dataset licence has not yet been recorded.
6. Create the repository and copy its HTTPS URL, for example `https://github.com/YOUR-USERNAME/uk-companies-house-db.git`.

## 2. Upload the prepared local folder

Extract `uk-companies-house-db-github.zip` if you downloaded the ZIP. Open PowerShell in the extracted `uk-companies-house-db-github` folder, then run:

```powershell
git init -b main
git add .
git status
git commit -m "Add Companies House database project"
git remote add origin https://github.com/YOUR-USERNAME/uk-companies-house-db.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username. Before `git commit`, check `git status` to confirm no raw dataset, credentials, or private information is staged. The `.gitignore` excludes common CSV and database dump files, but still review the list manually.

If Git asks for identity, set the name and email you want associated with commits:

```powershell
git config --global user.name "Your Name"
git config --global user.email "your-github-email@example.com"
```

GitHub may open a browser sign-in when you push. Do not paste a password or access token into the project files.

## 3. Add genuine team contributions

Invite teammates from the repository’s **Settings → Collaborators** area if the repository is private. Have each member make real, reviewable commits for their work and update the contribution statement required by the brief. Do not create commits under another member’s identity.

## 4. Keep the repository safe and useful

- Do not add the raw Companies House CSV, database backups, credentials or personal-address extracts.
- Update the README with the exact input file/version, download date, database version and rebuild steps used by your group.
- Commit evidence templates only after replacing “Pending” with measured results and adding the actual chart files/notebook.
- Keep the report and presentation in `deliverables/` and revise them when the verified results change.
- Add a `LICENSE` only after confirming the licence you intend to apply to your own project code and that it is compatible with dataset terms. Dataset reuse terms should be recorded separately.
