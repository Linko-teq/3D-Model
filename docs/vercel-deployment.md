# 3D Model deployment checks

The existing Vercel project `structara/3-d-model` tracks `Linko-teq/3D-Model` on `main`. The production domain is https://3dmodel.linkoteq.com/. The Git connection was refreshed on 2026-12-20 after the repository transfer.

## Verify a release

1. Confirm the repository owner, project and branch in Vercel Git and Environment settings. Follow the repository link to verify the destination.
2. Check the CI and SEO results for the exact pull request revision. The private Structural Core dependency must resolve at the revision pinned in both package files. Keep build credentials outside the repository.
3. After merge, compare the production deployment commit with the merge revision. Confirm the deployment was created by Git before starting any manual recovery.
4. Confirm the production domain points to that deployment and the editor loads with its Beta label. An HTTP success on an older deployment alone does not verify the integration.

If a new build fails, preserve the last working deployment. Check the Git installation, branch tracking and the scope of the private dependency credential before retrying. Avoid widening preview access or disconnecting the project during diagnosis.
