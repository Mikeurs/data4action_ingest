# dsdi databricks Ingestion

ETL process to support dsdi databricks data ingestion from Citeline and CEDAR/CTMS. Full documentation on Sharepoint: https://beigeneo365.sharepoint.com/:f:/s/GSSS/EqaAHGOrmaZKpO-1B2FSyv0BFvnexfpOu9xH0R5PkZMmVA?e=sDs1S1


## Git flow

The flow for implementing an update is:

Create feature branch -> Merge to staging branch -> Merge to main branch. 

Direct commits to staging and main are not allowed. Only merge to main from staging. Increment the version number before merging to main. Only merge complete features to staging.

![](./docs/images/staging-gitflow.png)


## Deployment

The CI/CD pipeline for this project creates container images in the project container registry. The containers are tagged with the branch name. The execution server can then pull the appropriate container depending on the environment:

- The "main" branch corresponds to the production environment. The production execution server should pull the image tagged "main".
- The "staging" branch corresponds to the validation environment. The validation execution server should pull the image tagged "staging".
- Any other branch will have its own tag. The development execution server can pull any branch's image for testing purposes.

The run-*.sh file at the top level of the repository is intended to be run on the validation and production execution servers. It will pull the appropriate image based on the hostname.

- The act of merging to the staging branch constitutes a deployment to the validation environment.
- The act of merging to the main branch constitutes a deployment to the production environment.
