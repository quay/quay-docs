---
title: Use Project Quay
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Use Project Quay { #use-quay }

You can use Project Quay to store container images in repositories and manage access with read and write permissions. This guide explains users, organizations, the tenancy model, and common UI and API operations.

Project Quay container image registries serve as centralized hubs for storing container images. Users of Project Quay can create repositories to effectively manage images and grant specific read (pull) and write (push) permissions to the repositories as deemed necessary. Administrative privileges expand these capabilities, allowing users to perform a broader set of tasks, like the ability to add users and control default settings.

!!! note

    API endpoints in this guide are associated with entries in the Project Quay API guide. That guide provides more information about each endpoint, such as response codes and optional query parameters.

## Project Quay tenancy model { #user-org-intro_use-quay }

The Project Quay tenancy model defines how users, organizations, and repositories relate. You can use this model to organize access and ownership in the registry.

### Tenancy model { #tenancy-model }

The tenancy model describes users, organizations, teams, and robot accounts in Project Quay. You can use these entities to control repository access and collaboration.

![Tenancy model](../images/178_Quay_architecture_0821_tenancy_model.png)

- **Organizations** provide a way of sharing repositories under a common namespace that does not belong to a single user. Instead, these repositories belong to several users in a shared setting, such as a company.
- **Teams** provide a way for an Organization to delegate permissions. Permissions can be set at the global level (for example, across all repositories), or on specific repositories. They can also be set for specific sets, or groups, of users.
- **Users** can log in to a registry through the web UI or a by using a client like Podman and using their respective login commands, for example, `$ podman login`. Each user automatically gets a user namespace, for example, `<quay-server.example.com>/<user>/<username>`, or `quay.io/<username>` if you are using Quay.io.
- **Superusers** have enhanced access and privileges through the **Super User Admin Panel** in the user interface. Superuser API calls are also available, which are not visible or accessible to normal users.
- **Robot accounts** provide automated access to repositories for non-human users like pipeline tools. Robot accounts are similar to OpenShift Container Platform **Service Accounts**. Permissions can be granted to a robot account in a repository by adding that account like you would another user or team.

## Enabling and using the Project Quay API { #enabling-using-the-api }

The Project Quay API provides endpoints to automate registry tasks such as repository, user, and image management. You can integrate these endpoints into your existing workflows.

Detailed instructions for how to use the Project Quay API are available in the Project Quay API guide. That guide covers the following topics:

- Project Quay token types, including OAuth 2 access tokens, robot account tokens, and OCI referrers tokens, and how to generate these tokens.
- Enabling the Project Quay API by configuring your `config.yaml` file.
- How to use the Project Quay API by passing in your OAuth 2 account token into the desired endpoint.
- API examples, including one generic example of how an administrator might automate certain tasks.

**Additional resources**

- [Project Quay API guide](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index)

## User accounts overview { #user-create }

A user account is an authenticated identity on Project Quay that can create repositories, push and pull images, and manage access. You can create and delete users in the UI or by using the API.

### Create a user account by using the UI { #creating-user-account-quay-ui }

To create a new user account in Project Quay, you can use the Super User Admin Panel in the UI.

**Prerequisites**

- You are logged into your Project Quay deployment as a superuser.

.Procedure 1.  Log in to your Project Quay repository as the superuser. 1.  In the navigation pane, select your account name, and then click **Super User Admin Panel**. 1.  Click the **Users** icon in the column. 1.  Click the **Create User** button. 1.  Enter the new user’s Username and Email address, and then click the **Create User** button. 1.  You are redirected to the **Users** page, where there is now another Project Quay user.

```
    :::note

    You might need to refresh the **Users** page to show the additional user. 
    
    :::

1.  On the **Users** page, click the **Options** cogwheel associated with the new user. A drop-down menu appears, as shown in the following figure:

    ![Select Options drop-down to change user passwords](/images/user-options.png)
1.  Click **Change Password**.
1.  Add the new password, and then click **Change User Password**. 

    The new user can now use that username and password to log in using the web UI or through their preferred container client, like Podman.
```

### Create a user account by using the Project Quay API { #creating-user-account-quay-api }

To create a user account in Project Quay as a superuser, you can use the Project Quay API.

**Prerequisites**

- You are logged into your Project Quay deployment as a superuser.
- You have created an OAuth access token.

**Procedure**

1. Enter the following command to create a new user by using the `POST /api/v1/superuser/users/` endpoint:

    ```terminal
    $ curl -X POST -H "Authorization: Bearer <bearer_token>" -H "Content-Type: application/json" -d '{
      "username": "newuser",
      "email": "newuser@example.com"
    }' "https://<quay-server.example.com>/api/v1/superuser/users/"
    ```

    ```terminal title="Example output"
    {"username": "newuser", "email": "newuser@example.com", "password": "123456789", "encrypted_password": "<example_encrypted_password>/JKY9pnDcsw="}
    ```

2. Navigate to your Project Quay registry endpoint, for example, `quay-server.example.com` and log in with the username and password generated from the API call. In this scenario, the username is `newuser` and the password is `123456789`. Alternatively, you can log in to the registry with the CLI. For example:

    ```terminal
    $ podman login <quay-server.example.com>
    ```

    ```terminal title="Example output"
    username: newuser
    password: 123456789
    ```

3. Optional. You can obtain a list of all users, including superusers, by using the `GET /api/v1/superuser/users/` endpoint:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/superuser/users/"
    ```

    !!! note

        The `GET /api/v1/superuser/users/` endpoint only returns users and superusers if `AUTHENTICATION_TYPE: Database` is set in your `config.yaml` file. It does not work for `LDAP` authentication types.

    ```terminal title="Example output"
    {"users": [{"kind": "user", "name": "quayadmin", "username": "quayadmin", "email": "quay@quay.com", "verified": true, "avatar": {"name": "quayadmin", "hash": "b28d563a6dc76b4431fc7b0524bbff6b810387dac86d9303874871839859c7cc", "color": "#17becf", "kind": "user"}, "super_user": true, "enabled": true}, {"kind": "user", "name": "newuser", "username": "newuser", "email": "newuser@example.com", "verified": true, "avatar": {"name": "newuser", "hash": "f338a2c83bfdde84abe2d3348994d70c34185a234cfbf32f9e323e3578e7e771", "color": "#9edae5", "kind": "user"}, "super_user": false, "enabled": true}]}
    ```

### Delete a user by using the UI { #deleting-user-ui }

To delete a user account from Project Quay, you can use the Super User Admin Panel in the UI.

After you delete the user, any repositories that the user had in their private account become unavailable.

!!! note

    In some cases, when accessing the **Users** tab in the **Superuser Admin Panel** of the Project Quay UI, you might encounter a situation where no users are listed. Instead, a message appears, indicating that Project Quay is configured to use external authentication, and users can only be created in that system.

    This error occurs for one of two reasons:

    - The web UI times out when loading users. When this happens, users are not accessible to perform any operations on.
    - On LDAP authentication. When a userID is changed but the associated email is not. Currently, Project Quay does not allow the creation of a new user with an old email address.

    When this happens, you must delete the user using the Project Quay API.

**Prerequisites**

- You are logged into your Project Quay deployment as a superuser.

.Procedure 1.  Log in to your Project Quay repository as the superuser. 1.  In the navigation pane, select your account name, and then click **Super User Admin Panel**. 1.  Click the **Users** icon in the navigation pane. 1.  Click the **Options** cogwheel beside the user to be deleted. 1.  Click **Delete User**, and then confirm deletion by clicking **Delete User**.

### Delete a user by using the Project Quay API { #deleting-user-cli-api }

To delete a user account from Project Quay as a superuser, you can use the Project Quay API.

!!! warning

    After deleting the user, any repositories that this user had in their private account become unavailable.

**Prerequisites**

- You are logged into your Project Quay deployment as a superuser.
- You have created an OAuth access token.

**Procedure**

1. Enter the following `DELETE /api/v1/superuser/users/{username}` command to delete a user from the command line:

    ```terminal
    $ curl -X DELETE -H "Authorization: Bearer <insert token here>" https://<quay-server.example.com>/api/v1/superuser/users/<username>
    ```

2. The CLI does not return information when deleting a user from the CLI. To confirm deletion, you can check the Project Quay UI by navigating to **Superuser Admin Panel** → **Users**, or by entering the following `GET /api/v1/superuser/users/` command. You can then check to see if they are present.

    !!! note

        The `GET /api/v1/superuser/users/` endpoint only returns users and superusers if `AUTHENTICATION_TYPE: Database` is set in your `config.yaml` file. It does not work for `LDAP` authentication types.

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/superuser/users/"
    ```

## Organizations overview { #organizations-overview }

Organizations in Quay group users, repositories, and teams under a shared namespace for centralized access control. Administrators can assign roles and permissions to teams and users within an organization.

Other useful information about organizations includes the following:

- You cannot have an organization embedded within another organization. To subdivide an organization, you use teams.

- Organizations cannot contain users directly. You must first add a team, and then add one or more users to each team.

    !!! note

        Individual users can be added to specific repositories inside of an organization. Consequently, those users are not members of any team on the **Repository Settings** page. The **Collaborators View** on the **Teams and Memberships** page shows users who have direct access to specific repositories within the organization without needing to be part of that organization specifically.

- Teams can be set up in organizations as just members who use the repositories and associated images, or as administrators with special privileges for managing the Organization.

Users can create their own organization to share repositories of container images. This can be done through the Quay UI, or through API if you have an OAuth token for standalone or Operator-based deployments.

### Create an organization by using the UI { #org-create }

To create an organization in Quay, you can use the UI. You set an organization name and then manage repositories and teams under that namespace.

In context of organizations, the contact email is used for the following purposes:

- Quota warnings notifications
- Quota errors notifications
- Organization account recovery
- Billing notifications

Use the following procedure to create a new organization by using the UI.

**Procedure**

1. Log in to your Project Quay registry.

2. Click **Organization** in the navigation pane.

3. Click **Create Organization**.

4. Enter an **Organization Name**, for example, `testorg`.

5. Optional: Enter an **Email** for the organization. If not specified, notifications default to the organization owners.

    !!! note

        Multiple organizations can share the same organization email address, such as a team distribution list. By default, the address cannot match a user account email unless `FEATURE_ORG_SHARED_EMAIL` is enabled.

6. Click **Create**.

    Now, your example organization should populate under the **Organizations** page.

### Create an organization by using the Project Quay API { #org-create-api }

To create an organization in Project Quay, you can call the organization API endpoint with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Enter the following command to create a new organization by using the `POST /api/v1/organization/` endpoint:

    ```terminal
    $ curl -X POST   -H "Authorization: Bearer <bearer_token>" -H "Content-Type: application/json"   -d '{
        "name": "<new_organization_name>"
      }'   "https://<quay-server.example.com>/api/v1/organization/"
    ```

    ```terminal title="Example output"
    "Created"
    ```

2. After creation, you can change organization details, such as adding an email address, with the `PUT /api/v1/organization/{orgname}` command. For example:

    ```terminal
    $ curl -X PUT "https://<quay-server.example.com>/api/v1/organization/<orgname>" \
      -H "Authorization: Bearer <access_token>" \
      -H "Content-Type: application/json" \
      -d '{
            "email": "<org_email>",
            "invoice_email": <true/false>,
            "invoice_email_address": "<billing_email>"
          }'
    ```

    ```terminal title="Example output"
    {"name": "test", "email": "new-contact@test-org.com", "avatar": {"name": "test", "hash": "a15d479002b20f211568fd4419e76686d2b88a4980a5b4c4bc10420776c5f6fe", "color": "#aec7e8", "kind": "user"}, "is_admin": true, "is_member": true, "teams": {"owners": {"name": "owners", "description": "", "role": "admin", "avatar": {"name": "owners", "hash": "6f0e3a8c0eb46e8834b43b03374ece43a030621d92a7437beb48f871e90f8d90", "color": "#c7c7c7", "kind": "team"}, "can_view": true, "repo_count": 0, "member_count": 1, "is_synced": false}}, "ordered_teams": ["owners"], "invoice_email": true, "invoice_email_address": "billing@test-org.com", "tag_expiration_s": 1209600, "is_free_account": true, "quotas": [{"id": 2, "limit_bytes": 10737418240, "limits": [{"id": 1, "type": "Reject", "limit_percent": 90}]}], "quota_report": {"quota_bytes": 0, "configured_quota": 10737418240, "running_backfill": "complete", "backfill_status": "complete"}}
    ```

### Organization settings { #organization-settings-v2-ui }

To manage organization settings in Quay, you can use the v2 UI. You can update organization details and related configuration options.

With Quay, some basic organization settings can be adjusted by using the UI. This includes adjusting general settings, such as the e-mail address associated with the organization, and *time machine* settings, which allows administrators to adjust when a tag is garbage collected after it is permanently deleted.

Use the following procedure to alter your organization settings by using the v2 UI.

**Procedure**

1. On the v2 UI, click **Organizations**.

2. Click the name of the organization that you will create the robot account for, for example, `test-org`.

3. Click the **Settings** tab.

4. Optional. Enter or update the organization **Email** for the organization in the **Email** field. This email receives automated system alerts including quota warnings, security notifications, and build failures.

    !!! note

        Multiple organizations can share the same organization email address. By default, the address cannot match a user account email unless `FEATURE_ORG_SHARED_EMAIL` is enabled.

5. Optional. Set the allotted time for the **Time Machine** feature to one of the following:

    - **A few seconds**
    - **A day**
    - **7 days**
    - **14 days**
    - **A month**

6. Click **Save**.

### Delete an organization by using the UI { #org-delete }

To permanently delete an organization in Quay, you can use the v2 UI.

**Procedure**

1. On the **Organizations** page, select the name of the organization you want to delete, for example, `testorg`.

2. Click the **More Actions** drop down menu.

3. Click **Delete**.

    !!! note

        On the **Delete** page, there is a **Search** input box. With this box, users can search for specific organizations to ensure that they are properly scheduled for deletion. For example, if a user is deleting 10 organizations and they want to ensure that a specific organization was deleted, they can use the **Search** input box to confirm said organization is marked for deletion.

4. Confirm that you want to permanently delete the organization by typing **confirm** in the box.

5. Click **Delete**.

    After deletion, you are returned to the **Organizations** page.

    !!! note

        You can delete more than one organization at a time by selecting multiple organizations, and then clicking **More Actions** → **Delete**.

### Delete an organization by using the Project Quay API { #org-delete-api }

To delete an organization in Project Quay, you can call the organization API endpoint with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Enter the following command to delete an organization by using the `DELETE /api/v1/organization/{orgname}` endpoint:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      "https://<quay-server.example.com>/api/v1/organization/<organization_name>"
    ```

2. The CLI does not return information when you delete an organization. To confirm deletion, you can check the Project Quay UI, or you can enter the `GET /api/v1/organization/{orgname}` command to see if details are returned for the deleted organization:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>"
    ```

    ```terminal title="Example output"
    {"detail": "Not Found", "error_message": "Not Found", "error_type": "not_found", "title": "not_found", "type": "http://<quay-server.example.com>/api/v1/error/not_found", "status": 404}
    ```

## Project Quay repository overview { #use-quay-create-repo }

A repository provides a central location for storing a related set of container images that share a namespace in Quay. You can group repositories under namespaces for individual users, teams, or organizations.

For example, you might have a namespace for your personal projects, one for your company, or one for a specific team within your organization.

Quay provides users with access controls for their repositories. Users can make a repository public, meaning that anyone can pull, or download, the images from it, or users can make it private, restricting access to authorized users or teams.

Private repositories provide control over the users that have access to your images by allowing you to define users or teams who can push to, or pull from, the repository, thereby enhancing the security of your registry.

!!! note

    These features are only available for paid plans on Quay.io. The free tier of Quay.io does not allow for private repositories. You must upgrade to a paid tier of Quay.io to create a private repository. For more information, see "Information about Quay.io pricing".

You can create a repository in Project Quay in several ways, depending on your use case:

- You can push an image with the relevant `podman` or `docker` command.
- You can use the Project Quay UI.
- On standalone or Operator-based deployments, you can use the Project Quay API.
- For OCI artifacts, for example, a large-language model (LLM) or machine learning application, you can use `skopeo` or `oras` to copy the artifact to your repository.

!!! note

    For Quay.io users, if you push an image through the command-line interface (CLI) without first creating a repository on the UI, the created repository is set to **Private**, regardless of the plan you have. Create a repository on the Quay.io UI before you push an image. Quay.io checks the plan status and does not allow creation of a private repository if a plan is not active.

### Create a repository by using the UI { #creating-an-image-repository-via-the-ui }

To create an image repository in Quay, you can use the UI. You select a namespace and set a repository name and visibility.

Use the following procedure to create a repository using the Quay UI.

**Procedure**

1. Click **Repositories** on the navigation pane.

2. Click **Create Repository**.

3. Select a namespace, for example, **quayadmin**, and then enter a **Repository name**, for example, `testrepo`.

    !!! warning

        Do not use the following words in your repository name:

        - `build`
        - `trigger`
        - `tag`
        - `notification`

        When these words are used for repository names, users are unable access the repository, and are unable to permanently delete the repository. Attempting to delete these repositories returns the following error: `Failed to delete repository <repository_name>, HTTP404 - Not Found.`

4. Click **Create**.

    Now, your example repository should populate under the **Repositories** page.

5. Optional. Click **Settings** → **Repository visibility** → **Make private** to set the repository to private.

### Create a repository by using Podman { #creating-an-image-repository-via-docker }

To create a repository in Project Quay, you can push an image with Podman. The push creates the repository if it does not already exist.

If you push an image through the command-line interface (CLI) without first creating a repository on the UI, the created repository is set to **Private**.

!!! note

    Quay.io users should create a repository on the Quay.io UI before pushing an image. Quay.io checks the plan status and does not allow creation of a private repository if a plan is not active.

**Prerequisites**

- You have download and installed the `podman` CLI.
- You have logged into your registry.
- You have pulled an image, for example, busybox.

**Procedure**

1. Pull a sample page from an example registry. For example:

    ```terminal
    $ sudo podman pull busybox
    ```

    ```terminal title="Example output"
    Trying to pull docker.io/library/busybox...
    Getting image source signatures
    Copying blob 4c892f00285e done
    Copying config 22667f5368 done
    Writing manifest to image destination
    Storing signatures
    22667f53682a2920948d19c7133ab1c9c3f745805c14125859d20cede07f11f9
    ```

2. Tag the image on your local system with the new repository and image name. For example:

    ```terminal
    $ podman tag docker.io/library/busybox quay.io/quayadmin/busybox:test
    ```

3. Push the image to the registry. Following this step, you can use your browser to see the tagged image in your repository.

    ```terminal
    $ podman push --tls-verify=false quay.io/quayadmin/busybox:test
    ```

    ```terminal title="Example output"
    Getting image source signatures
    Copying blob 6b245f040973 done
    Copying config 22667f5368 done
    Writing manifest to image destination
    Storing signatures
    ```

### Create a repository by using Skopeo { #creating-an-image-repository-via-skopeo-copy }

To create a repository in Project Quay when Podman cannot pull an artifact type, you can use the skopeo copy command to copy the artifact from a source registry.

In some cases, the `podman` CLI tool is unable to pull certain artifact types, for example, `application/x-mlmodel`, or other AI/ML artifacts. Attempting to use `podman pull` with this artifact type results in the following error:

```terminal
Error: parsing image configuration: unsupported image-specific operation on artifact with type "application/x-mlmodel"
```

As an alternative, you can use `skopeo copy` to copy an artifact from one location to your Project Quay repository.

**Prerequisites**

- You have installed the `skopeo` CLI.
- You have logged in to a source registry (in this example, `\registry.redhat.io`) and have a valid authentication file (`~/.docker/config.json`). Alternatively, you can provide credentials by using the `--src-username` and `--src-password` parameters when running a command with the `skopeo` CLI.
- You have logged in to your Project Quay repository.
- Depending on the size of your AI/ML artifact, you might have to prepare your registry to accept large artifacts.

**Procedure**

- Use the `skopeo copy` command on an artifact to copy the artifact to your Project Quay repository. For example:

    ```terminal
    $ sudo skopeo copy --dest-tls-verify=false --all \
      --src-username <source_username> --src-password <source_password> \
      --src-authfile ~/.docker/config.json \
      --dest-username <username> --dest-password <password> \
      docker://registry.redhat.io/rhelai1/granite-8b-code-instruct:1.4-1739210683 \
      docker://quay-server.example.com/<namespace>/granite-8b-code-instruct:latest
    ```

    where:

    `--dest-tls-verify=false`
    :   Specifies that SSL/TLS verification for the destination registry is disabled. This parameter is optional.

    `--all`
    :   Specifies that all image manifests are copied, including multi-architecture images. This parameter is optional.

    `--src-username` / `--src-password`
    :   Specifies the source registry credentials. This parameter is optional. If you are not logged into a registry, you can pass in the source registry credentials with these parameters.

    `--src-authfile`
    :   Specifies the path to your Docker authentication file. Typically located at `~/.docker/config.json`. This parameter is optional.

    `--dest-username` / `--dest-password`
    :   Specifies your Project Quay registry username and password.

    `docker://registry.redhat.io/...`
    :   Specifies the source image or artifact from the Red Hat container registry. Ensure that you are logged in to the registry and that you can pull the image.

    `docker://quay-server.example.com/...`
    :   Specifies the URL of your Project Quay repository appended with a namespace and the name of the image.

    ```terminal title="Example output"
    Getting image source signatures
    Checking if image destination supports signatures
    Copying blob 9538fa2b8ad9 done   | 
    Copying blob 491ae95f59a2 done   | 
    Copying blob 01196d075d77 done   | 
    Copying blob e53a4633c992 done   | 
    Copying blob c266e9cfa731 done   | 
    Copying blob dae0e701d9b2 done   | 
    Copying blob 1e227a2c78d8 done   | 
    Copying blob 94ff9338861b done   | 
    Copying blob 2f2bba45146f done   | 
    Copying blob d3b4df07a0ce done   | 
    Copying blob f533a8dbb852 done   | 
    Copying config 44136fa355 done   | 
    Writing manifest to image destination
    Storing signatures
    ```

**Next steps**

- After you have pushed a machine learning artifact to your Project Quay repository, you can view tag information by using the UI or view model card information by using the UI.

**Additional resources**

- [Preparing your registry to accept large artifacts](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/manage_red_hat_quay/index#preparing-registry-large-artifacts)

### Create a repository by using the API { #creating-an-image-repository-via-the-api }

To create an image repository in Project Quay, you can use the API.

For standalone or Operator-based deployments, private repositories can be created by using the API and specifying the ` visibility:  `private\`\` option.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following command to create a repository using the [`POST /api/v1/repository`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#createrepo) endpoint:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -d '{
        "repository": "<new_repository_name>",
        "visibility": "<private>",
        "description": "<This is a description of the new repository>."
      }' \
      "https://quay-server.example.com/api/v1/repository"
    ```

    ```terminal title="Example output"
    {"namespace": "quayadmin", "name": "<new_repository_name>", "kind": "image"}
    ```

### Delete a repository by using the UI { #deleting-repository-v2 }

To delete an image repository in Quay, you can use the UI. You remove the repository and its tags from the selected namespace.

**Prerequisites**

- You have created a repository.

**Procedure**

1. On the **Repositories** page of the v2 UI, check the box of the repository that you want to delete, for example, `quayadmin/busybox`.

2. Click the **Actions** drop-down menu.

3. Click **Delete**.

4. Type **confirm** in the box, and then click **Delete**.

    After deletion, you are returned to the **Repositories** page.

### Delete a repository by using the Project Quay API { #deleting-repository-api }

To delete a repository from Project Quay, you can use the API.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following command to delete a repository using the [`DELETE /api/v1/repository/{repository}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#deleterepository) endpoint:

    ```terminal
    $ curl -X DELETE   -H "Authorization: Bearer <bearer_token>" "<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>"
    ```

2. The CLI does not return information when deleting a repository from the CLI. To confirm deletion, you can check the Project Quay UI, or you can enter the following [`GET /api/v1/repository/{repository}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#getrepo) command to see if details are returned for the deleted repository:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <bearer_token>" "<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>"
    ```

    Example output

    ```terminal
    {"detail": "Not Found", "error_message": "Not Found", "error_type": "not_found", "title": "not_found", "type": "http://quay-server.example.com/api/v1/error/not_found", "status": 404}
    ```

## Project Quay Robot Account overview { #allow-robot-access-user-repo }

A robot account provides automated, credential-based access to repositories in your registry, similar to OpenShift Container Platform service accounts. You can use robot accounts to grant container clients push and pull permissions without sharing personal credentials.

Setting up a Robot Account results in the following:

- Credentials are generated for the Robot Account.
- Repositories and images that the Robot Account can push and pull images from are identified.
- Generated credentials can be copied and pasted to use with different container clients, such as Docker, Podman, Kubernetes, Mesos, and so on, to access each defined repository.

You can use robot accounts to improve security in your Quay registry with advantages such as the following:

- Specifying repository access.
- Granular permissions, such as `Read` (pull) or `Write` (push) access. They can also be equipped with `Admin` permissions if warranted.
- Designed for CI/CD pipelines, system integrations, and other automation tasks, helping avoid credential exposure in scripts, pipelines, or other environment variables.
- Robot Accounts use tokens instead of passwords, so an administrator can revoke a compromised token.

Each Robot Account is limited to a single user namespace or Organization. For example, the Robot Account could provide access to all repositories for the user `quayadmin`. However, it cannot provide access to repositories that are not in the user’s list of repositories.

Robot Accounts can be created using the Project Quay UI, or through the CLI using the Project Quay API. After creation, Project Quay administrators can leverage more advanced features with Robot Accounts, such as keyless authentication.

### Create a robot account by using the UI { #creating-robot-account-v2-ui }

To automate access to your repositories, you can create a robot account by using the UI. Robot accounts generate credentials that container clients can use to push and pull images without a personal login.

**Procedure**

1. On the v2 UI, click **Organizations**.

2. Click the name of the organization that you create the robot account for, for example, `test-org`.

3. Click the **Robot accounts** tab → **Create robot account**.

4. In the **Provide a name for your robot account** box, enter a name, for example, `robot1`. The name of your Robot Account becomes a combination of your username plus the name of the robot, for example, `quayadmin+robot1`

5. Optional. The following options are available if desired:

    1. Add the robot account to a team.
    2. Add the robot account to a repository.
    3. Adjust the robot account’s permissions.

6. On the **Review and finish** page, review the information you have provided, then click **Review and finish**. The following alert appears: **Successfully created robot account with robot name: &lt;organization_name> + &lt;robot_name>**.

    Alternatively, if you tried to create a robot account with the same name as another robot account, you might receive the following error message: **Error creating robot account**.

7. Optional. You can click **Expand** or **Collapse** to reveal descriptive information about the robot account.

8. Optional. You can change permissions of the robot account by clicking the kebab menu → **Set repository permissions**. The following message appears: **Successfully updated repository permission**.

9. Optional. You can click the name of your robot account to obtain the following information:

    - **Robot Account**: Select this obtain the robot account token. You can regenerate the token by clicking **Regenerate token now**.
    - **Kubernetes Secret**: Select this to download credentials in the form of a Kubernetes pull secret YAML file.
    - **Podman**: Select this to copy a full `podman login` command line that includes the credentials.
    - **Docker Configuration**: Select this to copy a full `docker login` command line that includes the credentials.

### Create a robot account by using the Project Quay API { #creating-robot-account-api }

To automate access to your repositories, you can create a robot account by using the Project Quay API. You can create robot accounts for an organization or for your own user account.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

- Enter the following command to create a new robot account for an organization by using the `PUT /api/v1/organization/{orgname}/robots/{robot_shortname}` endpoint:

    ```terminal
    $ curl -X PUT   -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_name>"
    ```

    ```terminal title="Example output"
    {"name": "orgname+robot-name", "created": "Fri, 10 May 2024 15:11:00 -0000", "last_accessed": null, "description": "", "token": "<example_secret>", "unstructured_metadata": null}
    ```

- Enter the following command to create a new robot account for the current user with the `PUT /api/v1/user/robots/{robot_shortname}` endpoint:

    ```terminal
    $ curl -X PUT   -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/user/robots/<robot_name>"
    ```

    ```terminal title="Example output"
    {"name": "quayadmin+robot-name", "created": "Fri, 10 May 2024 15:24:57 -0000", "last_accessed": null, "description": "", "token": "<example_secret>", "unstructured_metadata": null}
    ```

### Bulk managing robot account repository access { #managing-robot-account-permissions-v2-ui }

To grant a robot account access to several repositories at once, you can set its permissions in bulk by using the UI.

**Prerequisites**

- You have created a robot account.
- You have created multiple repositories under a single organization.

**Procedure**

1. On the Project Quay v2 UI landing page, click **Organizations** in the navigation pane.

2. On the **Organizations** page, select the name of the organization that has multiple repositories. The number of repositories under a single organization can be found under the **Repo Count** column.

3. On your organization’s page, click **Robot accounts**.

4. For the robot account that you want to add to multiple repositories, click the kebab icon → **Set repository permissions**.

5. On the **Set repository permissions** page, check the boxes of the repositories that you want to add the robot account to. For example:

    ![Set repository permissions](../images/set-repository-permissions-robot-account.png)

6. Set the permissions for the robot account, for example, **None**, **Read**, **Write**, **Admin**.

7. Click **save**. An alert that says **Success alert: Successfully updated repository permission** appears on the **Set repository permissions** page, confirming the changes.

8. Return to the **Organizations** → **Robot accounts** page. Now, the **Repositories** column of your robot account shows the number of repositories that the robot account has been added to.

### Disable robot accounts { #disabling-robot-account }

To prevent users from creating new robot accounts, you can disable robot account creation in your Project Quay configuration file. This setting also blocks robot accounts required for repository mirroring, so review your mirroring setup first.

!!! warning

    Robot accounts are mandatory for repository mirroring. Setting the `ROBOTS_DISALLOW` configuration field to `True` breaks mirroring configurations. Users mirroring repositories should not set `ROBOTS_DISALLOW` to `True` in their `config.yaml` file. This is a known issue in Project Quay.

**Prerequisites**

- You have created multiple robot accounts.

**Procedure**

1. Update your `config.yaml` field to add the `ROBOTS_DISALLOW` variable, for example:

    ```yaml
    ROBOTS_DISALLOW: true
    ```

2. Restart your Project Quay deployment.

**Verification**

1. Navigate to your Project Quay repository.

2. Click the name of a repository.

3. In the navigation pane, click **Robot Accounts**.

4. Click **Create Robot Account**.

5. Enter a name for the robot account, for example, `<organization-name/username>+<robot-name>`.

6. Click **Create robot account** to confirm creation. The following message appears: `Cannot create robot account. Robot accounts have been disabled. Please contact your administrator.`

7. On the command-line interface (CLI), attempt to log in as one of the robot accounts by entering the following command:

    ```terminal
    $ podman login -u="<organization-name/username>+<robot-name>" -p="KETJ6VN0WT8YLLNXUJJ4454ZI6TZJ98NV41OE02PC2IQXVXRFQ1EJ36V12345678" <quay-server.example.com>
    ```

    The following error message is returned:

    ```terminal
    Error: logging into "<quay-server.example.com>": invalid username/password
    ```

8. You can pass in the `log-level=debug` flag to confirm that robot accounts have been deactivated:

    ```terminal
    $ podman login -u="<organization-name/username>+<robot-name>" -p="KETJ6VN0WT8YLLNXUJJ4454ZI6TZJ98NV41OE02PC2IQXVXRFQ1EJ36V12345678" --log-level=debug <quay-server.example.com>
    ```

    ```terminal
    ...
    DEBU[0000] error logging into "quay-server.example.com": unable to retrieve auth token: invalid username/password: unauthorized: Robot accounts have been disabled. Please contact your administrator.
    ```

### Regenerate a robot account token by using the Project Quay API { #regenerating-robot-account-api }

To replace a compromised or outdated robot account credential, you can regenerate a robot account token by using the Project Quay API for organization or user robots.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

- Enter the following command to regenerate a robot account token for an organization by using the `POST /api/v1/organization/{orgname}/robots/{robot_shortname}/regenerate` endpoint:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/organization/<orgname>/robots/<robot_shortname>/regenerate"
    ```

    ```terminal title="Example output"
    {"name": "test-org+test", "created": "Fri, 10 May 2024 17:46:02 -0000", "last_accessed": null, "description": "", "token": "<example_secret>"}
    ```

- Enter the following command to regenerate a robot account token for the current user by using the `POST /api/v1/user/robots/{robot_shortname}/regenerate` endpoint:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>/regenerate"
    ```

    ```terminal title="Example output"
    {"name": "quayadmin+test", "created": "Fri, 10 May 2024 14:12:11 -0000", "last_accessed": null, "description": "", "token": "<example_secret>"}
    ```

### Delete a robot account by using the UI { #deleting-robot-account-ui }

To remove a robot account that you no longer need, you can delete it by using the Project Quay UI.

**Procedure**

1. Log into your Project Quay registry:
2. Click the name of the Organization that has the robot account.
3. Click **Robot accounts**.
4. Check the box of the robot account to be deleted.
5. Click the kebab menu.
6. Click **Delete**.
7. Type `confirm` into the textbox, then click **Delete**.

### Delete a robot account by using the Project Quay API { #deleting-robot-account-api }

To remove a robot account that you no longer need, you can delete it by using the Project Quay API. You can delete robot accounts that belong to an organization or to your own user account.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Enter the following command to delete a robot account for an organization by using the `DELETE /api/v1/organization/{orgname}/robots/{robot_shortname}` endpoint:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>"
    ```

2. The CLI does not return information when deleting a robot account with the API. To confirm deletion, you can check the Project Quay UI, or you can enter the following `GET /api/v1/organization/{orgname}/robots` command to see if details are returned for the robot account:

    ```terminal
    $ curl -X GET   -H "Authorization: Bearer <bearer_token>"   "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots"
    ```

    ```terminal title="Example output"
    {"robots": []}
    ```

3. Enter the following command to delete a robot account for the current user with the `DELETE /api/v1/user/robots/{robot_shortname}` endpoint:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>"
    ```

4. The CLI does not return information when deleting a robot account for the current user with the API. To confirm deletion, you can check the Project Quay UI, or you can enter the following `GET /api/v1/user/robots/{robot_shortname}` command to see if details are returned for the robot account:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>"
    ```

    ```terminal title="Example output"
    {"message":"Could not find robot with specified username"}
    ```

### Robot API tokens { #robot-api-tokens-overview }

Robot API tokens are expiring, scoped credentials that a robot account uses to call the Project Quay management API. They are separate from the static push and pull token that every robot account holds.

A robot account has one static token primarily intended for registry access through Docker v2 endpoints; that token does not expire. A robot API token (`qro_`) is different in four ways:

- Dual usage: While designed for the management API, a `qro_` token and an exchanged federated token can also be used as the password for Dockeror OCI v2 registry authentication.
- Expiration: The robot API token expires after at most `90` days. Defaults is `30` days and capped at `90` days.
- Scopes: The robot API token carries a set of OAuth scopes that limit which management API operations it can perform.
- Multiple active tokens: A robot account can hold several active tokens at once, and each token can be managed and revoked individually.

Robot API tokens are prefixed with `qro_`. You send one as a bearer token on the management API, in the same way as an OAuth access token.

The access that a robot API token grants is the intersection of the token’s scopes and the robot account’s own permissions. A token with the `repo:read` scope lists only the repositories that the robot account has been granted access to. Adding a scope to a token does not grant the robot any permission that it does not already hold.

!!! warning

    Robot API tokens are a Technology Preview feature in Project Quay 5. Technology Preview features are not supported with Red Hat production service-level agreements (SLAs) and might not be functionally complete. Red Hat does not recommend using Technology Preview features in production environments. These features provide early access to upcoming product features, enabling customers to test functionality and provide feedback during the development process.

Robot API tokens require the `FEATURE_ROBOT_API_TOKENS` configuration field. You can limit how many active tokens a robot account holds by using the `API_TOKEN_MAXIMUM_TOKEN_COUNT` configuration field.

**Additional resources**

- [Technology Preview Features Support Scope](https://access.redhat.com/support/offerings/techpreview/)

#### Robot API token scopes { #robot-api-token-scopes }

Each robot API token carries one or more OAuth scopes that limit the management API operations it can perform. The Project Quay v2 UI presents these scopes by title rather than by scope string.

**Robot API token scopes**

<table>
<thead>
<tr>
  <th>Scope</th>
  <th>Title in the UI</th>
</tr>
</thead>
<tbody>
<tr>
  <td><code>org:admin</code></td>
  <td>Administer Organization</td>
</tr>
<tr>
  <td><code>repo:admin</code></td>
  <td>Administer Repositories</td>
</tr>
<tr>
  <td><code>repo:create</code></td>
  <td>Create Repositories</td>
</tr>
<tr>
  <td><code>repo:read</code></td>
  <td>View all visible repositories</td>
</tr>
<tr>
  <td><code>repo:write</code></td>
  <td>Read/Write to any accessible repositories</td>
</tr>
<tr>
  <td><code>super:user</code></td>
  <td>Super User Access</td>
</tr>
<tr>
  <td><code>user:admin</code></td>
  <td>Administer User</td>
</tr>
<tr>
  <td><code>user:read</code></td>
  <td>Read User Information</td>
</tr>
</tbody>
</table>


When you create a token by using the API, pass these scopes as a space-separated string in the `scope` field, for example, `repo:read user:read`.

The following restrictions apply:

- You can grant only the scopes that you hold yourself. A superuser is offered all eight scopes; other users are offered fewer. To list the scopes that you can grant for a given robot account, use the `mintable-scopes` endpoint.
- The `direct_user_login` scope cannot be granted to a robot API token.
- The `super:user` scope additionally requires the `FEATURE_SUPER_USERS` configuration field.
- A token must carry at least one scope. In the UI, **Create** stays disabled until you select a name and at least one scope.

A scope limits a token; it does not extend the robot account. The effective access of a token is the intersection of its scopes and the permissions that the robot account already holds.

#### Create a robot API token by using the UI { #creating-robot-api-token-ui }

To let a robot account call the Project Quay management API with an expiring, scoped credential, you can create a robot API token in the v2 UI. The token value is displayed once.

**Prerequisites**

- You have logged in as a user who can administer the organization.

- You have enabled the `FEATURE_ROBOT_API_TOKENS` configuration field.

- You have created an organization and a robot account.

- You have assigned the robot account appropriate team or repository permissions. A robot API token inherits the permissions of the robot account. A token generated for a robot with no assigned roles has no functional access.

    !!! note

        For CI/CD workloads, create a dedicated organization robot account with narrowly scoped permissions limited only to the required repositories and actions.

**Procedure**

1. On the v2 UI, click **Organizations**.

2. Click the name of your organization, for example, `test-org`.

3. Click the **Robot accounts** tab.

4. Click the name of your robot account. The credentials dialog opens on the **Robot Account** tab, which holds the static push and pull token of the robot.

5. Click the **API Tokens** tab.

6. Click **Create API token**.

7. In the **Create robot API token** dialog, enter the following information:

    - **Token name**: A name for the token, for example, `ci-pipeline`.

    - **Expiration**: `7 days`, `30 days`, or `90 days`. The default is `30 days`.

    - **Scopes**: Select at least one scope, for example, **View all visible repositories** and **Read User Information**.

        !!! note

            **Create** stays disabled until you have entered a name and selected at least one scope. You are offered only the scopes that you hold yourself.

8. Click **Create**. The **Robot API token created** dialog shows the token value.

    !!! warning

        The token value is displayed only once. Copy it before you close the dialog. You cannot retrieve it afterwards.

9. Copy the token value, then click **Done**.

**Verification**

- On the **API Tokens** tab, confirm that the token is listed in the table with its name, its scopes, its expiry as a UTC timestamp, its last accessed timestamp, and the user who created it.

#### Create a robot API token by using the API { #creating-robot-api-token-api }

To create a robot API token without using the UI, you can use the `POST /api/v1/organization/{orgname}/robots/{robot_shortname}/tokens` endpoint. The token value is returned only in the response to this call.

!!! warning

    The robot API token lifecycle endpoints require an authenticated user session, not a bearer token. The session must be recent, as set by the `FRESH_LOGIN_TIMEOUT` configuration field, which defaults to 10 minutes. Log in through the UI, then take the `Cookie` and `X-CSRF-Token` header values from a browser request to an `/api/v1/` path.

**Prerequisites**

- You have enabled the `FEATURE_ROBOT_API_TOKENS` configuration field.
- You have created an organization and a robot account.
- You have a recent authenticated session for a user who can administer the robot account.

**Procedure**

1. Optional: List the scopes that you can grant for this robot account by entering the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/mintable-scopes" \
      -H "Cookie: <session_cookie>" \
      -H "X-CSRF-Token: <csrf_token>"
    ```

2. Create the token by entering the following command:

    ```terminal
    $ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/tokens" \
      -H "Cookie: <session_cookie>" \
      -H "X-CSRF-Token: <csrf_token>" \
      -H "Content-Type: application/json" \
      -d '{
        "name": "ci-pipeline",
        "scope": "repo:read user:read",
        "expiration": 2592000
      }'
    ```

    where:

    `name`
    :   Required. A name for the token.

    `scope`
    :   Required. A space-separated list of scopes. The `direct_user_login` scope cannot be granted.

    `expiration`
    :   Optional. The lifetime of the token, in seconds. Defaults to 30 days. The maximum is 90 days; longer values are capped at 90 days.

    ```json title="Example output"
    {
      "uuid": "a1b2c3d4-0000-0000-0000-000000000000",
      "name": "ci-pipeline",
      "scope": "repo:read user:read",
      "expires_at": "2026-01-14T12:00:00Z",
      "created": "2025-12-15T12:00:00Z",
      "created_by": "quayadmin",
      "last_accessed": null,
      "token": "qro_<token_value>"
    }
    ```

    !!! warning

        The `token` field is returned only when the token is created. Subsequent list requests return the same fields without it.

3. Store the value of the `token` field.

    !!! note

        For a robot account that belongs to a user rather than an organization, use `/api/v1/user/robots/<robot_shortname>/tokens`. The request and response have the same shape.

#### List robot API tokens { #listing-robot-api-tokens }

To review which robot API tokens exist for a robot account, their scopes, and when they expire, you can use the v2 UI or the Project Quay management API.

**Prerequisites**

- You have enabled the `FEATURE_ROBOT_API_TOKENS` configuration field.
- You have created at least one robot API token.

**Procedure**

1. On the v2 UI, click **Organizations** and then click the name of your organization.

2. Click the **Robot accounts** tab, then click the name of your robot account.

3. Select the **API Tokens** tab to view the list of tokens generated for the robot account.

4. On the **API Tokens** page, you can review details for each token in the following table sections:

    1. **Token name**: The descriptive name assigned to the token.
    2. **Scopes**: The permissions and API scopes granted to the token.
    3. **Expires**: The expiration date or status of the token.
    4. **Last accessed**: The timestamp indicating when the individual token was last used.
    5. **Created by**: The user or account that generated the token.

5. To list tokens by using the API, enter the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/tokens" \
      -H "Cookie: <session_cookie>" \
      -H "X-CSRF-Token: <csrf_token>"
    ```

    ```json title="Example output"
    {
      "tokens": [
        {
          "uuid": "a1b2c3d4-0000-0000-0000-000000000000",
          "name": "ci-pipeline",
          "scope": "repo:read user:read",
          "expires_at": "2026-01-14T12:00:00Z",
          "created": "2025-12-15T12:00:00Z",
          "created_by": "quayadmin",
          "last_accessed": "2025-12-16T09:31:12Z"
        }
      ],
      "next_page": "<cursor>"
    }
    ```

    The endpoint returns results in pages of up to `50` tokens. When the `next_page` key is present in the response object, pass its value back as the `?next_page=` query parameter on subsequent requests to fetch the next page of tokens.

    !!! note

        The list response never includes the token value. Record the value when you create the token.

        The `last_accessed` timestamp is updated at most once per minute and is controlled by `OAUTH_TOKEN_LAST_ACCESSED_UPDATE_THRESHOLD_S`, which defaults to `60` seconds. Rapid sequential API requests within this window do not continuously update the timestamp.

        Expired tokens remain visible in the API Tokens list until they are explicitly revoked or deleted.

#### Authenticate to the management API with a robot API token { #using-robot-api-token }

To call the Project Quay management API as a robot account, send the robot API token as a bearer token in the `Authorization` header.

**Prerequisites**

- You have created a robot API token and recorded its value.

**Procedure**

- Call the management API by entering the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/user/" \
      -H "Authorization: Bearer <qro_token>"
    ```

    ```json title="Example output"
    {
      "username": "<organization_name>+<robot_shortname>",
      "...": "..."
    }
    ```

**Verification**

- Confirm that the `username` field in the response is the full name of your robot account, in the form `<organization_name>+<robot_shortname>`.

!!! note

    A request fails with `403` when the token lacks the scope that the endpoint requires, or when the robot account lacks permission on the resource. Access is the intersection of the two. For example, a token with the `repo:read` scope lists only the repositories that the robot account has been granted access to.

#### Revoke a robot API token { #revoking-robot-api-token }

To withdraw a robot account’s access to the Project Quay management API before its token expires, you can revoke the token. Revocation takes effect immediately.

**Prerequisites**

- You have created a robot API token.

**Procedure**

1. On the v2 UI, click **Organizations** and then click the name of your organization.

2. Click the **Robot accounts** tab, then click the name of your robot account.

3. Click the **API Tokens** tab.

4. Revoke the token using one of the following methods:

    - For a single token, click **Revoke** at the end of the row for the token you want to remove.

        !!! warning

            Single-row revocation takes effect immediately without a confirmation prompt. The token stops working immediately and its entry is removed from the table.

    - For multiple tokens, select the checkbox next to each token you want to remove and click **Revoke selected** above the table. Type `confirm` in the modal dialog when prompted to complete the revocation.

5. To revoke a token by using the API, enter the following command:

    ```terminal
    $ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/tokens/<token_uuid>" \
      -H "Cookie: <session_cookie>" \
      -H "X-CSRF-Token: <csrf_token>"
    ```

**Verification**

- Call the management API with the revoked token by entering the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/user/" \
      -H "Authorization: Bearer <qro_token>"
    ```

    The request returns `401`.

### Keyless authentication with robot accounts { #keyless-authentication-robot-accounts }

With keyless authentication in Project Quay, you can exchange an OIDC token for a short-lived robot account token that expires after one hour.

In previous versions of Project Quay, robot account tokens were valid for the lifetime of the token unless deleted or regenerated. Tokens that do not expire have security implications for users who do not want to store long-term passwords or manage the deletion or regeneration of authentication tokens.

Keyless authentication reduces the risk of robot token exposure by removing exchanged tokens after one hour.

Configuring keyless authentication with robot accounts is a multi-step procedure that requires setting a robot federation, generating an OAuth2 token from your OIDC provider, and exchanging the OAuth2 token for a robot account access token.

A robot federation entry can grant two different kinds of access:

Registry access
:   The exchanged token can push and pull images through the Docker v2 endpoints. This is the default when a federation entry carries no management API scopes.

Management API access
:   The exchanged token can also call the Project Quay management API, limited to the scopes that the federation entry allows. This requires the `FEATURE_ROBOT_API_TOKENS` and `FEATURE_ROBOT_API_TOKEN_EXCHANGE` configuration fields, and uses the `POST /sts/token` endpoint rather than the registry login endpoint.

The procedures that follow configure registry access. For management API access, see the additional resources.

#### Generate an OAuth2 token with Red Hat Single Sign-On { #generating-oauth2-token-using-keycloak }

To exchange an external OIDC token for a Project Quay robot account token, you can first generate an OAuth2 token by using Red Hat Single Sign-On.

**Procedure**

1. On the Red Hat Single Sign-On UI:

    1. Click **Clients** and then the name of the application or service that can request authentication of a user.

    2. On the **Settings** page of your client, ensure that the following options are set or enabled:

        - **Client ID**

        - **Valid redirect URI**

        - **Client authentication**

        - **Authorization**

        - **Standard flow**

        - **Direct access grants**

            !!! note

                Settings can differ depending on your setup.

    3. On the **Credentials** page, store the **Client Secret** for future use.

    4. On the **Users** page, click **Add user** and enter a username, for example, `service-account-quaydev`. Then, click **Create**.

    5. Click the name of the user, for example **service-account-quaydev** on the **Users** page.

    6. Click the **Credentials** tab → **Set password** → and provide a password for the user. If warranted, you can make this password temporary by selecting the **Temporary** option.

    7. Click the **Realm settings** tab → **OpenID Endpoint Configuration**. Store the `/protocol/openid-connect/token` endpoint. For example:

        ```text
        http://localhost:8080/realms/master/protocol/openid-connect/token
        ```

2. On a web browser, navigate to the following URL:

    ```text
    http://<keycloak_url>/realms/<realm_name>/protocol/openid-connect/auth?response_type=code&client_id=<client_id>
    ```

3. When prompted, log in with the **service-account-quaydev** user and the temporary password you set. Complete the login by providing the required information and setting a permanent password if necessary.

4. You are redirected to the URI address provided for your client. For example:

    ```text
    https://localhost:3000/cb?session_state=5c9bce22-6b85-4654-b716-e9bbb3e755bc&iss=http%3A%2F%2Flocalhost%3A8080%2Frealms%2Fmaster&code=ea5b76eb-47a5-4e5d-8f71-0892178250db.5c9bce22-6b85-4654-b716-e9bbb3e755bc.cdffafbc-20fb-42b9-b254-866017057f43
    ```

    Take note of the `code` provided in the address. For example:

    ```text
    code=ea5b76eb-47a5-4e5d-8f71-0892178250db.5c9bce22-6b85-4654-b716-e9bbb3e755bc.cdffafbc-20fb-42b9-b254-866017057f43
    ```

    !!! note

        This is a temporary code that can only be used one time. If necessary, you can refresh the page or revisit the URL to obtain another code.

5. On your terminal, use the following `curl -X POST` command to generate a temporary OAuth2 access token:

    ```terminal
    $ curl -X POST "http://localhost:8080/realms/master/protocol/openid-connect/token" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "client_id=quaydev" \
    -d "client_secret=<client_secret>" \
    -d "grant_type=authorization_code" \
    -d "code=ea5b76eb-47a5-4e5d-8f71-0892178250db.5c9bce22-6b85-4654-b716-e9bbb3e755bc.cdffafbc-20fb-42b9-b254-866017057f43"
    ```

    where:

    `http://localhost:8080/realms/master/protocol/openid-connect/token`
    :   Specifies the `protocol/openid-connect/token` endpoint found on the **Realm settings** page of the Red Hat Single Sign-On UI.

    `quaydev`
    :   Specifies the Client ID used for this procedure.

    `<client_secret>`
    :   Specifies the Client Secret for the Client ID.

    `ea5b76eb-47a5-4e5d-8f71-0892178250db.5c9bce22-6b85-4654-b716-e9bbb3e755bc.cdffafbc-20fb-42b9-b254-866017057f43`
    :   Specifies the code returned from the redirect URI.

    ```terminal title="Example output"
    {"access_token":"<access_token>...",
    "expires_in":60,"refresh_expires_in":1800,"refresh_token":"<refresh_token>","token_type":"Bearer","not-before-policy":0,"session_state":"5c9bce22-6b85-4654-b716-e9bbb3e755bc","scope":"profile email"}
    ```

6. Store the `access_token` from the previous step so that you can exchange it for a Project Quay robot account token in the following procedure.

#### Set up a robot account federation by using the UI { #setting-robot-federation }

To configure robot account federation in Project Quay, you can map an OIDC issuer and subject to a robot account in the v2 UI.

This procedure uses Red Hat Single Sign-On, which is based on the Keycloak project. The steps, and the information used to configure a robot account federation, vary depending on your OIDC provider.

**Prerequisites**

- You have created an organization. The following example uses `fed_test`.
- You have created a robot account. The following example uses `fest_test+robot1`.
- You have configured OIDC for your Project Quay deployment. The following example uses Red Hat Single Sign-On.

**Procedure**

1. On the Red Hat Single Sign-On main page:

    1. Select the appropriate realm that is authenticated for use with Project Quay. Store the issuer URL, for example, `https://keycloak-auth-realm.quayadmin.org/realms/quayrealm`.

    2. Click **Users** → the name of the user to be linked with the robot account for authentication. You must use the same user account that you used when generating the OAuth2 access token.

    3. On the **Details** page, store the **ID** of the user, for example, `449e14f8-9eb5-4d59-a63e-b7a77c75f770`.

        !!! note

            The information collected in this step varies depending on your OIDC provider. For example, with Red Hat Single Sign-On, the **ID** of a user is used as the **Subject** to configure the robot account federation in a subsequent step. For a different OIDC provider, like Microsoft Entra ID, this information is stored as the **Subject**.

2. On your Project Quay registry:

    1. Navigate to **Organizations** and click the name of your organization, for example, **fed_test**.

    2. Click **Robot Accounts**.

    3. Click the menu kebab → **Set robot federation**.

    4. Click the **+** symbol.

    5. In the popup window, include the following information:

        - **Issuer URL**: `https://keycloak-auth-realm.quayadmin.org/realms/quayrealm`. For Red Hat Single Sign-On, this is the URL of your Red Hat Single Sign-On realm. This might vary depending on your OIDC provider.
        - **Subject**: `449e14f8-9eb5-4d59-a63e-b7a77c75f770`. For Red Hat Single Sign-On, the **Subject** is the **ID** of your Red Hat Single Sign-On user. This varies depending on your OIDC provider. For example, if you are using Microsoft Entra ID, the **Subject** is the **Subject** of your Entra ID user.

    6. Click **Save**.

        !!! note

            The Project Quay v2 UI federation modal accepts **Issuer URL** and **Subject** only.

#### Configure federation audiences { #configuring-federation-audiences }

To manage robot federation entries in Project Quay, you can use the robot federation API to set the issuer and subject that map an OIDC identity to a robot account.

Each robot federation entry maps an external OIDC identity (`issuer` and `subject`) to a Project Quay robot account. Each entry also carries an `audiences` array that Project Quay validates during federated token exchange. The `aud` claim of the presented token must include one of the entry’s audience values.

In Project Quay 5, the `audiences` array is persisted from API requests, and the v2 UI federation modal provides an **OIDC audiences** field. When you omit `audiences` from an API request, the entry defaults to `["quay"]`.

!!! warning

    For legacy federation entries created prior to version 5, entries saved before audience persistence was introduced contain no explicit `audiences` array. Project Quay continues to accept these legacy entries without performing an audience check, but emits a deprecation warning in the logs.

    If you edit and save a legacy entry—or re-submit it via the API—it will automatically adopt the default value of `["quay"]`, which also prefills in the UI. If your workload issues tokens with a different `aud` claim, token exchange requests will fail with an `invalid_grant` error until you update the entry with the expected audience value.

Configure `audiences` to match the `aud` claim values that your OIDC provider issues. For example, use a custom API audience such as `api://quay-api` for Microsoft Entra ID v2.0 tokens, or your OIDC client ID for standard flows. For Microsoft Entra ID v2.0, use an application-specific audience rather than the Microsoft Graph audience. For a Kubernetes service account token, the audience is the value that was requested when the token was projected, which is often the hostname of your Project Quay route.

**Prerequisites**

- You have created an organization and robot account.
- You have configured OIDC for your Project Quay deployment.
- You have the issuer URL and subject identifier from your OIDC provider.

**Procedure**

1. Create or update the robot federation configuration by using `POST /api/v1/organization/{orgname}/robots/{robot_shortname}/federation`. Include `issuer`, `subject`, and `audiences` in each federation entry. For example:

    ```terminal
    $ curl -X POST "https://<quay-server.example.com>/api/v1/organization/fed_test/robots/robot1/federation" \
      -H "Authorization: Bearer <your_access_token>" \
      -H "Content-Type: application/json" \
      -d '[
        {
          "issuer": "https://login.microsoftonline.com/<tenant-id>/v2.0",
          "subject": "<user-object-id>",
          "audiences": ["api://quay-api"]
        }
      ]'
    ```

    !!! warning

        A `POST` request replaces the whole list of federation entries for the robot account. To keep an existing entry, send the entry back in the same request along with the `id` of the entry.

2. After you configure federation, exchange an external OIDC access token for a Project Quay robot token.

**Additional resources**

- [createOrgRobotFederation](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/red_hat_quay_api_reference/index#createorgrobotfederation)

#### Exchange an OAuth2 access token for a Project Quay robot account token { #exchanging-oauth2-robot-account-token }

To authenticate with a federated robot account in Project Quay, you can exchange an OAuth2 access token for a short-lived robot token by using a Python script.

!!! note

    The following example uses a Python script to exchange the OAuth2 access token for a Project Quay robot account token.

!!! note

    The `GET /oauth2/federation/robot/token` endpoint returns a registry-only token. The token can push and pull images, but the token carries no management API scopes and cannot call the management API. To obtain a token for the management API, use the `POST /sts/token` endpoint instead.

**Prerequisites**

- You have the `python3` CLI tool installed.

**Procedure**

1. Save the following Python script in a `.py` file, for example, `robot_fed_token_auth.py`:

    ```python
    import requests
    import os

    TOKEN=os.environ.get('TOKEN')
    robot_user = "fed-test+robot1"

    def get_quay_robot_token(fed_token):
        URL = "https://<quay-server.example.com>/oauth2/federation/robot/token"
        response = requests.get(URL, auth=(robot_user,fed_token))
        print(response)
        print(response.text)

    if __name__ == "__main__":
        get_quay_robot_token(TOKEN)
    ```

    where:

    `response = requests.get(URL, auth=(robot_user,fed_token))`
    :   Specifies the request that retrieves the robot token. If your Project Quay deployment is using custom SSL/TLS certificates, the response must be `response = requests.get(URL,auth=(robot_user,fed_token),verify=False)`, which includes the `verify=False` flag.

2. Export the OAuth2 access token as `TOKEN`. For example:

    ```terminal
    $ export TOKEN=<export_token>...
    ```

3. Run the `robot_fed_token_auth.py` script by entering the following command:

    ```terminal
    $ python3 robot_fed_token_auth.py
    ```

    ```terminal title="Example output"
    <Response [200]>
    {"token": "string..."}
    ```

    !!! warning

        This token expires after one hour. After one hour, you must generate a new token.

4. Export the robot account access token as `QUAY_TOKEN`. For example:

    ```terminal
    $ export QUAY_TOKEN=<quay_token>
    ```

#### Push and pull images { #pushing-pulling-images-robot-account }

To verify federated robot account access in Project Quay, you can log in with the robot token and pull images that the robot is allowed to access.

**Prerequisites**

- You have exported the OAuth2 access token into a new robot account access token.

**Procedure**

1. Log in to your Project Quay registry by using the `fed_test+robot1` robot account and the `QUAY_TOKEN` access token. For example:

    ```terminal
    $ podman login <quay-server.example.com> -u fed_test+robot1 -p $QUAY_TOKEN
    ```

2. Pull an image from a Project Quay repository for which the robot account has the proper permissions. For example:

    ```terminal
    $ podman pull <quay-server.example.com>/<repository_name>/<image_name>
    ```

    ```terminal title="Example output"
    Getting image source signatures
    Copying blob 900e6061671b done  
    Copying config 8135583d97 done  
    Writing manifest to image destination
    Storing signatures
    8135583d97feb82398909c9c97607159e6db2c4ca2c885c0b8f590ee0f9fe90d
    0.57user 0.11system 0:00.99elapsed 68%CPU (0avgtext+0avgdata 78716maxresident)k
    800inputs+15424outputs (18major+6528minor)pagefaults 0swaps
    ```

3. Attempt to pull an image from a Project Quay repository for which the robot account does *not* have the proper permissions. For example:

    ```terminal
    $ podman pull <quay-server.example.com>/<different_repository_name>/<image_name>
    ```

    ```terminal title="Example output"
    Error: initializing source docker://quay-server.example.com/example_repository/busybox:latest: reading manifest in quay-server.example.com/example_repository/busybox: unauthorized: access to the requested resource is not authorized
    ```

    After one hour, the credentials for this robot account expire. Afterwards, you must generate a new access token for this robot account.

### Robot federation for the management API { #robot-federation-management-api-scopes }

Robot federation lets a workload exchange a token from an external OIDC issuer for a short-lived Project Quay token, with no stored credential. Federation entries can now also grant access to the Project Quay management API.

Earlier releases of Project Quay used robot federation for registry access only. An exchanged token could push and pull images, but it could not call the management API. Each federation entry now accepts an `api_scopes` field that sets the management API scopes a workload is allowed to request. A workload exchanges its external token at the `POST /sts/token` endpoint and receives an access token carrying those scopes.

This closes a gap for in-cluster automation. An operator, a Tekton pipeline, or a GitOps controller running on OpenShift Container Platform already holds a Kubernetes service account token. That token is issued by the kubelet, bound to an audience, rotated before it expires, and tied to the lifetime of the pod. No person ever handles it. By binding the service account to a robot account, such a workload can call the Project Quay management API without a `Secret` object that holds Project Quay credentials.

The pattern matches how workload identity works elsewhere in the cloud-native ecosystem, such as AWS IAM Roles for Service Accounts, GCP Workload Identity, and the OpenShift Container Platform Cloud Credential Operator. In each case a service account token is exchanged for a provider credential rather than stored.

A federation entry binds an external identity to one robot account. It has the following parts:

`issuer`
:   The `https://` URL of the OIDC issuer. This must equal the `iss` claim of the external token exactly.

`subject`
:   The identity within that issuer. For a Kubernetes service account, this is of the form `system:serviceaccount:<namespace>:<service_account_name>`.

`audiences`
:   The audience values that the external token can carry. The token’s `aud` claim must include one of them.

`api_scopes`
:   The management API scopes that the workload is allowed to request. Leave this empty for registry-only federation.

!!! warning

    Matching on `issuer` and `subject` is exact string equality. Wildcard and glob patterns are not supported. A federation entry can grant management API scopes, including `org:admin`, so a pattern such as `system:serviceaccount:<namespace>:*` would let any service account in a namespace administer the organization. Bind each workload individually.

!!! warning

    Robot federation for the management API is a Technology Preview feature in Project Quay 5. Technology Preview features are not supported with Red Hat production service-level agreements (SLAs) and might not be functionally complete. Red Hat does not recommend using Technology Preview features in production environments. These features provide early access to upcoming product features, enabling customers to test functionality and provide feedback during the development process.

The access that an exchanged token grants is the intersection of the requested scopes and the robot account’s own permissions. Granting `api_scopes` on a federation entry does not give the robot account any permission that it does not already hold.

Configuring this feature is a multi-step procedure. You enable the configuration fields, confirm that Project Quay can reach your OIDC issuer, add a federation entry to a robot account, and then exchange the external token for an access token.

**Additional resources**

- [Technology Preview Features Support Scope](https://access.redhat.com/support/offerings/techpreview/)

#### Requirements for robot federation { #robot-federation-prerequisites }

Before you configure a robot federation entry, confirm that your Project Quay deployment can reach the OIDC issuer and that the external tokens meet the requirements for federated token exchange.

##### Issuer reachability { #_issuer_reachability }

To validate an external token, Project Quay fetches `<issuer>/.well-known/openid-configuration` and then the `jwks_uri` named in that document. The Project Quay pods therefore need network egress to the issuer. On a restricted cluster, allow this through your cluster proxy settings or your egress rules.

!!! note

    The default cluster issuer `https://kubernetes.default.svc` is reachable only from within the cluster. If Project Quay runs outside the cluster hosting the workload, you must configure the federation entry with the cluster’s external issuer URL (retrieve it using `oc get authentication cluster -o jsonpath='{.spec.serviceAccountIssuer}'`). The external token’s `iss` claim must match this external issuer URL exactly.

The issuer must use `https://`, and its certificate must be one that Project Quay trusts. To trust a certificate issued by a private certificate authority, add that authority to the config bundle.

Project Quay caches an issuer’s discovery document for the lifetime of a worker process and caches its signing keys for one hour.

##### Token requirements { #_token_requirements }

An external token presented for exchange must meet the following requirements:

- The token is signed with RS256 or RS384.
- The token header carries a `kid` key identifier.
- The token carries `iat` and `exp` claims.
- The `aud` claim of the token includes one of the `audiences` values on the matching federation entry.

!!! warning

    For legacy federation entries created prior to version 5, entries saved before audience persistence was introduced contain no explicit `audiences` array. Project Quay continues to accept these legacy entries without performing an audience check, but emits a deprecation warning in the logs.

    If you edit and save a legacy entry—or re-submit it via the API—it will automatically adopt the default value of `["quay"]`, which also prefills in the UI. If your workload issues tokens with a different `aud` claim, token exchange requests will fail with an `invalid_grant` error until you update the entry with the expected audience value.

##### Entry matching { #_entry_matching }

Project Quay matches a presented token against federation entries by exact string equality on `issuer` and `subject`. The `issuer` on the entry must equal the token’s `iss` claim exactly, including any trailing slash. A mismatched trailing slash is a common cause of an `invalid_grant` response.

A single robot account cannot hold two federation entries with the same `issuer` and `subject`.

#### Trust a private certificate authority for robot federation { #configuring-private-ca-for-federation }

When your OIDC issuer presents a certificate from a private certificate authority, add that authority to the Project Quay config bundle so that Project Quay trusts the issuer during federated token exchange.

This is required when the issuer is internal to the cluster. For example, the OpenShift Container Platform service account issuer presents a certificate signed by the cluster’s own certificate authority.

**Prerequisites**

- You have installed Project Quay by using the Project Quay Operator.

- You have access to the cluster with the `cluster-admin` role.

- You have the certificate of the certificate authority (CA) in PEM format.

    !!! note

        When using the internal `ServiceAccount` issuer, you can extract the CA certificate from the `kube-root-ca.crt` ConfigMap in your current namespace:

        ```terminal
        $ oc get configmap kube-root-ca.crt -o jsonpath='{.data.ca\.crt}' > ca.crt
        ```

        If you need to encode the certificate in `base64`, such as for inclusion in a Secret or API request, note that command flags vary by operating system:

        - Linux (GNU base64): `base64 -w0 ca.crt`
        - macOS (BSD base64): `base64 ca.crt | tr -d '\n'`

**Procedure**

1. Add the certificate to the config bundle secret under a key named `extra_ca_cert_<name>`, for example, `extra_ca_cert_kube-root-ca.crt`:

    ```terminal
    $ oc patch secret <config_bundle_secret> -n <namespace> \
      --type=merge \
      -p "{\"data\":{\"extra_ca_cert_kube-root-ca.crt\":\"$(base64 -w0 <ca_certificate_file>)\"}}"
    ```

    !!! note

        The key must begin with `extra_ca_cert_`. The Project Quay Operator collects every key with that prefix into an `extra-ca-certs` secret and mounts it in the Project Quay pods at `/conf/stack/extra_ca_certs/<name>`, where Project Quay installs the certificate at startup.

2. Wait for the Project Quay pods to redeploy. Changing the config bundle rolls the pods in the same way as any other bundle change:

    ```terminal
    $ oc rollout status deployment/<registry_name>-quay-app -n <namespace>
    ```

**Verification**

- Confirm that the certificate is mounted in the Project Quay pods by entering the following command:

    ```terminal
    $ oc exec -n <namespace> deployment/<registry_name>-quay-app -c quay-app -- \
      ls /conf/stack/extra_ca_certs/
    ```

#### Read the claims of an external OIDC token { #decoding-oidc-token-claims }

A robot federation entry must match the `iss`, `sub`, and `aud` claims of the external token exactly. To read those claims before you create the entry, decode the token’s payload.

**Prerequisites**

- You have the `python3` CLI tool installed.

- You have an external OIDC token exported as `EXTERNAL_TOKEN`.

    !!! note

        The default mounted `ServiceAccount` token carries the API server audience and gets rejected with an `invalid_grant` error. Your workload must project a token targeted specifically for Project Quay.

        For example, using the `TokenRequest` API or a projected volume configuration in your Pod spec:

        ```yaml
        spec:
          containers:
            - name: workload
              image: registry.example.com/app:latest
              volumeMounts:
                - mountPath: /var/run/secrets/tokens
                  name: quay-token
          volumes:
            - name: quay-token
              projected:
                sources:
                  - serviceAccountToken:
                      audience: "quay"
                      expirationSeconds: 3600
                      path: quay-token
        ```

        - `spec.volumes.name.projected.sources.serviceAccountToken.audience`: Set `audience` to match the `audiences` value configured in your Project Quay robot federation entry (defaults to `"quay"`).

**Procedure**

1. Define a helper that decodes the payload of a JSON Web Token by entering the following command:

    ```terminal
    $ claims() { python3 -I -c 'import sys,json,base64;t=sys.stdin.read().strip().split(".")[1];print(json.dumps(json.loads(base64.urlsafe_b64decode(t+"="*(-len(t)%4)))))'; }
    ```

2. Print the claims that the federation entry needs by entering the following command:

    ```terminal
    $ echo "$EXTERNAL_TOKEN" | claims | jq '{iss, sub, aud}'
    ```

    ```json title="Example output"
    {
      "iss": "https://kubernetes.default.svc",
      "sub": "system:serviceaccount:<namespace>:<service_account_name>",
      "aud": [
        "<quay-server.example.com>"
      ]
    }
    ```

3. Record the values. When you create the federation entry, use `iss` as the **Issuer URL**, `sub` as the **Subject**, and one of the `aud` values as an audience.

    !!! warning

        Copy the `iss` value exactly, including any trailing slash. Project Quay matches the issuer by exact string equality.

#### Grant management API scopes to a robot federation entry by using the UI { #setting-robot-federation-api-scopes-ui }

To let a federated workload call the Project Quay management API, add a federation entry to a robot account and select the management API scopes that the workload is allowed to request.

**Prerequisites**

- You have logged in as a user who can administer the organization.

- You have enabled the `FEATURE_ROBOT_API_TOKENS` and `FEATURE_ROBOT_API_TOKEN_EXCHANGE` configuration fields.

- You have created an organization and a robot account.

- You have the `iss`, `sub`, and `aud` claim values of the external token.

- You have assigned the robot account appropriate team or repository permissions. A robot API token inherits the permissions of the robot account. A token generated for a robot with no assigned roles has no functional access.

    !!! note

        For CI/CD workloads, create a dedicated organization robot account with narrowly scoped permissions limited only to the required repositories and actions.

**Procedure**

1. On the v2 UI, click **Organizations** and then click the name of your organization.

2. Click the **Robot accounts** tab.

3. Click the kebab menu at the end of the row of the robot account, and then click **Set robot federation**.

4. In the federation dialog, click the **+** symbol to add an entry. Add one entry for each workload.

5. Enter the following information in the entry field:

    - **Issuer URL**: The `iss` claim of the external token, for example, `https://kubernetes.default.svc`.
    - **Subject**: The `sub` claim of the external token, for example, `system:serviceaccount:<namespace>:<service_account_name>`.
    - **OIDC audiences**: One of the `aud` values of the external token. To enter several audiences, separate them with commas.

6. Under **Management API and registry scopes**, select the most that this workload is allowed to request. For example, **View all visible repositories** and **Read User Information**.

    !!! note

        Consider the following validation rules when selecting Management API and registry scopes:

        - Permission constraints: A federation entry can only carry API scopes that the user creating or updating the entry currently possesses.

            - UI behavior: The UI lists only the scopes held by your user account and disables the **Save** button if an entry contains a scope you do not hold.
            - API behavior: Submitting an entry with scopes exceeding your user account’s permissions returns a `401 Unauthorized` response.

        - Restricted scopes: The `direct_user_login` scope cannot be assigned to federation entries under any circumstances and is automatically rejected.

    !!! note

        Leave every scope cleared for registry-only federation. A workload can request fewer scopes than you select here, but not more.

7. Click **Save**. The message `Robot federation config saved` is displayed, and the entry collapses to a header line of the form `<issuer> : <subject>`.

    !!! note

        A single **Save** commits every entry in the dialog. Saving does not check that the issuer is reachable; Project Quay checks that when a token is exchanged.

8. Optional: To edit an entry, click the chevron to its left, change the values, then click **Save** again.

9. Optional: To remove an entry, click the trash button to its right, then click **Save**. Removal is not confirmed, and it takes effect only when you click **Save**.

10. Click **Close**.

#### Grant management API scopes to a robot federation entry by using the API { #setting-robot-federation-api-scopes-api }

To manage robot federation entries without using the UI, you can use the federation endpoints. Each entry maps an external OIDC identity to a robot account and sets the management API scopes that the workload is allowed to request.

**Prerequisites**

- You have enabled the `FEATURE_ROBOT_API_TOKENS` and `FEATURE_ROBOT_API_TOKEN_EXCHANGE` configuration fields.
- You have created an organization and a robot account.
- You have the `iss`, `sub`, and `aud` claim values of the external token.

**Procedure**

1. List the current federation entries by entering the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/federation" \
      -H "Authorization: Bearer <oauth_token>"
    ```

2. Set the federation entries by entering the following command:

    ```terminal
    $ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/federation" \
      -H "Authorization: Bearer <oauth_token>" \
      -H "Content-Type: application/json" \
      -d '[
        {
          "issuer": "https://kubernetes.default.svc",
          "subject": "system:serviceaccount:<namespace>:<service_account_name>",
          "audiences": ["<quay-server.example.com>"],
          "api_scopes": "repo:read user:read"
        }
      ]'
    ```

    where:

    `issuer`
    :   Required. The `https://` URL of the OIDC issuer. Must equal the token’s `iss` claim exactly.

    `subject`
    :   Required. The `sub` claim of the external token.

    `audiences`
    :   Optional. A list of accepted audience values. Defaults to `["quay"]` when omitted.

    `api_scopes`
    :   Optional. A space-separated list of management API scopes that the workload is allowed to request. Omit it for registry-only federation.

    !!! warning

        A `POST` request replaces the whole list of federation entries for the robot account. To keep an existing entry, send it back in the same request along with its `id`. A `POST` request with an empty list clears every entry.

    !!! note

        Consider the following validation rules when selecting Management API and registry scopes:

        - Permission constraints: A federation entry can only carry API scopes that the user creating or updating the entry currently possesses.

            - UI behavior: The UI lists only the scopes held by your user account and disables the **Save** button if an entry contains a scope you do not hold.
            - API behavior: Submitting an entry with scopes exceeding your user account’s permissions returns a `401 Unauthorized` response.

        - Restricted scopes: The `direct_user_login` scope cannot be assigned to federation entries under any circumstances and is automatically rejected.

    ```json title="Example output"
    [
      {
        "id": "0b7f4c5e-3a1d-4c8e-9b52-6f0d2a7e1c34",
        "version": 1,
        "issuer": "https://kubernetes.default.svc",
        "subject": "system:serviceaccount:<namespace>:<service_account_name>",
        "audiences": ["<quay-server.example.com>"],
        "api_scopes": "repo:read user:read"
      }
    ]
    ```

3. Optional: Clear every federation entry for the robot account by entering the following command:

    ```terminal
    $ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>/federation" \
      -H "Authorization: Bearer <oauth_token>"
    ```

    The request returns `204`.

    !!! note

        A single robot account cannot hold two entries with the same `issuer` and `subject`. Such a request is rejected.

#### Exchange an external token for a management API access token { #exchanging-external-token-sts }

After you have configured a robot federation entry with management API scopes, a workload can exchange its external OIDC token for a Project Quay access token at the `POST /sts/token` endpoint.

**Prerequisites**

- You have enabled the `FEATURE_ROBOT_API_TOKENS` and `FEATURE_ROBOT_API_TOKEN_EXCHANGE` configuration fields.
- You have added a federation entry with `api_scopes` to your robot account.
- The workload holds an external OIDC token exported as `EXTERNAL_TOKEN`.

**Procedure**

1. Exchange the external token by entering the following command:

    ```terminal
    $ curl -X POST "https://<quay-server.example.com>/sts/token" \
      -d grant_type=urn:ietf:params:oauth:grant-type:token-exchange \
      -d subject_token_type=urn:ietf:params:oauth:token-type:jwt \
      --data-urlencode "resource=urn:quay:robot:<organization_name>+<robot_shortname>" \
      --data-urlencode "subject_token=$EXTERNAL_TOKEN" \
      --data-urlencode "scope=repo:read user:read"
    ```

    where:

    `grant_type`
    :   Required. Must be `urn:ietf:params:oauth:grant-type:token-exchange`.

    `subject_token_type`
    :   Required. Must be `urn:ietf:params:oauth:token-type:jwt`.

    `resource`
    :   Required. The robot account to authenticate as, in the form `urn:quay:robot:<organization_name>+<robot_shortname>`.

    `subject_token`
    :   Required. The external OIDC token.

    `scope`
    :   Optional. A space-separated list of requested scopes. Defaults to the `api_scopes` of the matching federation entry. A requested scope must be within that set.

    ```json title="Example output"
    {
      "access_token": "<access_token>",
      "issued_token_type": "urn:ietf:params:oauth:token-type:access_token",
      "token_type": "Bearer",
      "expires_in": 3600,
      "scope": "repo:read user:read"
    }
    ```

2. Export the access token by entering the following command:

    ```terminal
    $ export QUAY_TOKEN=<access_token>
    ```

    !!! warning

        The access token expires after one hour and cannot be renewed. To obtain a new token, exchange the external token again. Changing or removing the federation entry invalidates the tokens that were issued from it. Re-saving an unchanged entry preserves its version and keeps existing tokens valid.

**Verification**

- Call the management API with the access token by entering the following command:

    ```terminal
    $ curl -X GET "https://<quay-server.example.com>/api/v1/user/" \
      -H "Authorization: Bearer $QUAY_TOKEN"
    ```

    The response returns `200`, and the `username` field is the full name of your robot account, in the form `<organization_name>+<robot_shortname>`.

#### Token exchange error codes { #sts-token-exchange-errors }

A failed request to the `POST /sts/token` endpoint returns a JSON body of the form `{"error": "<code>"}`.

Use the following table to identify the cause.

**Token exchange error codes**

<table>
<thead>
<tr>
  <th>Error code</th>
  <th>Cause</th>
</tr>
</thead>
<tbody>
<tr>
  <td><code>invalid_request</code></td>
  <td>The request is malformed or missing a required parameter. Specific causes include sending an empty body, using a Content-Type other than <code>application/x-www-form-urlencoded</code>, submitting a request body exceeding 32 KiB, providing a <code>subject_token</code> exceeding 24 KiB, or supplying an unsupported <code>subject_token_type</code> or <code>requested_token_type</code>.</td>
</tr>
<tr>
  <td><code>invalid_grant</code></td>
  <td>The external token was rejected. The <code>issuer</code> or <code>subject</code> is not bound to the robot account, the signature is not valid, the <code>aud</code> claim does not match an audience on the federation entry, the token has expired, or a requested scope is outside the entry's <code>api_scopes</code>.</td>
</tr>
<tr>
  <td><code>invalid_target</code></td>
  <td>The <code>resource</code> parameter does not name a robot account that exists, or the target robot account is invalid.</td>
</tr>
<tr>
  <td><code>unsupported_grant_type</code></td>
  <td>The <code>grant_type</code> value is not <code>urn:ietf:params:oauth:grant-type:token-exchange</code>.</td>
</tr>
</tbody>
</table>


An `invalid_grant` response covers several distinct causes and does not say which one applied. When you are diagnosing one, check the following items in order:

1. Issuer match: The federation entry’s `issuer` equals the token’s `iss` claim exactly, including any trailing slash.
2. Subject match: The federation entry’s `subject` equals the token’s `sub` claim exactly.
3. Audience match: The token’s `aud` claim includes one of the entry’s `audiences` values.
4. Expiration: The token has not expired.
5. API scopes present: The matching federation entry defines `api_scopes`. Registry-only federation entries cannot be used with `POST /sts/token`; use `GET /oauth2/federation/robot/token` instead.
6. Requested scopes valid: The requested scopes are a subset of the entry’s `api_scopes`.
7. Robot access restrictions: The robot account is not blocked by the `ROBOTS_DISALLOW` configuration field (unless explicitly listed in `ROBOTS_WHITELIST`).
8. Network reachability: The Project Quay pods can reach the OIDC issuer’s discovery endpoint.

#### Audit log events for robot API tokens and federation { #robot-federation-audit-logs }

Project Quay records an audit log event for every robot API token and robot federation operation. Review these events in the **Logs** tab of the organization in the v2 UI, or retrieve them from the usage logs endpoint.

**Audit log events**

<table>
<thead>
<tr>
  <th>Event</th>
  <th>Recorded when</th>
</tr>
</thead>
<tbody>
<tr>
  <td><code>create_robot_api_token</code></td>
  <td>A robot API token is created.</td>
</tr>
<tr>
  <td><code>revoke_robot_api_token</code></td>
  <td>A robot API token is revoked.</td>
</tr>
<tr>
  <td><code>create_robot_federation</code></td>
  <td>A robot federation entry is created or updated.</td>
</tr>
<tr>
  <td><code>delete_robot_federation</code></td>
  <td>All federation entries for a robot account are cleared.</td>
</tr>
<tr>
  <td><code>federated_robot_token_exchange</code></td>
  <td>An external token is presented at the <code>POST /sts/token</code> endpoint. Both successful and failed exchanges are recorded. Early exchange failures occurring before robot identification, such as malformed requests or unverified tokens, are logged system-wide, while scope rejections and successful exchanges show in the <strong>Logs</strong> tab of the organization.</td>
</tr>
</tbody>
</table>


To retrieve these events for an organization, use the `GET /api/v1/organization/{orgname}/logs` endpoint:

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<organization_name>/logs" \
  -H "Authorization: Bearer <access_token>"
```

## Access management for Project Quay { #use-quay-manage-repo }

Access management in Project Quay controls who can use repositories through users, teams, and robot accounts. You can set roles and permissions for collaborative registry workflows.

As a Quay user, you can create your own repositories and make them accessible to other users that are part of your instance. Alternatively, you can create an organization and associate a set of repositories directly to that organization, referred to as an *organization repository*.

Organization repositories differ from basic repositories in that the organization is intended to set up shared repositories through groups of users. In Quay, groups of users can be either *Teams*, or sets of users with the same permissions, or *individual users*. You can also allow access to user repositories and organization repositories by creating credentials associated with Robot Accounts. Robot Accounts make it easy for a variety of container clients, such as Docker or Podman, to access your repositories without requiring that the client have a user account.

### Project Quay teams overview { #teams-overview }

A team in Quay is a group of users that share permissions, which simplifies access control and collaboration across organizations and repositories. You can assign a team specific permissions so that its members have appropriate access based on their roles.

#### Create a team by using the UI { #creating-a-team-ui }

To create a team in Project Quay, you can use the UI. You add a team under an organization and then assign members and roles.

When you create a team for your organization you can select the team name, choose which repositories to make available to the team, and decide the level of access to the team.

Use the following procedure to create a team for your organization repository.

**Prerequisites**

- You have created an organization.

**Procedure**

1. On the Project Quay v2 UI, click the name of an organization.

2. On your organization’s page, click **Teams and membership**.

3. Click the **Create new team** box.

4. In the **Create team** popup window, provide a name for your new team.

5. Optional. Provide a description for your new team.

6. Click **Proceed**. A new popup window appears.

7. Optional. Add this team to a repository, and set the permissions to one of the following:

    - **None**. Team members have no permission to the repository.
    - **Read**. Team members can view and pull from the repository.
    - **Write**. Team members can read (pull) from and write (push) to the repository.
    - **Admin**. Full access to pull from, and push to, the repository, plus the ability to do administrative tasks associated with the repository.

8. Optional. Add a team member or robot account. To add a team member, enter the name of their Project Quay account.

9. Review and finish the information, then click **Review and Finish**. The new team appears under the **Teams and membership page**.

#### Create a team by using the API { #creating-a-team-api }

To create a team for an organization in Project Quay, you can use the API. You can set the team name, repository access, and permission level.

**Prerequisites**

- You have created an organization.
- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following [`PUT /api/v1/organization/{orgname}/team/{teamname}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#updateorganizationteam) command to create a team for your organization:

    ```terminal
    $ curl -k -X PUT -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer <bearer_token>"  --data '{"role": "creator"}' https://<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>
    ```

    ```terminal title="Example output"
    {"name": "example_team", "description": "", "can_view": true, "role": "creator", "avatar": {"name": "example_team", "hash": "dec209fd7312a2284b689d4db3135e2846f27e0f40fa126776a0ce17366bc989", "color": "#e7ba52", "kind": "team"}, "new_team": true}
    ```

#### Managing a team by using the UI { #managing-a-team-ui }

After you create a team in Quay, you can manage members, repository permissions, and team details in the UI. You can also delete a team that you no longer need.

##### Add users to a team by using the UI { #adding-users-to-team }

To add users to a team in Quay, you can use the UI. You invite members so they inherit the team’s repository permissions.

With administrative privileges to an Organization, you can add users and robot accounts to a team. When you add a user, Quay sends an email to that user. The user remains pending until they accept the invitation.

Use the following procedure to add users or robot accounts to a team.

**Procedure**

1. On the Project Quay landing page, click the name of your Organization.

2. In the navigation pane, click **Teams and Membership**.

3. Select the menu kebab of the team that you want to add users or robot accounts to. Then, click **Manage team members**.

4. Click **Add new member**.

5. In the textbox, enter information for one of the following:

    - A username from an account on the registry.

    - The email address for a user account on the registry.

    - The name of a robot account. The name must be in the form of &lt;organization_name>+&lt;robot_name>.

        !!! note

            Robot Accounts are immediately added to the team. For user accounts, an invitation to join is mailed to the user. Until the user accepts that invitation, the user remains in the **INVITED TO JOIN** state. After the user accepts the email invitation to join the team, they move from the **INVITED TO JOIN** list to the **MEMBERS** list for the Organization.

6. Click **Add member**.

##### Set a team role by using the UI { #set-team-role }

To assign a role to a team within a Quay organization, you can use the UI. Team roles determine a member’s permissions, such as administrative or contributor access.

**Prerequisites**

- You have created a team.

**Procedure**

1. On the Project Quay landing page, click the name of your Organization.

2. In the navigation pane, click **Teams and Membership**.

3. Select the **TEAM ROLE** drop-down menu, as shown in the following figure:

    ![Set the role that a team has within an organization](../images/set-team-role.png)

4. For the selected team, choose one of the following roles:

    - **Admin**. Full administrative access to the organization, including the ability to create teams, add members, and set permissions.
    - **Member**. Inherits all permissions set for the team.
    - **Creator**. All member permissions, plus the ability to create new repositories.

##### Manage team members and repository permissions { #managing-team-members-repo-permissions-ui }

To manage team members and set repository permissions for a team, you can use the Quay UI. You can add or remove members, and adjust access levels for each repository.

**Procedure**

- On the **Teams and membership** page of your organization, you can also manage team members and set repository permissions.

    - Click the kebab menu, and select one of the following options:

    - **Manage Team Members**. On this page, you can view all members, team members, robot accounts, or users who have been invited. You can also add a new team member by clicking **Add new member**.

    - **Set repository permissions**. On this page, you can set the repository permissions to one of the following:

        - **None**. Team members have no permission to the repository.
        - **Read**. Team members can view and pull from the repository.
        - **Write**. Team members can read (pull) from and write (push) to the repository.
        - **Admin**. Full access to pull from, and push to, the repository, plus the ability to do administrative tasks associated with the repository.

    - **Delete**. This popup window allows you to delete the team by clicking **Delete**.

##### View additional information about a team { #viewing-additional-info-about-team-ui }

To review team details in Quay, you can use the Teams and membership page. You can switch among team, members, and collaborators views.

Use the following procedure to view general information about the team.

**Procedure**

- On the **Teams and membership** page of your organization, you can click the one of the following options to reveal more information about teams, members, and collaborators:

    - **Team View**. This menu shows all team names, the number of members, the number of repositories, and the role for each team.
    - **Members View**. This menu shows all usernames of team members, the teams that they are part of, the repository permissions of the user.
    - **Collaborators View**. This menu shows repository collaborators. Collaborators are users that do not belong to any team in the organization, but who have direct permissions on one or more repositories belonging to the organization.

#### Managing a team by using the Project Quay API { #managing-a-team-api }

You can manage teams in Project Quay by using the API. You can view permissions, add or remove members, and delete organization teams.

The following modules show you how to manage a team by using the Project Quay API.

##### Manage team members and repository permissions by using the API { #managing-team-members-api }

To add, invite, or remove members of an organization team in Project Quay, you can use the team member API endpoints with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

- Enter the `PUT /api/v1/organization/{orgname}/team/{teamname}/members/{membername}` command to add or invite a member to an existing team:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members/<member_name>"
    ```

    ```terminal title="Example output"
    {"name": "testuser", "kind": "user", "is_robot": false, "avatar": {"name": "testuser", "hash": "d51d17303dc3271ac3266fb332d7df919bab882bbfc7199d2017a4daac8979f0", "color": "#5254a3", "kind": "user"}, "invited": false}
    ```

- Enter the `DELETE /api/v1/organization/{orgname}/team/{teamname}/members/{membername}` command to remove a member of a team:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members/<member_name>"
    ```

    This command does not return output in the CLI. To ensure that a member has been deleted, you can enter the `GET /api/v1/organization/{orgname}/team/{teamname}/members` command and ensure that the member is not returned in the output.

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members"
    ```

    ```terminal title="Example output"
    {"name": "owners", "members": [{"name": "quayadmin", "kind": "user", "is_robot": false, "avatar": {"name": "quayadmin", "hash": "b28d563a6dc76b4431fc7b0524bbff6b810387dac86d9303874871839859c7cc", "color": "#17becf", "kind": "user"}, "invited": false}, {"name": "test-org+test", "kind": "user", "is_robot": true, "avatar": {"name": "test-org+test", "hash": "aa85264436fe9839e7160bf349100a9b71403a5e9ec684d5b5e9571f6c821370", "color": "#8c564b", "kind": "robot"}, "invited": false}], "can_edit": true}
    ```

- You can enter the `PUT /api/v1/organization/{orgname}/team/{teamname}/invite/{email}` command to invite a user, by email address, to an existing team:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/invite/<email>"
    ```

- You can enter the `DELETE /api/v1/organization/{orgname}/team/{teamname}/invite/{email}` command to delete the invite of an email address to join a team. For example:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/invite/<email>"
    ```

##### Set the role of a team within an organization by using the API { #setting-role-of-team-within-organization-api }

To view repository permissions for a team or set a team’s role in an Project Quay organization, you can use the organization team API endpoints with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Enter the following `GET /api/v1/organization/{orgname}/team/{teamname}/permissions` command to return a list of repository permissions for the organization’s team. Note that your team must have been added to a repository for this command to return information.

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/permissions"
    ```

    ```terminal title="Example output"
    {"permissions": [{"repository": {"name": "api-repo", "is_public": true}, "role": "admin"}]}
    ```

2. You can create or update a team within an organization to have a specified role of **admin**, **member**, or **creator** using the `PUT /api/v1/organization/{orgname}/team/{teamname}` command. For example:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <your_access_token>" \
      -H "Content-Type: application/json" \
      -d '{
        "role": "<role>"
      }' \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>"
    ```

    ```terminal title="Example output"
    {"name": "testteam", "description": "", "can_view": true, "role": "creator", "avatar": {"name": "testteam", "hash": "827f8c5762148d7e85402495b126e0a18b9b168170416ed04b49aae551099dc8", "color": "#ff7f0e", "kind": "team"}, "new_team": false}
    ```

##### Delete a team within an organization by using the API { #deleting-team-within-organization-api }

To delete a team from an organization in Project Quay, you can use the organization team API endpoint with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

- You can delete a team within an organization by entering the `DELETE /api/v1/organization/{orgname}/team/{teamname}` command:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <your_access_token>" \
      "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>"
    ```

    This command does not return output in the CLI.

### Create and manage default permissions by using the UI { #default-permissions-v2-ui }

To grant access automatically when users create repositories in Project Quay, you can configure default permissions in the UI. Default permissions apply to a selected user, robot, or team in addition to the repository creator.

**Procedure**

1. Click the name of an organization.

2. Click **Default permissions**.

3. Click **Create default permissions**. A toggle drawer appears.

4. Select either **Anyone** or **Specific user** to create a default permission when a repository is created.

    1. If selecting **Anyone**, the following information must be provided:

        - **Applied to**. Search, invite, or add a user/robot/team.
        - **Permission**. Set the permission to one of **Read**, **Write**, or **Admin**.

    2. If selecting **Specific user**, the following information must be provided:

        - **Repository creator**. Provide either a user or robot account.
        - **Applied to**. Provide a username, robot account, or team name.
        - **Permission**. Set the permission to one of **Read**, **Write**, or **Admin**.

5. Click **Create default permission**. A confirmation box appears, returning the following alert: **Successfully created default permission for creator**.

### Create and manage default permissions by using the API { #default-permissions-api }

To create, update, or delete default permissions for an Project Quay organization, you can use the API. Default permissions grant access when a repository is created.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following command to create a default permission with the [`POST /api/v1/organization/{orgname}/prototypes`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#createorganizationprototypepermission) endpoint:

    ```terminal
    $ curl -X POST   -H "Authorization: Bearer <bearer_token>"   -H "Content-Type: application/json"   --data '{
        "role": "<admin_read_or_write>",
        "delegate": {
          "name": "<username>",
          "kind": "user"
        },
        "activating_user": {
          "name": "<robot_name>"
        }
      }'   https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes
    ```

    ```terminal title="Example output"
    {"activating_user": {"name": "test-org+test", "is_robot": true, "kind": "user", "is_org_member": true, "avatar": {"name": "test-org+test", "hash": "aa85264436fe9839e7160bf349100a9b71403a5e9ec684d5b5e9571f6c821370", "color": "#8c564b", "kind": "robot"}}, "delegate": {"name": "testuser", "is_robot": false, "kind": "user", "is_org_member": false, "avatar": {"name": "testuser", "hash": "f660ab912ec121d1b1e928a0bb4bc61b15f5ad44d5efdc4e1c92a25e99b8e44a", "color": "#6b6ecf", "kind": "user"}}, "role": "admin", "id": "977dc2bc-bc75-411d-82b3-604e5b79a493"}
    ```

2. Enter the following command to update a default permission using the [`PUT /api/v1/organization/{orgname}/prototypes/{prototypeid}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#updateorganizationprototypepermission) endpoint, for example, if you want to change the permission type. You must include the ID that was returned when you created the policy.

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "role": "write"
      }' \
      https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes/<prototypeid>
    ```

    ```terminal title="Example output"
    {"activating_user": {"name": "test-org+test", "is_robot": true, "kind": "user", "is_org_member": true, "avatar": {"name": "test-org+test", "hash": "aa85264436fe9839e7160bf349100a9b71403a5e9ec684d5b5e9571f6c821370", "color": "#8c564b", "kind": "robot"}}, "delegate": {"name": "testuser", "is_robot": false, "kind": "user", "is_org_member": false, "avatar": {"name": "testuser", "hash": "f660ab912ec121d1b1e928a0bb4bc61b15f5ad44d5efdc4e1c92a25e99b8e44a", "color": "#6b6ecf", "kind": "user"}}, "role": "write", "id": "977dc2bc-bc75-411d-82b3-604e5b79a493"}
    ```

3. You can delete the permission by entering the [`DELETE /api/v1/organization/{orgname}/prototypes/{prototypeid}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#deleteorganizationprototypepermission) command:

    ```terminal
    curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes/<prototype_id>
    ```

    This command does not return an output. Instead, you can obtain a list of all permissions by entering the [`GET /api/v1/organization/{orgname}/prototypes`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#getorganizationprototypepermissions) command:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes
    ```

    ```terminal title="Example output"
    {"prototypes": []}
    ```

### Adjust access settings for a repository by using the UI { #allow-access-user-repo }

To change access for a user or robot account on a repository, you can use the Quay UI. You can set Read, Write, or Admin permissions.

**Prerequisites**

- You have created a user account or robot account.

**Procedure**

1. Log into Quay.

2. On the v2 UI, click **Repositories**.

3. Click the name of a repository, for example, `quayadmin/busybox`.

4. Click the **Settings** tab.

5. Optional. Click **User and robot permissions**. You can adjust the settings for a user or robot account by clicking the dropdown menu option under **Permissions**. You can change the settings to **Read**, **Write**, or **Admin**.

    - **Read**. The User or Robot Account can view and pull from the repository.
    - **Write**. The User or Robot Account can read (pull) from and write (push) to the repository.
    - **Admin**. The User or Robot account has access to pull from, and push to, the repository, plus the ability to do administrative tasks associated with the repository.

### Adjust access settings for a repository by using the API { #adjust-access-user-repo-api }

To change or remove access for a user or robot account on a repository, you can use the Project Quay API. You can grant Read, Write, or Admin permissions, or delete an existing permission.

**Prerequisites**

- You have created a user account or robot account.
- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following [`PUT /api/v1/repository/{repository}/permissions/user/{username}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#changeuserpermissions) command to change the permissions of a user:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -d '{"role": "admin"}' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>
    ```

    ```terminal title="Example output"
    {"role": "admin", "name": "quayadmin+test", "is_robot": true, "avatar": {"name": "quayadmin+test", "hash": "ca9afae0a9d3ca322fc8a7a866e8476dd6c98de543decd186ae090e420a88feb", "color": "#8c564b", "kind": "robot"}}
    ```

2. To delete the current permission, you can enter the [`DELETE /api/v1/repository/{repository}/permissions/user/{username}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#deleteuserpermissions) command:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>
    ```

    This command does not return any output in the CLI. Instead, you can confirm deletion by entering the [`GET /api/v1/repository/{repository}/permissions/user/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepouserpermissions) command:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>/
    ```

    ```terminal title="Example output"
    {"message":"User does not have permission for repo."}
    ```

## Image tags overview { #image-tags-overview }

An image tag identifies a specific version or variant of a container image in Project Quay. You can use tags to manage versioning, rollbacks, environment-specific builds, and CI/CD workflows for your images.

Container images are typically composed of multiple layers that represent different parts of the image. Image tags have the following benefits:

- **Versioning and Releases**: Image tags allow you to denote different versions or releases of an application or software. For example, you might have an image tagged as *v1.0* to represent the initial release and *v1.1* for an updated version. This helps in maintaining a clear record of image versions.
- **Rollbacks and Testing**: If you encounter issues with a new image version, you can easily revert to a previous version by specifying its tag. This is helpful during debugging and testing phases.
- **Development Environments**: Image tags are beneficial when working with different environments. You might use a *dev* tag for a development version, *qa* for quality assurance testing, and *prod* for production, each with their respective features and configurations.
- **Continuous Integration/Continuous Deployment (CI/CD)**: CI/CD pipelines often utilize image tags to automate the deployment process. New code changes can trigger the creation of a new image with a specific tag, enabling seamless updates.
- **Feature Branches**: When multiple developers are working on different features or bug fixes, they can create distinct image tags for their changes. This helps in isolating and testing individual features.
- **Customization**: You can use image tags to customize images with different configurations, dependencies, or optimizations, while keeping track of each variant.
- **Security and Patching**: When security vulnerabilities are discovered, you can create patched versions of images with updated tags, ensuring that your systems are using the latest secure versions.
- **Dockerfile Changes**: If you modify the Dockerfile or build process, you can use image tags to differentiate between images built from the previous and updated Dockerfiles.

Overall, image tags provide a structured way to manage and organize container images, enabling efficient development, deployment, and maintenance workflows.

### View image tag information by using the UI { #viewing-and-modifying-tags }

To review details about an image tag, such as its digest, size, and vulnerabilities, you can open the tag’s **Details** page in the Project Quay v2 UI. You can also view the tag’s security report and package list from the same page.

**Prerequisites**

- You have pushed an image tag to a repository.

**Procedure**

1. On the v2 UI, click **Repositories**.

2. Click the name of a repository.

3. Click the name of a tag. You are taken to the **Details** page of that tag. The page reveals the following information:

    - Name
    - Repository
    - Digest
    - Vulnerabilities
    - Creation
    - Modified
    - Size
    - Labels
    - How to fetch the image tag

4. Click **Security Report** to view the tag’s vulnerabilities. You can expand an advisory column to open up CVE data.

5. Click **Packages** to view the tag’s packages.

6. Click the name of the repository to return to the **Tags** page.

#### View model card information by using the UI { #viewing-model-card-information }

To view model card information for a machine learning artifact in Project Quay, you can open the Model Card tab on the tag Details page in the UI.

Model cards are essentially markdown (`.md`) files with additional metadata that provide information about a machine learning application. To view model card information, a manifest must have an annotation that is defined in your `config.yaml` file (for example, `application/x-mlmodel`) and include a model card stored as a layer in the manifest. When these conditions are met, a **Model Card** tab appears on the **Details** page of a tag.

**Prerequisites**

- You have pushed an artifact of that annotation type, and it includes a model card (`.md`) file.

**Procedure**

1. Update your `config.yaml` file to include the following information:

    ```yaml title="Example model card YAML"
    FEATURE_UI_MODELCARD: true
    UI_MODELCARD_ARTIFACT_TYPE: application/x-mlmodel
    UI_MODELCARD_ANNOTATION:
      org.opencontainers.image.description: "Model card metadata"
    UI_MODELCARD_LAYER_ANNOTATION:
      org.opencontainers.image.title: README.md
    ```

    where:

    `FEATURE_UI_MODELCARD`
    :   Specifies that the Model Card image tab in the UI is enabled.

    `UI_MODELCARD_ARTIFACT_TYPE`
    :   Specifies the model card artifact type. In this example, the artifact type is `application/x-mlmodel`.

    `UI_MODELCARD_ANNOTATION`
    :   Specifies that if an image does not have an `artifactType` defined, this field is checked at the manifest level. If a matching annotation is found, the system then searches for a layer with an annotation matching `UI_MODELCARD_LAYER_ANNOTATION`. This field is optional.

    `UI_MODELCARD_LAYER_ANNOTATION`
    :   Specifies that if an image has an `artifactType` defined and multiple layers, this field is used to locate the specific layer containing the model card. This field is optional.

2. Push an artifact of that annotation type, and one that includes a model card (`.md`) file, to your repository.

3. On the v2 UI, click **Repositories**.

4. Click the name of a repository.

5. Click the name of a tag. You are taken to the **Details** page of that tag.

6. Click **ModelCard** to view information about the image. For example: ![Modelcard information](../images/modelcard.png)

### View image tag information by using the API { #viewing-and-modifying-tags-api }

To view image tag details for a repository in Project Quay, you can use the API.

**Prerequisites**

- You have pushed an image tag to a Project Quay repository.
- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. To obtain tag information, you must use the [`GET /api/v1/repository/{repository}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#getrepo) API endpoint and pass in the `includeTags` parameter. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>?includeTags=true
    ```

    ```terminal title="Example output"
    {"namespace": "quayadmin", "name": "busybox", "kind": "image", "description": null, "is_public": false, "is_organization": false, "is_starred": false, "status_token": "d8f5e074-690a-46d7-83c8-8d4e3d3d0715", "trust_enabled": false, "tag_expiration_s": 1209600, "is_free_account": true, "state": "NORMAL", "tags": {"example": {"name": "example", "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000", "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d"}, "test": {"name": "test", "size": 2275314, "last_modified": "Tue, 14 May 2024 14:04:48 -0000", "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d"}}, "can_write": true, "can_admin": true}
    ```

2. Alternatively, you can use the [`GET /api/v1/repository/{repository}/tag/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepotags) endpoint. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test-two", "reversion": true, "start_ts": 1718737153, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 18 Jun 2024 18:59:13 -0000"}, {"name": "test-two", "reversion": false, "start_ts": 1718737029, "end_ts": 1718737153, "manifest_digest": "sha256:0cd3dd6236e246b349e63f76ce5f150e7cd5dbf2f2f1f88dbd734430418dbaea", "is_manifest_list": false, "size": 2275317, "last_modified": "Tue, 18 Jun 2024 18:57:09 -0000", "expiration": "Tue, 18 Jun 2024 18:59:13 -0000"}, {"name": "test-two", "reversion": false, "start_ts": 1718737018, "end_ts": 1718737029, "manifest_digest": "sha256:0cd3dd6236e246b349e63f76ce5f150e7cd5dbf2f2f1f88dbd734430418dbaea", "is_manifest_list": false, "size": 2275317, "last_modified": "Tue, 18 Jun 2024 18:56:58 -0000", "expiration": "Tue, 18 Jun 2024 18:57:09 -0000"}, {"name": "sample_tag", "reversion": false, "start_ts": 1718736147, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 18 Jun 2024 18:42:27 -0000"}, {"name": "test-two", "reversion": false, "start_ts": 1717680780, "end_ts": 1718737018, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Thu, 06 Jun 2024 13:33:00 -0000", "expiration": "Tue, 18 Jun 2024 18:56:58 -0000"}, {"name": "tag-test", "reversion": false, "start_ts": 1717680378, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Thu, 06 Jun 2024 13:26:18 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000"}], "page": 1, "has_additional": false}
    ```

### Add a new image tag to an image by using the UI { #adding-a-new-tag-to-image }

To create an alias for an existing image, you can add a new tag to it from the **Repositories** page of the Project Quay v2 UI. The new tag points to the same image and appears immediately in the repository’s tag list.

**Procedure**

1. On the Project Quay v2 UI dashboard, click **Repositories** in the navigation pane.

2. Click the name of a repository that has image tags.

3. Click the menu kebab, then click **Add new tag**.

4. Enter a name for the tag, then, click **Create tag**.

    The new tag is now listed on the **Repository Tags** page.

### Add a new tag to an image tag to an image by using the API { #adding-tags-api }

To add a new tag or restore an older tag on an image in Project Quay, you can use the API.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. You can change which image a tag points to or create a new tag by using the [`PUT /api/v1/repository/{repository}/tag/{tag}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#changetag) command:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "manifest_digest": "<manifest_digest>"
      }' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
    ```

    ```terminal title="Example output"
    "Updated"
    ```

2. You can restore a repository tag to its previous image by using the [`POST /api/v1/repository/{repository}/tag/{tag}/restore`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#restoretag) command. For example:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "manifest_digest": <manifest_digest>
      }' \
      quay-server.example.com/api/v1/repository/quayadmin/busybox/tag/test/restore
    ```

    ```terminal title="Example output"
    {}
    ```

3. To see a list of tags after creating a new tag you can use the [`GET /api/v1/repository/{repository}/tag/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepotags) command. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
       https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test", "reversion": false, "start_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715697708, "end_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:41:48 -0000", "expiration": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715695488, "end_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:04:48 -0000", "expiration": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715631517, "end_ts": 1715695488, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Mon, 13 May 2024 20:18:37 -0000", "expiration": "Tue, 14 May 2024 14:04:48 -0000"}], "page": 1, "has_additional": false}
    ```

### Add and manage labels by using the UI { #adding-managing-labels }

You can add key-value labels to an image tag in the Project Quay v2 UI to record metadata such as a release date or build source. Administrators can add, edit, or remove labels for any tag in a repository.

**Procedure**

1. On the v2 UI dashboard, click **Repositories** in the navigation pane.

2. Click the name of a repository that has image tags.

3. Click the menu kebab for an image and select **Edit labels**.

4. In the **Edit labels** window, click **Add new label**.

5. Enter a label for the image tag using the `key=value` format, for example, `com.example.release-date=2023-11-14`.

    !!! note

        The following error is returned when failing to use the `key=value` format: `Invalid label format, must be key value separated by =`.

6. Click the whitespace of the box to add the label.

7. Optional. Add a second label.

8. Click **Save labels** to save the label to the image tag. The following notification is returned: `Created labels successfully`.

9. Optional. Click the same image tag’s menu kebab → **Edit labels** → **X** on the label to remove it; alternatively, you can edit the text. Click **Save labels**. The label is now removed or edited.

### Add and manage labels by using the API { #adding-managing-labels-api }

To add, list, retrieve, or delete labels on image manifests in Project Quay, you can use the repository manifest labels API endpoints with an OAuth 2 access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Use the `GET /api/v1/repository/{repository}/manifest/{manifestref}` command to retrieve the details of a specific manifest in a repository:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>
    ```

2. Use the `GET /api/v1/repository/{repository}/manifest/{manifestref}/labels` command to retrieve a list of labels for a specific manifest:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels
    ```

    ```terminal title="Example output"
    {"labels": [{"id": "e9f717d2-c1dd-4626-802d-733a029d17ad", "key": "org.opencontainers.image.url", "value": "https://github.com/docker-library/busybox", "source_type": "manifest", "media_type": "text/plain"}, {"id": "2d34ec64-4051-43ad-ae06-d5f81003576a", "key": "org.opencontainers.image.version", "value": "1.36.1-glibc", "source_type": "manifest", "media_type": "text/plain"}]}
    ```

3. Use the `GET /api/v1/repository/{repository}/manifest/{manifestref}/labels/{labelid}` command to obtain information about a specific manifest:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels/<label_id>
    ```

    ```terminal title="Example output"
    {"id": "e9f717d2-c1dd-4626-802d-733a029d17ad", "key": "org.opencontainers.image.url", "value": "https://github.com/docker-library/busybox", "source_type": "manifest", "media_type": "text/plain"}
    ```

4. Add an additional label to a manifest in a given repository with the `POST /api/v1/repository/{repository}/manifest/{manifestref}/labels` command. For example:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "key": "<key>",
        "value": "<value>",
        "media_type": "<media_type>"
      }' \
      https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels
    ```

    ```terminal title="Example output"
    {"label": {"id": "346593fd-18c8-49db-854f-4cb1fb76ff9c", "key": "example-key", "value": "example-value", "source_type": "api", "media_type": "text/plain"}}
    ```

5. Delete a label by using the `DELETE /api/v1/repository/{repository}/manifest/{manifestref}/labels/{labelid}` command:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels/<labelid>
    ```

    This command does not return output in the CLI. You can list labels again to confirm that the label was removed.

### Setting tag expirations { #setting-tag-expirations-v2-ui }

You can set image tags in Project Quay to expire at a chosen date and time. Expired tags are deleted from the repository according to your time machine retention settings.

This feature includes the following characteristics:

- When an image tag expires, it is deleted from the repository. If it is the last tag for a specific image, the image is also set to be deleted.
- Expiration is set on a per-tag basis. It is not set for a repository as a whole.
- After a tag is expired or deleted, it is not immediately removed from the registry. This is contingent upon the allotted time designed in the *time machine* feature, which defines when the tag is permanently deleted, or garbage collected. By default, this value is set at *14 days*, however the administrator can adjust this time to one of multiple options. Up until the point that garbage collection occurs, tags changes can be reverted.

The Project Quay superuser has no special privilege related to deleting expired images from user repositories. There is no central mechanism for the superuser to gather information and act on user repositories. It is up to the owners of each repository to manage expiration and the deletion of their images.

Tag expiration can be set up in one of three ways:

- By setting the `quay.expires-after=` label in the Dockerfile when the image is created. This sets a time to expire from when the image is built. This label only works for image manifests.

- By setting the `quay.expires-after=` annotation label in the Dockerfile when the image is created. `--annotation` can be passed in for both image manifests and image indexes.

- By selecting an expiration date on the Quay UI. For example:

    ![Change tag expiration under the Options icon or from the EXPIRES column](../images/tag-expires-ui.png)

Setting tag expirations can help automate the cleanup of older or unused tags, helping to reduce storage space.

!!! note

    Immutable tags are excluded from auto-pruning, but they can still expire. To retire a locked production tag, use per-tag expiration instead of an auto-prune policy.

#### Set tag expiration from a repository { #setting-tag-expiration-using-ui }

To set a tag expiration date in Project Quay, you can use the repository **Tags** page. You can change expiration for one tag or for multiple tags at once.

**Procedure**

1. On the Project Quay v2 UI dashboard, click **Repositories** in the navigation pane.

2. Click the name of a repository that has image tags.

3. Click the menu kebab for an image and select **Change expiration**.

4. Optional. Alternatively, you can bulk add expiration dates by clicking the box of multiple tags, and then select **Actions** → **Set expiration**.

5. In the **Change Tags Expiration** window, set an expiration date, specifying the day of the week, month, day of the month, and year. For example, `Wednesday, November 15, 2023`. Alternatively, you can click the calendar button and manually select the date.

6. Set the time, for example, `2:30 PM`.

7. Click **Change Expiration** to confirm the date and time. The following notification is returned: `Successfully set expiration for tag test to Nov 15, 2023, 2:26 PM`.

8. On the Project Quay v2 UI **Tags** page, you can see when the tag is set to expire. For example:

    ![Project Quay v2 UI tag expiration](../images/tag-expiration-v2-ui.png)

#### Set tag expiration from a Dockerfile { #setting-tag-expiration-from-dockerfile }

To expire an image tag automatically in Project Quay, you can add a `quay.expires-after` label in a Dockerfile. Expiration starts when you push the image to the registry.

You can add a label, for example, `quay.expires-after=20h` to an image tag by using the `docker label` command to cause the tag to automatically expire after the time that is indicated. The following values for hours, days, or weeks are accepted:

- `1h`
- `2d`
- `3w`

Expiration begins from the time that the image is pushed to the registry.

**Procedure**

- Enter the following `docker label` command to add a label to the desired image tag. The label should be in the format `quay.expires-after=20h` to indicate that the tag should expire after 20 hours. Replace `20h` with the desired expiration time. For example:

    ```terminal
    $ docker label quay.expires-after=20h quay-server.example.com/quayadmin/<image>:<tag>
    ```

#### Set tag expiration using annotations { #setting-tag-expiration-annotation }

To expire an image tag automatically in Project Quay, you can push an image with a `quay.expires-after` annotation. You can apply the annotation to manifests and indexes.

You can add an annotation, for example, `quay.expires-after=20h`, by using the `--annotation` flag when you push an image. The following values for hours, days, or weeks are accepted:

- `1h`
- `2d`
- `3w`

Expiration begins from the time that the image is pushed to the registry.

!!! note

    Using the `--annotation` flag is simplest using the `oras` CLI tool.

**Prerequisites**

- You have downloaded the `oras` CLI.

**Procedure**

1. Enter the following `oras push --annotation` command to add an annotation to the desired image tag. The annotation should be in the format `quay.expires-after=<value>` to indicate that the tag should expire the set time. For example:

    ```terminal
    $ oras push --annotation quay.expires-after=<value> \
      <quay-server.example.com>/<organization>/<repository>:<tag> \
      <file_path>:<media_type>
    ```

    ```terminal title="Example output"
    ✓ Uploaded  hello.txt                                                                                                       12/12  B 100.00%  321ms
      └─ sha256:74b9e308133afb3bceae961097cb2aa481483869d695ce1414cd2bc7f046027c
    ✓ Uploaded  application/vnd.oci.empty.v1+json                                                                                 2/2  B 100.00%  328ms
      └─ sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
    ✓ Uploaded  application/vnd.oci.image.manifest.v1+json                                                                    620/620  B 100.00%     0s
      └─ sha256:c370e931b5eca44fd753bd92e6991ed3be70008e8df15078083359409111f8c3
    Pushed [registry] quay-server.example.com/fortestuser/busybox:test2
    ArtifactType: application/vnd.unknown.artifact.v1
    ```

2. Confirm that the expiration date has been applied by checking the Project Quay UI, or by entering the following command:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/?specificTag=<tag>" \
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test2", "reversion": false, "start_ts": 1743706344, "end_ts": 1743778344, "manifest_digest": "sha256:c370e931b5eca44fd753bd92e6991ed3be70008e8df15078083359409111f8c3", "is_manifest_list": false, "size": 12, "last_modified": "Thu, 03 Apr 2025 18:52:24 -0000", "expiration": "Fri, 04 Apr 2025 14:52:24 -0000"}, {"name": "test2", "reversion": false, "start_ts": 1742493776, "end_ts": 1743706344, "manifest_digest": "sha256:d80aa3d7f5f5388cfae543b990d3cd3d47ff51c48ef29ff66102427bf7bc0a88", "is_manifest_list": false, "size": 2266046, "last_modified": "Thu, 20 Mar 2025 18:02:56 -0000", "expiration": "Thu, 03 Apr 2025 18:52:24 -0000"}], "page": 1, "has_additional": false}
    ```

#### Remove tag expiration using annotations { #removing-tag-expiration-annotation }

To clear a tag expiration annotation in Project Quay, you can push the image again with quay.expires-after set to never. The latest manifest no longer carries an expiration time.

With the `oras` CLI tool, you can unset previously established expiration times.

**Prerequisites**

- You have downloaded the `oras` CLI.
- You have pushed an image with the `quay.expires-after=<value>` annotation.

**Procedure**

1. Enter the following `oras push --annotation` command to remove an annotation to the desired image tag. The annotation should be in the format `quay.expires-after=never`. For example:

    ```terminal
    $ oras push --annotation quay.expires-after=never \
      <quay-server.example.com>/<organization>/<repository>:<tag> \
      <file_path>:<media_type>
    ```

    ```terminal title="Example output"
    ✓ Uploaded  hello.txt                                                                                                       12/12  B 100.00%  321ms
      └─ sha256:74b9e308133afb3bceae961097cb2aa481483869d695ce1414cd2bc7f046027c
    ✓ Uploaded  application/vnd.oci.empty.v1+json                                                                                 2/2  B 100.00%  328ms
      └─ sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
    ✓ Uploaded  application/vnd.oci.image.manifest.v1+json                                                                    620/620  B 100.00%     0s
      └─ sha256:c370e931b5eca44fd753bd92e6991ed3be70008e8df15078083359409111f8c3
    Pushed [registry] quay-server.example.com/fortestuser/busybox:test2
    ArtifactType: application/vnd.unknown.artifact.v1
    ```

2. The latest manifest will no longer have an expiration time. Confirm that the expiration date has been removed by checking the Project Quay UI, or by entering the following command:

    ```terminal
    {"tags": [{"name": "test2", "reversion": false, "start_ts": 1743708135, "manifest_digest": "sha256:19e3a3501b4125cce9cb6bb26ac9207c325259bef94dc66490b999f93c4c83a9", "is_manifest_list": false, "size": 12, "last_modified": "Thu, 03 Apr 2025 19:22:15 -0000"}, {"name": "test2", "reversion": false, "start_ts": 1743706344, "end_ts": 1743708135}]}
    ```

    Note that no expiration time is listed.

**Additional resources**

- [Installation](https://oras.land/docs/installation)

#### Set tag expirations by using the API { #setting-tag-expirations-api }

To set when an image tag expires in Project Quay, you can use the API.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

- You can set when an image a tag expires by using the [`PUT /api/v1/repository/{repository}/tag/{tag}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#changetag) command and passing in the expiration field:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "expiration": "<seconds since epoch>"
      }' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
    ```

    ```terminal title="Example output"
    "Updated"
    ```

### Fetch an image by tag or digest { #fetching-images-and-tags }

To fetch an image from Project Quay, you can pull by tag or by digest. Digests provide an immutable reference to a specific image manifest.

**Procedure**

1. Navigate to the **Tags** page of a repository.

2. Under **Manifest**, click the **Fetch Tag** icon.

3. When the popup box appears, users are presented with the following options:

    - Podman Pull (by tag)

    - Docker Pull (by tag)

    - Podman Pull (by digest)

    - Docker Pull (by digest)

        Selecting any one of the four options returns a command for the respective client that allows users to pull the image.

4. Click **Copy Command** to copy the command, which can be used on the command-line interface (CLI). For example:

    ```terminal
    $ podman pull quay-server.example.com/quayadmin/busybox:test2
    ```

### View Project Quay tag history by using the UI { #viewing-tag-history-v2-ui }

To review changes made to an image over time, you can open its **Tag History** page in the Project Quay v2 UI. You can search by tag name, filter by date range, and see when each tag was modified.

**Procedure**

1. On the Project Quay v2 UI dashboard, click **Repositories** in the navigation pane.

2. Click the name of a repository that has image tags.

3. Click **Tag History**. On this page, you can perform the following actions:

    - Search by tag name
    - Select a date range
    - View tag changes
    - View tag modification dates and the time at which they were changed

### View Project Quay tag history by using the API { #viewing-tag-history-v2-api }

To review the history of image tags in a Project Quay repository, you can use the API.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. Enter the following command to view tag history by using the [`GET /api/v1/repository/{repository}/tag/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepotags) command and passing in one of the following queries:

    - **onlyActiveTags=&lt;true/false>**: Filters to only include active tags.

    - **page=&lt;number>**: Specifies the page number of results to retrieve.

    - **limit=&lt;number>**: Limits the number of results per page.

    - **specificTag=&lt;tag_name>**: Filters the tags to include only the tag with the specified name.

        ```terminal
        $ curl -X GET \
          -H "Authorization: Bearer <bearer_token>" \
          -H "Accept: application/json" \
          "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/tag/?onlyActiveTags=true&page=1&limit=10"
        ```

        ```terminal title="Example output"
        {"tags": [{"name": "test-two", "reversion": false, "start_ts": 1717680780, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Thu, 06 Jun 2024 13:33:00 -0000"}, {"name": "tag-test", "reversion": false, "start_ts": 1717680378, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Thu, 06 Jun 2024 13:26:18 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000"}], "page": 1, "has_additional": false}
        ```

2. By using the `specificTag=<tag_name>` query, you can filter results for a specific tag. For example:

    ```terminal
    $ curl -X GET   -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"   "<quay-server.example.com>/api/v1/repository/quayadmin/busybox/tag/?onlyActiveTags=true&page=1&limit=20&specificTag=test-two"
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test-two", "reversion": true, "start_ts": 1718737153, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 18 Jun 2024 18:59:13 -0000"}], "page": 1, "has_additional": false}
    ```

### Immutable tags overview { #immutable-tag-overview }

Immutable tags allow users to lock specific image tags to prevent them from being overwritten, modified, manually deleted, or auto-pruned. Per-tag expiration can still retire an immutable tag. 

Immutable tabs help ensure a stable, trusted reference for builds and releases, meeting strict regulatory and compliance requirements. When a tag is marked as immutable, the system blocks tag overwrites, manual or API deletions, and auto-pruning by background workers. Auto-prune exclusion is permanent and is not configurable. Per-tag expiration still applies: an immutable tag can expire and be deleted by expiration, including the `quay.expires-after` label or annotation, even though auto-prune will never remove it. Manifest labels associated with an immutable tag cannot be changed.

Immutability can be applied to tags in organizations and organization-owned repositories through three methods:

- **Individual Tag Settings:** Users with write access can manually toggle the immutable status of a specific tag via the Project Quay v2 UI or the API.
- **Immutability Policies:** Administrators can define regex patterns (for example, `release-*`) at the organization or repository level. Any tag pushed that matches the pattern is automatically marked as immutable.
- **Manifest Labels:** Developers can trigger immutability during the build process by including the `quay.immutable=true` label in their Dockerfile or Containerfile.

!!! note

    Immutable tags are not available for personal user namespaces.

#### Manage tag immutability by using the UI { #making-tag-immutable-ui }

To prevent a tag from being changed or deleted, you can manage its immutability by using the UI. Use the **Tag** menu to set or remove immutability for a tag.

**Prerequisites**

- You have logged into Project Quay.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

1. On the Project Quay v2 UI, click **Organizations** and then the name of the organization where the tag is located.
2. Click the name of the repository where the tag is located.
3. Click **Tags** in the navigation pane.
4. For the tag that you want to make immutable, click the menu kebab icon and then click **Make immutable**.
5. Optional: To remove the immutability policy, click the menu kebab icon and then click **Remove immutability**.

#### Manage tag immutability by using the Project Quay API { #making-tag-immutable-api }

To prevent a tag from being changed or deleted, you can manage its immutability by using the Project Quay API. Use the `PUT /api/v1/repository/{repository}/tag/{tag}` endpoint to set or remove immutability for a tag.

**Prerequisites**

- You have logged into Project Quay.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

1. Use the `PUT /api/v1/repository/{repository}/tag/{tag}` endpoint to set immutability for a tag. For example:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "immutable": true
      }' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
    ```

    ```terminal title="Example output"
    "Updated"
    ```

2. Use the `PUT /api/v1/repository/{repository}/tag/{tag}` endpoint to remove immutability for a tag. For example:

    ```terminal
    $ curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "immutable": false
      }' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
    ```

    ```terminal title="Example output"
    "Updated"
    ```

#### Set immutability policy by using the UI { #immutability-policy-ui }

To protect image tags from overwrite or deletion, you can set an immutability policy for an organization or a repository in {product_title} by using the v2 UI.

**Prerequisites**

- You have logged into Project Quay.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

1. On the Project Quay v2 UI, click **Repositories** or **Organization**.

2. Click the name of the repository or organization.

3. Click **Settings** → **Immutability Policies**.

4. Click **Add policy**.

5. Add a tag pattern, for example, `release-*`.

6. Select a pattern behavior. The following options are available:

    - **Tags matching pattern are immutable** - With this option, tags that match the pattern will be immutable and cannot be modified or deleted.
    - **Tags NOT matching pattern are immutable** - With this option, tags that do NOT match the pattern will be immutable and cannot be modified or deleted.

7. Click **Save**.

8. Optional. Update the policy by clicking the **Edit** (pencil icon) icon.

9. Optional. Delete the policy by clicking the **Delete** (trash icon) icon.

10. Optional. Add an additional policy by clicking **Add policy**.

#### Create an immutability policy by using the Project Quay API { #creating-immutability-policy-api }

To protect image tags from overwrite or deletion, you can create an immutability policy for an organization or a repository in Project Quay by using the API. Send a `POST` request with your bearer token and a JSON body that includes the tag pattern and match rule.

**Prerequisites**

- You have created an OAuth access token.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

- Create an immutability policy for an organization by using the `POST /api/v1/organization/{orgname}/immutabilitypolicy/` endpoint. For example:

    ```terminal
    $ curl -X POST -H "Authorization: Bearer <access_token>" -H "Content-Type: application/json" -d '{"tagPattern": ".*", "tagPatternMatches": true}' http://<quay-server.example.com>/api/v1/organization/<organization_name>/immutabilitypolicy/
    ```

- Create an immutability policy for an organization repository by using the `POST /api/v1/repository/{repository}/immutabilitypolicy/` endpoint. For example:

    ```text
    $ curl -X POST -H "Authorization: Bearer <access_token>" -H "Content-Type: application/json" -d '{"tagPattern": ".*", "tagPatternMatches": true}' http://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/immutabilitypolicy/
    ```

    ```terminal title="Example output"
    {"uuid": "ce2bdcc0-ced2-4a1a-ac36-78a9c1bed8c7"}
    ```

#### List an immutability policy by using the Project Quay API { #listing-immutability-policy-api }

To view or audit which tags are protected, you can list immutability policies for an organization or a repository in Project Quay by using the API. Send `GET` requests with your bearer token to retrieve all policies or a single policy by UUID.

**Prerequisites**

- You have created an OAuth access token.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

- Retrieve all immutability policies for an organization by using the `GET /api/v1/organization/{orgname}/immutabilitypolicy/` endpoint. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/organization/<organization_name>/immutabilitypolicy/
    ```

    ```terminal title="Example output"
    {"policies": [{"uuid": "3aae3390-de53-4b82-a2b7-4da8fe5dbe11", "tagPattern": ".*", "tagPatternMatches": true}]}
    ```

- Retrieve all immutability policies for a repository by using the `GET /api/v1/repository/{repository}/immutabilitypolicy/` endpoint. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/immutabilitypolicy/
    ```

    ```terminal title="Example output"
    {"policies": [{"uuid": "87f75fb5-d023-4054-87b4-469f37a59638", "tagPattern": ".*", "tagPatternMatches": true}]}
    ```

- List information about a specific immutability policy for an organization by using the `GET /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/organization/<organization_name>/immutabilitypolicy/<policy_uuid>/
    ```

    ```terminal title="Example output"
    {"policies": [{"uuid": "87f75fb5-d023-4054-87b4-469f37a59638", "tagPattern": ".*", "tagPatternMatches": true}]}
    ```

- List information about a specific immutability policy for a repository by using the `GET /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/immutabilitypolicy/<policy_uuid>/
    ```

    ```terminal title="Example output"
    {"uuid": "87f75fb5-d023-4054-87b4-469f37a59638", "tagPattern": ".*", "tagPatternMatches": true}
    ```

#### Update an immutability policy by using the Project Quay API { #updating-immutability-policy-api }

To change the tag pattern or match rule of an existing policy, you can update an immutability policy for an organization or a repository in {product_title} by using the API. Send a `PUT` request with your bearer token and the policy UUID, and a JSON body with the new tag pattern and match rule.

**Prerequisites**

- You have created an OAuth access token.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

- Update an immutability policy for an organization by using the `PUT /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    curl -X PUT \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -d '{"tagPattern": ".*", "tagPatternMatches": true}' \
      "https://<quay-server.example.com>/api/v1/organization/test/immutabilitypolicy/3aae3390-de53-4b82-a2b7-4da8fe5dbe11"
    ```

- Update an immutability policy for a repository by using the `PUT /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    $ curl -X PUT -H "Authorization: Bearer <access_token>" -H "Content-Type: application/json" -d '{"tagPattern": ".*", "tagPatternMatches": true}' http://<quay-server.example.com>/api/v1/repository/<repository_name>/<namespace>/immutabilitypolicy/<policy_uuid>/
    ```

#### Delete an immutability policy by using the Project Quay API { #deleting-immutability-policy-api }

To remove an immutability policy so that tags can be modified or deleted again, you can delete the policy for an organization or a repository in Project Quay by using the API. Send a `DELETE` request with your bearer token and the policy UUID.

**Prerequisites**

- You have created an OAuth access token.
- You have set `FEATURE_IMMUTABLE_TAGS` to `True` in your `config.yaml` file.

**Procedure**

- Delete an immutability policy for an organization by using the `DELETE /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    $ curl -X DELETE -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/organization/<organization_name>/immutabilitypolicy/<policy_uuid>/
    ```

    ```terminal title="Example output"
    {"uuid": "3aae3390-de53-4b82-a2b7-4da8fe5dbe11"}
    ```

- Delete an immutability policy for a repository by using the `DELETE /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid}/` endpoint. For example:

    ```terminal
    $ curl -X DELETE -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/immutabilitypolicy/<policy_uuid>/
    ```

    ```terminal title="Example output"
    {"uuid": "87f75fb5-d023-4054-87b4-469f37a59638"}
    ```

### Delete an image tag { #deleting-a-tag }

To remove a specific version of a container image from a repository, you can delete its tag from the Project Quay v2 UI. Depending on your time machine retention settings, you might be able to revert a deleted tag later.

**Procedure**

1. On the **Repositories** page of the v2 UI, click the name of the image you want to delete, for example, `quay/admin/busybox`.

2. Click the **More Actions** drop-down menu.

3. Click **Delete**.

    !!! note

        If desired, you could click **Make Public** or **Make Private**.

4. Type **confirm** in the box, and then click **Delete**.

5. After deletion, you are returned to the **Repositories** page.

    !!! note

        Deleting an image tag can be reverted based on the amount of time allotted assigned to the *time machine* feature. For more information, see "Reverting tag changes".

### Delete an image by using the API { #deleting-tags-api }

To remove an image tag from a Project Quay repository, you can use the API.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. You can delete an image tag by using the [`DELETE /api/v1/repository/{repository}/tag/{tag}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#deletefulltag) command:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
    ```

    This command does not return output in the CLI. Continue on to the next step to return a list of tags.

2. To see a list of tags after deleting a tag, you can use the [`GET /api/v1/repository/{repository}/tag/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepotags) command. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
       https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test", "reversion": false, "start_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715697708, "end_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:41:48 -0000", "expiration": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715695488, "end_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:04:48 -0000", "expiration": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715631517, "end_ts": 1715695488, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Mon, 13 May 2024 20:18:37 -0000", "expiration": "Tue, 14 May 2024 14:04:48 -0000"}], "page": 1, "has_additional": false}
    ```

### Revert tag changes by using the UI { #reverting-tag-changes }

To revert tag changes in Project Quay, you can use the UI within the time machine window. You restore a previous tag state before permanent deletion.

**Procedure**

1. On the **Repositories** page of the v2 UI, click the name of the image you want to revert.
2. Click the **Tag History** tab.
3. Find the point in the timeline at which image tags were changed or removed. Next, click the option under **Revert** to restore a tag to its image.

### Revert tag changes by using the API { #reverting-tag-changes-api }

To restore a previous image for a tag in Project Quay, you can use the API.

Quay offers a comprehensive *time machine* feature that allows older images tags to remain in the repository for set periods of time so that they can revert changes made to tags. This feature allows users to revert tag changes, like tag deletions.

**Prerequisites**

- You have [Created an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#creating-oauth-access-token).

**Procedure**

1. You can restore a repository tag to its previous image by using the [`POST /api/v1/repository/{repository}/tag/{tag}/restore`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#restoretag) command. For example:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "manifest_digest": <manifest_digest>
      }' \
      quay-server.example.com/api/v1/repository/quayadmin/busybox/tag/test/restore
    ```

    ```terminal title="Example output"
    {}
    ```

2. To see a list of tags after restoring an old tag you can use the [`GET /api/v1/repository/{repository}/tag/`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listrepotags) command. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
       https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag
    ```

    ```terminal title="Example output"
    {"tags": [{"name": "test", "reversion": false, "start_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "example", "reversion": false, "start_ts": 1715697708, "end_ts": 1715698131, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:41:48 -0000", "expiration": "Tue, 14 May 2024 14:48:51 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715695488, "end_ts": 1716324069, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Tue, 14 May 2024 14:04:48 -0000", "expiration": "Tue, 21 May 2024 20:41:09 -0000"}, {"name": "test", "reversion": false, "start_ts": 1715631517, "end_ts": 1715695488, "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d", "is_manifest_list": false, "size": 2275314, "last_modified": "Mon, 13 May 2024 20:18:37 -0000", "expiration": "Tue, 14 May 2024 14:04:48 -0000"}], "page": 1, "has_additional": false}
    ```

## Viewing and exporting logs { #use-quay-view-export-logs }

Activity logs in Project Quay record repository and namespace events for operations and security review. You can view usage patterns and export logs for longer-term retention.

Usage logs might reveal the following information:

- **Resource Planning**: Usage logs can provide data on the number of image pulls, pushes, and overall traffic to your registry.
- **User Activity**: Logs can help you track user activity, showing which users are accessing and interacting with images in the registry. This can be useful for auditing, understanding user behavior, and managing access controls.
- **Usage Patterns**: By studying usage patterns, you can gain insights into which images are popular, which versions are frequently used, and which images are rarely accessed. This information can help prioritize image maintenance and cleanup efforts.
- **Security Auditing**: Usage logs enable you to track who is accessing images and when. This is crucial for security auditing, compliance, and investigating any unauthorized or suspicious activity.
- **Image Lifecycle Management**: Logs can reveal which images are being pulled, pushed, and deleted. This information is essential for managing image lifecycles, including deprecating old images and ensuring that only authorized images are used.
- **Compliance and Regulatory Requirements**: Many industries have compliance requirements that mandate tracking and auditing of access to sensitive resources. Usage logs can help you demonstrate compliance with such regulations.
- **Identifying Abnormal Behavior**: Unusual or abnormal patterns in usage logs can indicate potential security breaches or malicious activity. Monitoring these logs can help you detect and respond to security incidents more effectively.
- **Trend Analysis**: Over time, usage logs can provide trends and insights into how your registry is being used. This can help you make informed decisions about resource allocation, access controls, and image management strategies.

There are multiple ways of accessing log files:

- Viewing logs through the web UI.
- Exporting logs so that they can be saved externally.
- Accessing log entries using the API.

To access logs, you must have administrative privileges for the selected repository or namespace.

!!! note

    A maximum of 100 log results are available at a time via the API. To gather more results that that, you must use the log exporter feature described in this chapter.

### View usage logs { #viewing-usage-logs-v2-ui }

To review how your registry is being used, you can view usage logs for an organization, repository, or namespace in the Project Quay v2 UI. You can filter by date range and export the logs for later use.

**Procedure**

1. Log in to your Project Quay registry.

2. Navigate to an Organization, repository, or namespace for which you are an administrator of.

3. Click **Logs**.

    ![Logs page](../images/logsv2-ui.png)

4. Optional. Set the date range for viewing log entries by adding dates to the **From** and **To** boxes.

5. Optional. Export the logs by clicking **Export**. You must enter an email address or a valid callback URL that uses the HTTP or HTTPS scheme. This process can take an hour depending on how many logs there are.

### Viewing usage logs by using the API { #viewing-usage-logs-v2-api }

To review registry activity, you can view usage logs by organization or repository through the Project Quay API. You can aggregate logs, list detailed entries, filter by user or date range, and page through results.

**Additional resources**

- [Creating an OAuth access token](https://access.redhat.com/documentation/en-us/red_hat_quay/3/html-single/red_hat_quay_api_reference/index#creating-oauth-access-token)

#### View aggregated logs { #viewing-aggregated-logs-api }

To review grouped activity for a user, organization, or repository in Project Quay, you can retrieve aggregated logs through the API. You can filter results by performer and date range.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Use the `GET /api/v1/user/aggregatelogs` API endpoint to return the aggregated (or grouped) logs for the current user:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "https://<quay-server.example.com>/api/v1/user/aggregatelogs"
    ```

    The following example shows aggregated log output:

    ```terminal
    {"aggregated": [{"kind": "create_tag", "count": 1, "datetime": "Tue, 18 Jun 2024 00:00:00 -0000"}, {"kind": "manifest_label_add", "count": 1, "datetime": "Tue, 18 Jun 2024 00:00:00 -0000"}, {"kind": "push_repo", "count": 2, "datetime": "Tue, 18 Jun 2024 00:00:00 -0000"}, {"kind": "revert_tag", "count": 1, "datetime": "Tue, 18 Jun 2024 00:00:00 -0000"}]}
    ```

    You can also pass in the `performer` and `starttime/endtime` queries to obtain aggregated logs for a specific user between a specific time period. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "<quay-server.example.com>/api/v1/user/aggregatelogs?performer=<username>&starttime=<MM/DD/YYYY>&endtime=<MM/DD/YYYY>"
    ```

2. View aggregated logs by organization by using the `GET /api/v1/organization/{orgname}/aggregatelogs` endpoint. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "<quay-server.example.com>/api/v1/organization/{orgname}/aggregatelogs"
    ```

3. View aggregated logs by repository by using the `GET /api/v1/repository/{repository}/aggregatelogs` endpoint. The following example includes the `starttime/endtime` fields:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "<quay-server.example.com>/api/v1/repository/<repository_name>/<namespace>/aggregatelogs?starttime=2024-01-01&endtime=2024-06-18""
    ```

#### View detailed logs { #viewing-logs-api }

To inspect individual registry events for a user, organization, or repository in Project Quay, you can retrieve detailed logs through the API. You can filter results by performer and date range.

**Procedure**

1. Use the `GET /api/v1/user/logs` API endpoint to return a list of log entries for a user. For example:

    ```terminal
    $ curl -X GET   -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"   "<quay-server.example.com>/api/v1/user/logs"
    ```

    You can also pass in the `performer` and `starttime/endtime` queries to obtain logs for a specific user between a specific time period. For example:

    ```terminal
    $ curl -X GET   -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"   "http://quay-server.example.com/api/v1/user/logs?performer=quayuser&starttime=01/01/2024&endtime=06/18/2024"
    ```

    The following example shows detailed log output:

    ```terminal
    ---
    {"start_time": "Mon, 01 Jan 2024 00:00:00 -0000", "end_time": "Wed, 19 Jun 2024 00:00:00 -0000", "logs": [{"kind": "revert_tag", "metadata": {"username": "quayuser", "repo": "busybox", "tag": "test-two", "manifest_digest": "sha256:57583a1b9c0a7509d3417387b4f43acf80d08cdcf5266ac87987be3f8f919d5d"}, "ip": "192.168.1.131", "datetime": "Tue, 18 Jun 2024 18:59:13 -0000", "performer": {"kind": "user", "name": "quayuser", "is_robot": false, "avatar": {"name": "quayuser", "hash": "b28d563a6dc76b4431fc7b0524bbff6b810387dac86d9303874871839859c7cc", "color": "#17becf", "kind": "user"}}}, {"kind": "push_repo", "metadata": {"repo": "busybox", "namespace": "quayuser", "user-agent": "containers/5.30.1 (github.com/containers/image)", "tag": "test-two", "username": "quayuser", }
    ---
    ```

2. Use the `GET /api/v1/organization/{orgname}/logs` endpoint to return logs for a specified organization:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "http://<quay-server.example.com>/api/v1/organization/{orgname}/logs"
    ```

3. Use the `GET /api/v1/repository/{repository}/logs` endpoint to return logs for a specified repository:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "http://<quay-server.example.com>/api/v1/repository/{repository}/logs"
    ```

### Export repository logs by using the UI { #use-quay-export-logs }

To export repository logs from Project Quay, you can use the Export Logs feature in the UI. You receive the exported data by email or callback URL, and it expires after a set time.

This feature has the following benefits and constraints:

- You can choose a range of dates for the logs you want to gather from a repository.
- You can request that the logs be sent to you by an email attachment or directed to a callback URL.
- To export logs, you must be an administrator of the repository or namespace.
- 30 days worth of logs are retained for all users.
- Export logs only gathers log data that was previously produced. It does not stream logging data.
- Your Project Quay instance must be configured for external storage for this feature. Local storage does not work for exporting logs.
- When logs are gathered and made available to you, you should immediately copy that data if you want to save it. By default, the data expires after one hour.

Use the following procedure to export logs.

**Procedure**

1. Select a repository for which you have administrator privileges.

2. Click the **Logs** tab.

3. Optional. If you want to specify specific dates, enter the range in the **From** and **to** boxes.

4. Click the **Export Logs** button. An Export Usage Logs pop-up appears, as shown

    ![Enter email or callback URL to receive exported logs](../images/export-usage-logs.png)

5. Enter an email address or callback URL to receive the exported log. For the callback URL, you can use a URL to a specified domain, for example, &lt;webhook.site>.

6. Select **Confirm** to start the process for gather the selected log entries. Depending on the amount of logging data being gathered, this can take anywhere from a few minutes to several hours to complete.

7. When the log export is completed, the one of following two events happens:

    - An email is received, alerting you to the available of your requested exported log entries.

    - A successful status of your log export request from the webhook URL is returned. Additionally, a link to the exported data is made available for you to delete to download the logs.

        !!! note

            The URL points to a location in your Project Quay external storage and is set to expire within one hour. Make sure that you copy the exported logs before the expiration time if you intend to keep your logs.

### Export logs by using the API { #use-quay-export-logs-api }

To export detailed Project Quay logs for a user, organization, or repository, you can call the export logs API endpoints and deliver the results to a callback URL or email address.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

1. Use the `POST /api/v1/user/exportlogs` endpoint to export logs for the current user:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -H "Accept: application/json" \
      -d '{
            "starttime": "<MM/DD/YYYY>",
            "endtime": "<MM/DD/YYYY>",
            "callback_email": "your.email@example.com"
          }' \
      "http://<quay-server.example.com>/api/v1/user/exportlogs"
    ```

    ```terminal title="Example output"
    {"export_id": "6a0b9ea9-444c-4a19-9db8-113201c38cd4"}
    ```

2. Use the `POST /api/v1/organization/{orgname}/exportlogs` endpoint to export logs for an organization:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -H "Accept: application/json" \
      -d '{
            "starttime": "<MM/DD/YYYY>",
            "endtime": "<MM/DD/YYYY>",
            "callback_email": "org.logs@example.com"
          }' \
      "http://<quay-server.example.com>/api/v1/organization/{orgname}/exportlogs"
    ```

3. Use the `POST /api/v1/repository/{repository}/exportlogs` endpoint to export logs for a repository:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      -H "Accept: application/json" \
      -d '{
            "starttime": "2024-01-01",
            "endtime": "2024-06-18",
            "callback_url": "http://your-callback-url.example.com"
          }' \
      "http://<quay-server.example.com>/api/v1/repository/{repository}/exportlogs"
    ```

## Clair security scans { #security-scanning }

Clair security scans report vulnerabilities in container images stored in Project Quay. You can review scan results in the UI to identify CVEs and available remediation options.

Clair is automatically deployed on Quay.io and Operator-based deployments. For standalone Quay deployments, you must manually configure Clair.

!!! note

    Image scanning only lists vulnerabilities found by Clair security scanner. What users do about the vulnerabilities are uncovered is up to said user.

**Procedure**

1. Navigate to a repository and click **Tags** in the navigation pane. This page shows the results of the security scan.
2. To reveal more information about multi-architecture images, click **See Child Manifests** to see the list of manifests in extended view.
3. Click a relevant link under **See Child Manifests**, for example, **1 Unknown** to be redirected to the **Security Scanner** page.
4. The **Security Scanner** page provides information for the tag, such as which CVEs the image is susceptible to, and what remediation options you might have available.

**Additional resources**

- [Clair on Project Quay](https://access.redhat.com/documentation/en-us/red_hat_quay/3/html/vulnerability_reporting_with_clair_on_red_hat_quay/testing-clair-with-quay)

### View Clair security scans by using the UI { #security-scanning-ui }

To review the results of a Clair security scan, you can open the **Security Scanner** page for a tag in the Project Quay UI. You can inspect detected CVEs and check available remediation options.

**Prerequisites**

- For standalone Project Quay deployments, you have deployed Clair. For more information, see "Setting up Clair on standalone Project Quay deployments"

**Procedure**

1. Navigate to a repository and click **Tags** in the navigation pane. This page shows the results of the security scan.

2. To reveal more information about multi-architecture images, click **See Child Manifests** to see the list of manifests in extended view.

3. Click a relevant link under **See Child Manifests**, for example, **1 Unknown** to be redirected to the **Security Scanner** page.

4. The **Security Scanner** page provides information for the tag, such as which CVEs the image is susceptible to, and what remediation options you might have available.

    !!! note

        Image scanning only lists vulnerabilities found by Clair security scanner. What users do about the vulnerabilities are uncovered is up to said user.

### View Clair security scans by using the API { #security-scanning-api }

To view Clair security scan results for a repository manifest in Project Quay, you can call the manifest security API endpoint with an OAuth access token.

**Prerequisites**

- You have created an OAuth access token.

**Procedure**

- Use the `GET /api/v1/repository/{repository}/manifest/{manifestref}/security` endpoint to retrieve security information about a specific manifest in a repository. For example:

    ```terminal
    $ curl -X GET \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Accept: application/json" \
      "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/manifest/<manifest_digest>/security?vulnerabilities=<true_or_false>"
    ```

    ```terminal title="Example output"
    {"status": "queued", "data": null}
    ```

**Additional resources**

- [`GET /api/v1/repository/{repository}/manifest/{manifestref}/security`](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/red_hat_quay_api_reference/index#getrepomanifestsecurity)

## Notifications overview { #repository-notifications }

Notifications in Project Quay alert you about repository events such as pushes, builds, and image expiry. You can configure delivery methods for users, teams, or organizations.

Notification entries appear on the repository **Events and Notifications** page and in the global **Notifications** panel. Delivery methods include email, webhook `POST`, Flowdock, HipChat, and Slack.

### Notification actions { #notification-actions }

Notification actions in Project Quay define how event alerts are delivered.

Notifications are added to the **Events and Notifications** section of the **Repository Settings** page. They are also added to the **Notifications** window, which can be found by clicking the *bell* icon in the navigation pane of Quay. Notifications can be setup to be sent to a *User*, *Team*, or the entire *organization*.

You can send notices by email, webhook, Flowdock, HipChat, or Slack.

#### *E-mail notifications* { #e-mail }

E-mails are sent to specified addresses that describe the specified event. E-mail addresses must be verified on a *per-repository* basis.

#### *Webhook POST notifications* { #webhook-post }

An HTTP `POST` call is made to the specified URL with the event’s data. For more information about event data, see "Repository events description".

When the URL is HTTPS, the call has an SSL client certificate set from Quay. Responses with the status code in the `2xx` range are considered successful. Responses with any other status code are considered failures and result in a retry of the webhook notification.

#### *Flowdock notifications* { #flowdock-notification }

Posts a message to Flowdock.

#### *Hipchat notifications* { #hipchat-notification }

Posts a message to HipChat.

#### *Slack notifications* { #slack-notification }

Posts a message to Slack.

### Create notifications by using the UI { #creating-notifications }

To alert users to repository events such as pushes or build failures, you can create a notification from the **Settings** page in the Project Quay v2 UI. You select an event trigger and a delivery method, such as email or Slack.

**Prerequisites**

- You have created a repository.
- You have administrative privileges for the repository.

**Procedure**

1. Navigate to a repository.

2. In the navigation pane, click **Settings**.

3. In the **Events and Notifications** category, click **Create Notification** to add a new notification for a repository event. The **Create notification** popup box appears.

4. On the **Create repository** popup box, click the **When this event occurs** box to select an event. You can select a notification for the following types of events:

    - Push to Repository
    - Image build failed
    - Image build queued
    - Image build started
    - Image build success
    - Image build cancelled
    - Image expiry trigger

5. After you have selected the event type, select the notification method. The following  methods are supported:

    - Quay Notification

    - E-mail Notification

    - Webhook POST

    - Flowdock Team Notification

    - HipChat Room Notification

    - Slack Notification

        Depending on the method that you choose, you must include additional information. For example, if you select **E-mail**, you are required to include an e-mail address and an optional notification title.

6. After selecting an event and notification method, click **Create Notification**.

#### Create an image expiration notification { #creating-image-expiration-notification }

To create an image expiration notification in Project Quay, you can use the v2 UI or the API. You set how many days before expiry to send the alert.

Triggers can work in conjunction with the auto-pruning feature. You can also create this notification by using the `createRepoNotification` API endpoint.

**Prerequisites**

- `FEATURE_GARBAGE_COLLECTION: true` is set in your `config.yaml` file.
- Optional. `FEATURE_AUTO_PRUNE: true` is set in your `config.yaml` file.

**Procedure**

1. On the Project Quay v2 UI, click **Repositories**.

2. Select the name of a repository.

3. Click **Settings** → **Events and notifications**.

4. Click **Create notification**. The **Create notification** popup box appears.

5. Click the **Select event…​** box, then click **Image expiry trigger**.

6. In the **When the image is due to expiry in days** box, enter the number of days before the image’s expiration when you want to receive an alert. For example, use `1` for 1 day.

7. In the **Select method…​** box, click one of the following:

    - E-mail
    - Webhook POST
    - Flowdock Team Notification
    - HipChat Room Notification
    - Slack Notification

8. Depending on which method you chose, include the necessary data. For example, if you chose **Webhook POST**, include the `Webhook URL`.

9. Optional. Provide a **POST JSON body template**.

10. Optional. Provide a **Title** for your notification.

11. Click **Submit**. You are returned to the **Events and notifications** page, and the notification now appears.

12. Optional. You can set the `NOTIFICATION_TASK_RUN_MINIMUM_INTERVAL_MINUTES` variable in your config.yaml file. with this field set, if there are any expiring images notifications will be sent automatically. By default, this is set to `300`, or 5 hours, however it can be adjusted as warranted.

    ```yaml
    NOTIFICATION_TASK_RUN_MINIMUM_INTERVAL_MINUTES: 300
    ```

    where:

    `NOTIFICATION_TASK_RUN_MINIMUM_INTERVAL_MINUTES`
    :   Specifies that by default, this field is set to `300`, or 5 hours.

**Verification**

1. Click the menu kebab → **Test Notification**. The following message is returned:

    ```text
    Test Notification Queued
    A test version of this notification has been queued and should appear shortly
    ```

2. Depending on which method you chose, check your e-mail, webhook address, Slack channel, and so on. The information sent should look similar to the following example:

    ```json
    {
      "repository": "sample_org/busybox",
      "namespace": "sample_org",
      "name": "busybox",
      "docker_url": "quay-server.example.com/sample_org/busybox",
      "homepage": "http://quay-server.example.com/repository/sample_org/busybox",
      "tags": [
        "latest",
        "v1"
      ],
      "expiring_in": "1 days"
    }
    ```

### Create notifications by using the API { #managing-notifications-api }

To create, test, reset, or delete repository notifications in Project Quay, you can use the repository notification API endpoints.

**Prerequisites**

- You have created a repository.
- You have administrative privileges for the repository.
- You have created an OAuth access token.

**Procedure**

1. Enter the following `POST /api/v1/repository/{repository}/notification` command to create a notification on your repository:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      -H "Content-Type: application/json" \
      --data '{
        "event": "<event>",
        "method": "<method>",
        "config": {
          "<config_key>": "<config_value>"
        },
        "eventConfig": {
          "<eventConfig_key>": "<eventConfig_value>"
        }
      }' \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification/
    ```

    This command does not return output in the CLI. Instead, you can enter the following `GET /api/v1/repository/{repository}/notification/{uuid}` command to obtain information about the repository notification:

    ```terminal
    {"uuid": "240662ea-597b-499d-98bb-2b57e73408d6", "title": null, "event": "repo_push", "method": "quay_notification", "config": {"target": {"name": "quayadmin", "kind": "user", "is_robot": false, "avatar": {"name": "quayadmin", "hash": "b28d563a6dc76b4431fc7b0524bbff6b810387dac86d9303874871839859c7cc", "color": "#17becf", "kind": "user"}}}, "event_config": {}, "number_of_failures": 0}
    ```

2. You can test your repository notification by entering the following `POST /api/v1/repository/{repository}/notification/{uuid}/test` command:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/notification/<uuid>/test
    ```

    ```terminal title="Example output"
    {}
    ```

3. You can reset repository notification failures to 0 by entering the following `POST /api/v1/repository/{repository}/notification/{uuid}` command:

    ```terminal
    $ curl -X POST \
      -H "Authorization: Bearer <bearer_token>" \
      https://<quay-server.example.com>/api/v1/repository/<repository>/notification/<uuid>
    ```

4. Enter the following `DELETE /api/v1/repository/{repository}/notification/{uuid}` command to delete a repository notification:

    ```terminal
    $ curl -X DELETE \
      -H "Authorization: Bearer <bearer_token>" \
      https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification/<uuid>
    ```

    This command does not return output in the CLI. Instead, you can enter the following `GET /api/v1/repository/{repository}/notification/` command to retrieve a list of all notifications:

    ```terminal
    $ curl -X GET  -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification
    ```

    ```terminal title="Example output"
    {"notifications": []}
    ```

### Create quota notifications by using the API { #creating-quota-notifications-api }

To create quota warning or error notifications for organization and user namespaces in Project Quay, you can use the API. Warning limits trigger `quota_warning` events and reject limits trigger `quota_error` events.

Warning-type quota limits trigger `quota_warning` notifications. Reject-type quota limits trigger `quota_error` notifications. For organization email notifications, `"config": {}` is valid because recipients are resolved server-side (organization contact email, or organization administrators if unset). User email notifications are sent to the user account email address.

Project Quay throttles repeated alerts for the same namespace and threshold by using `QUOTA_NOTIFICATION_COOLDOWN_SECONDS` (default: 86400 / 24 hours). If usage drops below a threshold and later crosses it again, the notification can re-fire. Deleting a quota also removes associated `quota_warning` and `quota_error` notification rules for that namespace.

**Prerequisites**

- You have created an OAuth access token.
- `FEATURE_QUOTA_MANAGEMENT` is enabled in your Project Quay configuration.
- `FEATURE_QUOTA_NOTIFICATIONS` is enabled in your Project Quay configuration.
- Optional: You have established quota limits for your organization or user namespace. You can create notification rules before setting quota limits. Notifications trigger automatically after quotas are configured and thresholds are crossed.
- You have administrative privileges for the namespace.

**Procedure**

1. To create an organization quota notification, enter a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Content-Type: application/json" \
    --data '{
        "event": "quota_warning",
        "method": "email",
        "config": {},
        "eventConfig": {}
    }' \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
    ```

    ```json title="Example output"
    {
    "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "title": null,
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "event_config": {},
    "number_of_failures": 0
    }
    ```

2. Optional: You can create a quota error notification by changing the event type. To complete this task, run a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Content-Type: application/json" \
    --data '{
        "event": "quota_error",
        "method": "slack",
        "config": {
        "url": "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
        },
        "eventConfig": {}
    }' \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
    ```

3. To create a user namespace quota notification, enter a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Content-Type: application/json" \
    --data '{
        "event": "quota_warning",
        "method": "email",
        "config": {},
        "eventConfig": {}
    }' \
    https://<quay-server.example.com>/api/v1/user/namespacenotifications
    ```

**Additional resources**

- [Creating an OAuth access token](https://access.redhat.com/documentation/en-us/red_hat_quay/3/html-single/red_hat_quay_api_reference/index#creating-oauth-access-token)

### Configure email routing with organization contact email { #configuring-email-routing-contact-email }

To route quota notification emails to a shared organization contact address in Project Quay, you can set the organization contact email with the API. You can list and test notifications for organizations and user namespaces.

**Procedure**

1. Set the organization contact email by entering a command similar to the following example:

    ```terminal
    $ curl -X PUT \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Content-Type: application/json" \
    --data '{
        "email": "ops-team@example.com"
    }' \
    https://<quay-server.example.com>/api/v1/organization/<orgname>
    ```

    !!! note

        Setting the organization contact email requires organization administrator permissions (`org:admin` scope). If a contact email is not set, quota notifications default to sending to organization administrator email addresses.

2. List all notifications for an organization by entering a command similar to the following example:

    ```terminal
    $ curl -X GET \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Accept: application/json" \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
    ```

    ```json title="Example output"
    {
    "notifications": [
        {
        "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
        "title": null,
        "event": "quota_warning",
        "method": "email",
        "config": {},
        "event_config": {},
        "number_of_failures": 0
        }
    ]
    }
    ```

3. List all notifications for your user namespace by entering a command similar to the following example:

    ```terminal
    $ curl -X GET \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Accept: application/json" \
    https://<quay-server.example.com>/api/v1/user/namespacenotifications
    ```

4. To test a notification, enter a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>/test
    ```

    ```terminal title="Example output"
    {}
    ```

    !!! note

        For **email** notifications, if an organization contact email is set, the test notification is routed to that address. Otherwise, email notifications default to organization administrators. For Slack, webhook, and other methods, routing follows the notification `config`.

### Reset notification failures { #resetting-quota-notifications }

You can resume delivery on a notification channel that has been automatically suspended because of repeated endpoint failures. To do this, reset the failure counter to zero after resolving the underlying connectivity issue.

**Procedure**

1. To reset an organization notification failure count to `0`, enter a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>
    ```

    A successful request returns HTTP `204` with an empty body.

2. To reset a user namespace notification failure count to `0`, enter a command similar to the following example:

    ```terminal
    $ curl -X POST \
    -H "Authorization: Bearer <bearer_token>" \
    https://<quay-server.example.com>/api/v1/user/namespacenotifications/<uuid>
    ```

    A successful request returns HTTP `204` with an empty body.

### Delete quota notifications { #deleting-quota-notifications }

To stop tracking storage thresholds or remove an inactive alerting endpoint in Project Quay, you can delete quota notifications from organization or user namespaces.

!!! note

    Deleting a namespace quota also automatically deletes associated `quota_warning` and `quota_error` notification rules for that namespace. After you recreate a quota, you must create new notification rules.

**Procedure**

1. Delete an organization notification by entering a command similar to the following example:

    ```terminal
    $ curl -X DELETE \
    -H "Authorization: Bearer <bearer_token>" \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>
    ```

2. Delete a user notification by entering a command similar to the following example:

    ```terminal
    $ curl -X DELETE \
    -H "Authorization: Bearer <bearer_token>" \
    https://<quay-server.example.com>/api/v1/user/namespacenotifications/<uuid>
    ```

**Verification**

1. Verify that the notification was deleted. List notifications with the following command:

    ```terminal
    $ curl -X GET \
    -H "Authorization: Bearer <bearer_token>" \
    -H "Accept: application/json" \
    https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
    ```

    ```terminal title="Example output"
    {"notifications": []}
    ```

### Repository events description { #repository-events }

Repository events in Project Quay describe the triggers that can generate notifications. You can use these event types when you configure alerts.

#### Repository Push { #repository-push }

A successful push of one or more images was made to the repository:

```
{
  "name": "repository",
  "repository": "dgangaia/test",
  "namespace": "dgangaia",
  "docker_url": "quay.io/dgangaia/test",
  "homepage": "https://quay.io/repository/dgangaia/repository",
  "updated_tags": [
    "latest"
  ]
}
```

#### Dockerfile Build Queued { #dockerfile-build-queued }

The following example is a response from a Dockerfile Build that has been queued into the Build system.

!!! note

    Responses can differ based on the use of optional attributes.

```
{
  "build_id": "296ec063-5f86-4706-a469-f0a400bf9df2",
  "trigger_kind": "github",                                                       //Optional
  "name": "test",
  "repository": "dgangaia/test",
  "namespace": "dgangaia",
  "docker_url": "quay.io/dgangaia/test",
  "trigger_id": "38b6e180-9521-4ff7-9844-acf371340b9e",                           //Optional
  "docker_tags": [
    "master",
    "latest"
  ],
  "repo": "test",
  "trigger_metadata": {
    "default_branch": "master",
    "commit": "b7f7d2b948aacbe844ee465122a85a9368b2b735",
    "ref": "refs/heads/master",
    "git_url": "git@github.com:dgangaia/test.git",
    "commit_info": {                                                             //Optional
      "url": "https://github.com/dgangaia/test/commit/b7f7d2b948aacbe844ee465122a85a9368b2b735",
      "date": "2019-03-06T12:48:24+11:00",
      "message": "adding 5",
      "author": {                                                                //Optional
        "username": "dgangaia",
        "url": "https://github.com/dgangaia",                                    //Optional
        "avatar_url": "https://avatars1.githubusercontent.com/u/43594254?v=4"    //Optional
      },
      "committer": {
        "username": "web-flow",
        "url": "https://github.com/web-flow",
        "avatar_url": "https://avatars3.githubusercontent.com/u/19864447?v=4"
      }
    }
  },
  "is_manual": false,
  "manual_user": null,
  "homepage": "https://quay.io/repository/dgangaia/test/build/296ec063-5f86-4706-a469-f0a400bf9df2"
}
```

#### Dockerfile Build started { #dockerfile-build-started }

The following example is a response from a Dockerfile Build that has been queued into the Build system.

!!! note

    Responses can differ based on the use of optional attributes.

```
{
  "build_id": "a8cc247a-a662-4fee-8dcb-7d7e822b71ba",
  "trigger_kind": "github",                                                     //Optional
  "name": "test",
  "repository": "dgangaia/test",
  "namespace": "dgangaia",
  "docker_url": "quay.io/dgangaia/test",
  "trigger_id": "38b6e180-9521-4ff7-9844-acf371340b9e",                         //Optional
  "docker_tags": [
    "master",
    "latest"
  ],
  "build_name": "50bc599",
  "trigger_metadata": {                                                         //Optional
    "commit": "50bc5996d4587fd4b2d8edc4af652d4cec293c42",
    "ref": "refs/heads/master",
    "default_branch": "master",
    "git_url": "git@github.com:dgangaia/test.git",
    "commit_info": {                                                            //Optional
      "url": "https://github.com/dgangaia/test/commit/50bc5996d4587fd4b2d8edc4af652d4cec293c42",
      "date": "2019-03-06T14:10:14+11:00",
      "message": "test build",
      "committer": {                                                            //Optional
        "username": "web-flow",
        "url": "https://github.com/web-flow",                                   //Optional
        "avatar_url": "https://avatars3.githubusercontent.com/u/19864447?v=4"   //Optional
      },
      "author": {                                                               //Optional
        "username": "dgangaia",
        "url": "https://github.com/dgangaia",                                   //Optional
        "avatar_url": "https://avatars1.githubusercontent.com/u/43594254?v=4"   //Optional
      }
    }
  },
  "homepage": "https://quay.io/repository/dgangaia/test/build/a8cc247a-a662-4fee-8dcb-7d7e822b71ba"
}
```

#### Dockerfile Build successfully completed { #dockerfile-build-successfully-completed }

The following example is a response from a Dockerfile Build that has been successfully completed by the Build system.

!!! note

    This event occurs simultaneously with a *Repository Push* event for the built image or images.

```
{
  "build_id": "296ec063-5f86-4706-a469-f0a400bf9df2",
  "trigger_kind": "github",                                                       //Optional
  "name": "test",
  "repository": "dgangaia/test",
  "namespace": "dgangaia",
  "docker_url": "quay.io/dgangaia/test",
  "trigger_id": "38b6e180-9521-4ff7-9844-acf371340b9e",                           //Optional
  "docker_tags": [
    "master",
    "latest"
  ],
  "build_name": "b7f7d2b",
  "image_id": "sha256:0339f178f26ae24930e9ad32751d6839015109eabdf1c25b3b0f2abf8934f6cb",
  "trigger_metadata": {
    "commit": "b7f7d2b948aacbe844ee465122a85a9368b2b735",
    "ref": "refs/heads/master",
    "default_branch": "master",
    "git_url": "git@github.com:dgangaia/test.git",
    "commit_info": {                                                              //Optional
      "url": "https://github.com/dgangaia/test/commit/b7f7d2b948aacbe844ee465122a85a9368b2b735",
      "date": "2019-03-06T12:48:24+11:00",
      "message": "adding 5",
      "committer": {                                                              //Optional
        "username": "web-flow",
        "url": "https://github.com/web-flow",                                     //Optional
        "avatar_url": "https://avatars3.githubusercontent.com/u/19864447?v=4"                                                        //Optional
      },
      "author": {                                                                 //Optional
        "username": "dgangaia",
        "url": "https://github.com/dgangaia",                                     //Optional
        "avatar_url": "https://avatars1.githubusercontent.com/u/43594254?v=4"     //Optional
      }
    }
  },
  "homepage": "https://quay.io/repository/dgangaia/test/build/296ec063-5f86-4706-a469-f0a400bf9df2",
  "manifest_digests": [
    "quay.io/dgangaia/test@sha256:2a7af5265344cc3704d5d47c4604b1efcbd227a7a6a6ff73d6e4e08a27fd7d99",
    "quay.io/dgangaia/test@sha256:569e7db1a867069835e8e97d50c96eccafde65f08ea3e0d5debaf16e2545d9d1"
  ]
}
```

#### Dockerfile Build failed { #dockerfile-build-failed }

The following example is a response from a Dockerfile Build that has failed.

```
{
  "build_id": "5346a21d-3434-4764-85be-5be1296f293c",
  "trigger_kind": "github",                                                       //Optional
  "name": "test",
  "repository": "dgangaia/test",
  "docker_url": "quay.io/dgangaia/test",
  "error_message": "Could not find or parse Dockerfile: unknown instruction: GIT",
  "namespace": "dgangaia",
  "trigger_id": "38b6e180-9521-4ff7-9844-acf371340b9e",                           //Optional
  "docker_tags": [
    "master",
    "latest"
  ],
  "build_name": "6ae9a86",
  "trigger_metadata": {                                                           //Optional
    "commit": "6ae9a86930fc73dd07b02e4c5bf63ee60be180ad",
    "ref": "refs/heads/master",
    "default_branch": "master",
    "git_url": "git@github.com:dgangaia/test.git",
    "commit_info": {                                                              //Optional
      "url": "https://github.com/dgangaia/test/commit/6ae9a86930fc73dd07b02e4c5bf63ee60be180ad",
      "date": "2019-03-06T14:18:16+11:00",
      "message": "failed build test",
      "committer": {                                                              //Optional
        "username": "web-flow",
        "url": "https://github.com/web-flow",                                     //Optional
        "avatar_url": "https://avatars3.githubusercontent.com/u/19864447?v=4"     //Optional
      },
      "author": {                                                                 //Optional
        "username": "dgangaia",
        "url": "https://github.com/dgangaia",                                     //Optional
        "avatar_url": "https://avatars1.githubusercontent.com/u/43594254?v=4"     //Optional
      }
    }
  },
  "homepage": "https://quay.io/repository/dgangaia/test/build/5346a21d-3434-4764-85be-5be1296f293c"
}
```

#### Dockerfile Build cancelled { #dockerfile-build-cancelled }

The following example is a response from a Dockerfile Build that has been cancelled.

```
{
  "build_id": "cbd534c5-f1c0-4816-b4e3-55446b851e70",
  "trigger_kind": "github",
  "name": "test",
  "repository": "dgangaia/test",
  "namespace": "dgangaia",
  "docker_url": "quay.io/dgangaia/test",
  "trigger_id": "38b6e180-9521-4ff7-9844-acf371340b9e",
  "docker_tags": [
    "master",
    "latest"
  ],
  "build_name": "cbce83c",
  "trigger_metadata": {
    "commit": "cbce83c04bfb59734fc42a83aab738704ba7ec41",
    "ref": "refs/heads/master",
    "default_branch": "master",
    "git_url": "git@github.com:dgangaia/test.git",
    "commit_info": {
      "url": "https://github.com/dgangaia/test/commit/cbce83c04bfb59734fc42a83aab738704ba7ec41",
      "date": "2019-03-06T14:27:53+11:00",
      "message": "testing cancel build",
      "committer": {
        "username": "web-flow",
        "url": "https://github.com/web-flow",
        "avatar_url": "https://avatars3.githubusercontent.com/u/19864447?v=4"
      },
      "author": {
        "username": "dgangaia",
        "url": "https://github.com/dgangaia",
        "avatar_url": "https://avatars1.githubusercontent.com/u/43594254?v=4"
      }
    }
  },
  "homepage": "https://quay.io/repository/dgangaia/test/build/cbd534c5-f1c0-4816-b4e3-55446b851e70"
}
```

#### Vulnerability detected { #vulnerability-detected }

The following example is a response from a Dockerfile Build has detected a vulnerability in the repository.

```
{
  "repository": "dgangaia/repository",
  "namespace": "dgangaia",
  "name": "repository",
  "docker_url": "quay.io/dgangaia/repository",
  "homepage": "https://quay.io/repository/dgangaia/repository",

  "tags": ["latest", "othertag"],

  "vulnerability": {
    "id": "CVE-1234-5678",
    "description": "This is a bad vulnerability",
    "link": "http://url/to/vuln/info",
    "priority": "Critical",
    "has_fix": true
  }
}
```

## Project Quay quota management and enforcement overview { #red-hat-quay-quota-management-and-enforcement }

With Project Quay quota management, superusers can track storage consumption and set soft or hard limits for organizations, repositories, or the entire registry.

Project Quay superusers can manage capacity limits in the following ways:

- **Quota reporting:** An administrator can track the storage consumption of all organizations. Users can track the storage consumption of their assigned organization.
- **Quota management:** An administrator can define soft and hard checks for Project Quay users. Soft checks tell users if the storage consumption of an organization reaches their configured threshold. Hard checks prevent users from pushing to the registry when storage consumption reaches the configured limit.

These features help service owners of a Project Quay registry define service level agreements and support a healthy resource budget.

### Quota management architecture { #quota-management-arch }

Project Quay quota management sums blob sizes at the repository and namespace level without double-counting shared blobs. You can enforce storage limits and reject pushes when quotas are exceeded.

!!! warning

    Because manifest list totals are counted toward the repository total, the total quota consumed when upgrading from a previous version of Project Quay might be reportedly differently in Project Quay 3.9. In some cases, the new total might go over a repository’s previously-set limit. Project Quay administrators might have to adjust the allotted quota of a repository to account for these changes.

The quota management feature works by calculating the size of existing repositories and namespace with a backfill worker, and then adding or subtracting from the total for every image that is pushed or garbage collected afterwords. Additionally, the subtraction from the total happens when the manifest is garbage collected.

!!! note

    Because subtraction occurs from the total when the manifest is garbage collected, there is a delay in the size calculation until it is able to be garbage collected.

The following database tables hold the quota repository size, quota namespace size, and quota registry size, in bytes, of a Project Quay repository within an organization:

- `QuotaRepositorySize`
- `QuotaNameSpaceSize`
- `QuotaRegistrySize`

The organization size is calculated by the backfill worker to ensure that it is not duplicated. When an image push is initialized, the user’s organization storage is validated to check if it is beyond the configured quota limits. If an image push exceeds defined quota limitations, a soft or hard check occurs:

- For a soft check, users are notified.
- For a hard check, the push is stopped.

If storage consumption is within configured quota limits, the push is allowed to proceed.

Image manifest deletion follows a similar flow, whereby the links between associated image tags and the manifest are deleted. Additionally, after the image manifest is deleted, the repository size is recalculated and updated in the `QuotaRepositorySize`, `QuotaNameSpaceSize`, and `QuotaRegistrySize` tables.

**Additional resources**

- [Project Quay garbage collection](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#garbage-collection)

### Quota management limitations { #quota-management-limitations }

Quota management in Project Quay has limits related to push-time calculation and database-backed maximum sizes. Review these constraints before you set organization quotas.

One limitation of the quota management feature is that calculating resource consumption on the push of an artifact results in the calculation becoming part of the push’s critical path. Without this, usage data might drift.

The maximum storage quota size depends on the selected database:

**Maximum storage quota by database**

<table>
<thead>
<tr>
  <th>Database</th>
  <th>Maximum quota size</th>
</tr>
</thead>
<tbody>
<tr>
  <td>Postgres</td>
  <td>8388608 TB</td>
</tr>
<tr>
  <td>MySQL</td>
  <td>8388608 TB</td>
</tr>
<tr>
  <td>SQL Server</td>
  <td>16777216 TB</td>
</tr>
</tbody>
</table>


### Quota management configuration fields { #config-fields-quota-management }

The following configuration fields enable and customize quota management functionality in Project Quay. Quota management helps administrators enforce storage usage policies at the organization level by allowing them to set usage limits, calculate blob sizes, and control tag deletion behavior.

**Quota management configuration**

<table>
<thead>
<tr>
  <th>Field</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>FEATURE_QUOTA_MANAGEMENT</strong></td>
  <td>Boolean</td>
  <td>Enables configuration, caching, and validation for quota management feature.<br><br><strong>Default:</strong> <code>false</code></td>
</tr>
<tr>
  <td><strong>FEATURE_QUOTA_NOTIFICATIONS</strong></td>
  <td>Boolean</td>
  <td>Enables external notification channels, such as email, for quota threshold alerts. When enabled, namespace owners receive proactive notifications when storage consumption crosses configured warning or critical thresholds.<br><br><strong>Default:</strong> <code>false</code></td>
</tr>
<tr>
  <td><strong>FEATURE_MAILING</strong></td>
  <td>Boolean</td>
  <td>Enables email delivery features across Project Quay. Must be <code>true</code> with SMTP server settings configured for email quota notifications to be delivered to contact email addresses or administrators.<br><br><strong>Default:</strong> <code>true</code></td>
</tr>
<tr>
  <td><strong>QUOTA_NOTIFICATION_COOLDOWN_SECONDS</strong></td>
  <td>Integer</td>
  <td>Cooldown period in seconds before re-sending a quota notification for the same threshold (default: 86400 / 24 hours). The system prevents repeated notifications for the same namespace and threshold combination within this window. If storage usage drops below a threshold and later crosses the threshold again, the notification state is cleared and the notification will re-fire upon the new crossing. Notification claims (<code>claim_notification()</code>) are handled atomically in the backend to prevent notification storms caused by concurrent image pushes.<br><br><strong>Default:</strong> <code>86400</code></td>
</tr>
<tr>
  <td><strong>QUOTA_NOTIFICATION_WORKER_POLL_PERIOD</strong></td>
  <td>Integer</td>
  <td>How often, in seconds, the quota notification background worker polls for threshold crossings that occur between image pushes—for example, when an administrator lowers a quota limit. Default: <code>300</code> (5 minutes).<br><br><strong>Default:</strong> <code>300</code></td>
</tr>
<tr>
  <td><strong>DEFAULT_SYSTEM_REJECT_QUOTA_BYTES</strong></td>
  <td>Integer</td>
  <td>Enables system default quota reject byte allowance for all organizations.<br><br>By default, no limit is set.</td>
</tr>
<tr>
  <td><strong>QUOTA_BACKFILL</strong></td>
  <td>Boolean</td>
  <td>Enables the quota backfill worker to calculate the size of pre-existing blobs.<br><br><strong>Default</strong>: <code>true</code></td>
</tr>
<tr>
  <td><strong>QUOTA_TOTAL_DELAY_SECONDS</strong></td>
  <td>String</td>
  <td>The time delay for starting the quota backfill. Rolling deployments can cause incorrect totals. This field <strong>must</strong> be set to a time longer than it takes for the rolling deployment to complete.<br><br><strong>Default</strong>: <code>1800</code></td>
</tr>
<tr>
  <td><strong>PERMANENTLY_DELETE_TAGS</strong></td>
  <td>Boolean</td>
  <td>Enables functionality related to the removal of tags from the time machine window.<br><br><strong>Default</strong>: <code>false</code></td>
</tr>
<tr>
  <td><strong>RESET_CHILD_MANIFEST_EXPIRATION</strong></td>
  <td>Boolean</td>
  <td>Resets the expirations of temporary tags targeting the child manifests. With this feature set to <code>True</code>, child manifests are immediately garbage collected.<br><br><strong>Default</strong>: <code>false</code></td>
</tr>
</tbody>
</table>


```yaml title="Quota management example YAML"
# ...
FEATURE_QUOTA_MANAGEMENT: true
FEATURE_QUOTA_NOTIFICATIONS: true
DEFAULT_SYSTEM_REJECT_QUOTA_BYTES: 107374182400
QUOTA_BACKFILL: true
QUOTA_TOTAL_DELAY_SECONDS: 3600
QUOTA_NOTIFICATION_COOLDOWN_SECONDS: 86400
QUOTA_NOTIFICATION_WORKER_POLL_PERIOD: 300
PERMANENTLY_DELETE_TAGS: true
RESET_CHILD_MANIFEST_EXPIRATION: true
# ...
```

### Managing quota limits by using the API { #quota-establishment-api }

You can use the Project Quay API to check, create, change, or delete organization quota limits when an organization does not yet have a quota configured.

Before you begin, you must have generated an OAuth access token.

#### Set quota by using the API { #setting-quota-api }

To create, view, or update an organization storage quota in Project Quay, you can call the organization quota API endpoints with an OAuth access token.

**Procedure**

1. To set a quota for an organization, you can use the [`POST /api/v1/organization/{orgname}/quota`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#createorganizationquota) endpoint:

    ```terminal
    $ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota" \
         -H "Authorization: Bearer <access_token>" \
         -H "Content-Type: application/json" \
         -d '{
             "limit_bytes": 10737418240,
             "limits": "10 Gi"
         }'
    ```

    ```terminal title="Example output:"
    "Created"
    ```

2. Use the [`GET /api/v1/organization/{orgname}/quota`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#listorganizationquota) command to see if your organization already has an established quota:

    ```terminal
    $ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json'  https://<quay-server.example.com>/api/v1/organization/<organization_name>/quota  | jq
    ```

    ```terminal title="Example output:"
    [{"id": 1, "limit_bytes": 10737418240, "limit": "10.0 GiB", "default_config": false, "limits": [], "default_config_exists": false}]
    ```

3. You can use the [`PUT /api/v1/organization/{orgname}/quota/{quota_id}`](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index#changeorganizationquota) command to modify the existing quota limitation. For example:

    ```terminal
    $ curl -X PUT "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>" \
         -H "Authorization: Bearer <access_token>" \
         -H "Content-Type: application/json" \
         -d '{                                
             "limit_bytes": <limit_in_bytes>
         }' 
    ```

    ```json title="Example output:"
    {"id": 1, "limit_bytes": 21474836480, "limit": "20.0 GiB", "default_config": false, "limits": [], "default_config_exists": false}
    ```

#### View quota usage by using the API { #viewing-quota-usage-api }

To view organization and repository storage consumption in Project Quay, you can query the repository list and organization API endpoints.

**Procedure**

- To view storage consumed by repositories in an organization, send a `GET` request to the `/api/v1/repository` endpoint:

    ```terminal
    $ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json' 'https://<quay-server.example.com>/api/v1/repository?last_modified=true&namespace=<organization_name>&popularity=true&public=true'  | jq
    ```

    Example output:

    ```json
    {
      "repositories": [
        {
          "namespace": "testorg",
          "name": "ubuntu",
          "description": null,
          "is_public": false,
          "kind": "image",
          "state": "NORMAL",
          "quota_report": {
            "quota_bytes": 27959066,
            "configured_quota": 104857600
          },
          "last_modified": 1651225630,
          "popularity": 0,
          "is_starred": false
        }
      ]
    }
    ```

- To view the quota report for multiple repositories in the organization, send a `GET` request to the `/api/v1/repository` endpoint:

    ```terminal
    $ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json' 'https://<quay-server.example.com>/api/v1/repository?last_modified=true&namespace=<organization_name>&popularity=true&public=true'
    ```

    Example output:

    ```json
    {
      "repositories": [
        {
          "namespace": "testorg",
          "name": "ubuntu",
          "description": null,
          "is_public": false,
          "kind": "image",
          "state": "NORMAL",
          "quota_report": {
            "quota_bytes": 27959066,
            "configured_quota": 104857600
          },
          "last_modified": 1651225630,
          "popularity": 0,
          "is_starred": false
        },
        {
          "namespace": "testorg",
          "name": "nginx",
          "description": null,
          "is_public": false,
          "kind": "image",
          "state": "NORMAL",
          "quota_report": {
            "quota_bytes": 59231659,
            "configured_quota": 104857600
          },
          "last_modified": 1651229507,
          "popularity": 0,
          "is_starred": false
        }
      ]
    }
    ```

- To view quota information in the organization details, send a `GET` request to the `/api/v1/organization/<organization_name>` endpoint:

    ```terminal
    $ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json' 'https://<quay-server.example.com>/api/v1/organization/<organization_name>' | jq
    ```

    Example output:

    ```json
    {
      "name": "testorg",
      ...
      "quotas": [
        {
          "id": 1,
          "limit_bytes": 104857600,
          "limits": []
        }
      ],
      "quota_report": {
        "quota_bytes": 87190725,
        "configured_quota": 104857600
      }
    }
    ```

#### Set reject and warning limits by using the API { #setting-reject-warning-limits }

To configure reject and warning thresholds for an organization quota in Project Quay, you can post limit definitions to the organization quota limit API endpoint.

**Procedure**

1. To set a reject limit, send a `POST` request to the `/api/v1/organization/<organization_name>/quota/<quota_id>/limit` endpoint. For example:

    ```terminal
    $ curl -k -X POST -H "Authorization: Bearer <token>" -H 'Content-Type: application/json' -d '{"type":"Reject","threshold_percent":80}'  https://<quay-server.example.com>/api/v1/organization/<organization_name>/quota/1/limit
    ```

    - To set a warning limit, send a `POST` request to the same endpoint. For example:

        ```terminal
        $ curl -k -X POST -H "Authorization: Bearer <token>" -H 'Content-Type: application/json' -d '{"type":"Warning","threshold_percent":50}'  https://<quay-server.example.com>/api/v1/organization/<organization_name>/quota/1/limit
        ```

#### View reject and warning limits by using the API { #viewing-reject-warning-limits }

To view reject and warning thresholds configured for an organization quota in Project Quay, you can send a `GET` request to the organization quota API endpoint.

**Procedure**

- View the reject and warning limits by using the `/api/v1/organization/<organization_name>/quota` endpoint. For example:

    ```terminal
    $ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json'  https://<quay-server.example.com>/api/v1/organization/<organization_name>/quota | jq
    ```

    ```json title="Example output:"
    [
      {
        "id": 1,
        "limit_bytes": 104857600,
        "default_config": false,
        "limits": [
          {
            "id": 2,
            "type": "Warning",
            "limit_percent": 50
          },
          {
            "id": 1,
            "type": "Reject",
            "limit_percent": 80
          }
        ],
        "default_config_exists": false
      }
    ]
    ```

## Project Quay as a proxy cache for upstream registries { #quay-as-cache-proxy }

You can use Project Quay as a proxy cache for upstream registries to avoid pull-rate limits and speed up image pulls. Cached images update only when the upstream digest changes.

With Project Quay cache proxy, the following features are available:

- Specific organizations can be defined as a cache for upstream registries.

- Configuration of a Quay organization that acts as a cache for a specific upstream registry. This repository can be defined by using the Quay UI, and offers the following configurations:

    - Upstream registry credentials for private repositories or increased rate limiting.
    - Expiration timer to avoid surpassing cache organization size.

- Global on/off configurable via the configuration application.

- Caching of entire upstream registries or just a single namespace, for example, all of `docker.io` or just `docker.io/library`.

- Logging of all cache pulls.

- Cached images scannability by Clair.

- Caching of all layers when an image is pulled from a proxied repository, which helps ensure that Clair can scan all images and that images remain pullable even if the upstream registry becomes unavailable.

### Proxy cache architecture { #proxy-cache-architecture }

The Project Quay proxy cache architecture shows how image pulls are served from cache or fetched from an upstream registry. Cache behavior depends on whether the image exists, is stale, or differs from upstream.

The following image shows the expected design flow and architecture of the proxy cache feature.

![Proxy cache overview](../images/cache-proxy-overview.png)

When a user pulls an image, for example, `postgres:14`, from an upstream repository on Project Quay, the repository checks to see if an image is present. If the image does not exist, a fresh pull is initiated. After being pulled, the image layers are saved to cache and server to the user in parallel. The following image depicts an architectural overview of this scenario:

![Pulled image overview](../images/cache-proxy-pulled-image.png)

If the image in the cache exists, users can rely on Quay’s cache to stay up-to-date with the upstream source so that newer images from the cache are automatically pulled. This happens when tags of the original image have been overwritten in the upstream registry. The following image depicts an architectural overview of what happens when the upstream image and cached version of the image are different:

![Updating opposing layers overview](../images/updated-layers-in-cache.png)

If the upstream image and cached version are the same, no layers are pulled and the cached image is delivered to the user.

In some cases, users initiate pulls when the upstream registry is down. If this happens with the configured staleness period, the image stored in cache is delivered. If the pull happens after the configured staleness period, the error is propagated to the user. The following image depicts an architectural overview when a pull happens after the configured staleness period:

![Staleness pull overview](../images/cache-proxy-staleness-pull.png)

Quay administrators can leverage the configurable size limit of an organization to limit cache size so that backend storage consumption remains predictable. This is achieved by discarding images from the cache according to the frequency in which an image is used. The following image depicts an architectural overview of this scenario:

### Proxy cache limitations { #proxy-cache-limitations }

Proxy caching in Project Quay has size, property, and anonymous-user limitations. You can use these constraints to plan cache organization capacity and access.

The following limitations apply:

- Your proxy cache must have a size limit of greater than, or equal to, the image you want to cache. For example, if your proxy cache organization has a maximum size of 500 MB, and the image a user wants to pull is 700 MB, the image will be cached and will overflow beyond the configured limit.
- Cached images must have the same properties that images on a Quay repository must have.
- Anonymous users cannot pull images through a proxy cache if the image has not been previously cached. This operation requires the creation of a new repository within the proxy organization to store the cached image, and anonymous users do not have the necessary permissions to create repositories.

### Use Project Quay to proxy a remote registry { #red-hat-quay-proxy-cache-procedure }

To proxy a remote registry with Project Quay, you can configure an organization as a cache and pull images through it. You set the remote registry, optional credentials, and expiration on the UI.

**Prerequisites**

- `FEATURE_PROXY_CACHE` in your config.yaml is set to `True`.
- Assigned the **Member** team role. For more information about team roles, see [Scale access control with teams and roles](#teams-overview).

**Procedure**

1. On the Project Quay v2 UI, click the name of an organization, for example, **cache-org**.

2. In the navigation pane, click **Settings**.

3. In the **Remote Registry** box, enter the name of the remote registry to be cached, for example, `quay.io`, and click **Save**.

    !!! note

        By adding a namespace to the **Remote Registry**, for example, `quay.io/<namespace>`, users in your organization will only be able to proxy from that namespace.

4. Optional. In the Remote Registry username box, enter the username for authenticating into the remote registry specified in the previous step. If you leave this empty, Quay will attempt to pull content anonymously from the upstream registry.

5. Optional. In the Remote registry password box, enter the password for authenticating into the remote registry. If you leave this empty, Quay will attempt to pull content anonymously from the upstream registry.

6. Optional. Set a time in the **Expiration** field.

    !!! note

        - The default tag **Expiration** field for cached images in a proxy organization is set to 86400 seconds. In the proxy organization, the tag expiration is refreshed to the value set in the UI’s **Expiration** field every time the tag is pulled. This feature is different than Quay’s default [individual tag expiration](#setting-tag-expirations-v2-ui) feature. In a proxy organization, it is possible to override the individual tag feature. When this happens, the individual tag’s expiration is reset according to the **Expiration** field of the proxy organization.
        - Expired images will disappear after the allotted time, but are still stored in Project Quay. The time in which an image is completely deleted, or  collected, depends on the **Time Machine** setting of your organization. The default time for garbage collection is 14 days unless otherwise specified.

7. Optional. Check the **http** box if you want an unsecure protocol used. If not checked, https is used to request the remote registry.

8. Click **Save**.

**Verification**

1. On the CLI, pull a public image from the remote registry that was specified, for example, `quay.io`, acting as a proxy cache:

    ```
    $ podman pull <registry_url>/<organization_name>/<quayio_namespace>/<image_name>
    ```

    !!! warning

        If your organization is set up to pull from a single namespace in the remote registry, the remote registry namespace must be omitted from the URL. For example, `podman pull <registry_url>/<organization_name>/<image_name>`.

### Leveraging storage quota limits in proxy organizations { #proxy-cache-leveraging-storage-quota-limits }

When a proxied namespace has quota limits configured, Project Quay can auto-prune the least recently used image tags so that a new push that exceeds available storage is stored instead of being skipped.

!!! warning

    - As part of the auto-pruning feature, the tags that are marked for deletion are eventually garbage collected by the garbage collector (gc) worker process. As a result, the quota size restriction is not fully enforced during this period.
    - Currently, the namespace quota size computation does not take into account the size for manifest child. This is a known issue and will be fixed in a future version of Project Quay.

#### Test the storage quota limits feature in proxy organizations { #testing-storage-quota-limits-proxy-orgs }

Confirm that auto-pruning works in a proxy organization with storage quota limits by pulling images until the quota is exceeded and verifying that the least recently used tag is removed.

**Prerequisites**

- Your organization is configured to serve as a proxy organization. The following example proxies from quay.io.
- `FEATURE_PROXY_CACHE` is set to `True` in your `config.yaml` file.
- `FEATURE_QUOTA_MANAGEMENT` is set to `True` in your `config.yaml` file.
- Your organization is configured with a quota limit, for example, `150 MB`.

**Procedure**

1. Pull an image to your repository from your proxy organization, for example:

    ```
    $ podman pull quay-server.example.com/proxytest/projectquay/quay:3.7.9
    ```

2. Depending on the space left in your repository, you might need to pull additional images from your proxy organization, for example:

    ```
    $ podman pull quay-server.example.com/proxytest/projectquay/quay:3.6.2
    ```

3. In the Project Quay registry UI, click the name of your repository.

    - Click **Tags** in the navigation pane and ensure that `quay:3.7.9` and `quay:3.6.2` are tagged.

4. Pull the last image that will result in your repository exceeding the allotted quota, for example:

    ```
    $ podman pull quay-server.example.com/proxytest/projectquay/quay:3.5.1
    ```

5. Refresh the **Tags** page of your Project Quay registry. The first image that you pushed, for example, `quay:3.7.9` should have been auto-pruned. The **Tags** page should now show `quay:3.6.2` and `quay:3.5.1`.

## Open Container Initiative support { #oci-intro }

Project Quay supports Open Container Initiative image and distribution formats beyond Docker manifests. You can store Helm charts and other OCI media types in the registry.

In addition to container images, a variety of artifacts have emerged that support not just individual applications, but also the Kubernetes platform as a whole. These range from Open Policy Agent (OPA) policies for security and governance to Helm charts and Operators that aid in application deployment.

Quay is a private container registry that not only stores container images, but also supports an entire ecosystem of tooling to aid in the management of containers.

Quay strives to be as compatible as possible with the OCI 1.1 Image and Distribution specifications, and supports common media types like *Helm charts* (as long as they pushed with a version of Helm that supports OCI) and a variety of arbitrary media types within the manifest or layer components of container images.

Support for OCI media types differs from previous iterations of Quay, when the registry was more strict about accepted media types. Because Quay works with a wider array of media types, including those that were previously outside the scope of its support, it is now more versatile accommodating not only standard container image formats but also emerging or unconventional types.

In addition to its expanded support for novel media types, Quay ensures compatibility with Docker images, including V2_2 and V2_1 formats. This compatibility with Docker V2_2 and V2_1 images demonstrates commitment to providing a seamless experience for Docker users. Moreover, Quay continues to extend its support for Docker V1 pulls, catering to users who might still rely on this earlier version of Docker images.

Support for OCI artifacts are enabled by default. The following examples show you how to use some media types, which can be used as examples for using other OCI media types.

**Additional resources**

- [Docker image manifest V2, Schema 2](https://docs.docker.com/registry/spec/manifest-v2-2/)
- [OCI 1.1 Image and Distribution specifications](https://opencontainers.org/posts/blog/2024-03-13-image-and-distribution-1-1/)

### Helm and OCI prerequisites { #helm-oci-prereqs }

Before you use Helm charts with Project Quay, you can install a supported Helm client and trust registry certificates. OCI chart support requires a compatible Helm version.

Helm simplifies how applications are packaged and deployed. Helm uses a packaging format called *Charts* which contain the Kubernetes resources representing an application.

You can download the most recent version of Helm from the Helm releases page. After you have downloaded Helm, you must enable your system to trust SSL/TLS certificates used by Project Quay.

Communication between the Helm client and Project Quay is facilitated over HTTPS. As of Helm 3.5, support is only available for registries communicating over HTTPS with trusted certificates. In addition, the operating system must trust the certificates exposed by the registry. You must ensure that your operating system has been configured to trust the certificates used by Project Quay. Use the following procedure to enable your system to trust the custom certificates.

**Procedure**

1. Enter the following command to copy the `rootCA.pem` file to the `/etc/pki/ca-trust/source/anchors/` folder:

    ```terminal
    $ sudo cp rootCA.pem   /etc/pki/ca-trust/source/anchors/
    ```

2. Enter the following command to update the CA trust store:

    ```terminal
    $ sudo update-ca-trust extract
    ```

**Additional resources**

- [Helm releases](https://github.com/helm/helm/releases)

### Use Helm charts { #using-helm-charts }

To use Helm charts with Project Quay, you can push and pull OCI chart artifacts in the registry. You manage charts like other supported OCI media types.

Use the following example to download and push an etherpad chart from the Red Hat Community of Practice (CoP) repository.

**Prerequisites**

- You have logged into Quay.

**Procedure**

1. Add a chart repository by entering the following command:

    ```terminal
    $ helm repo add redhat-cop https://redhat-cop.github.io/helm-charts
    ```

2. Enter the following command to update the information of available charts locally from the chart repository:

    ```terminal
    $ helm repo update
    ```

3. Enter the following command to pull a chart from a repository:

    ```terminal
    $ helm pull redhat-cop/etherpad --version=0.0.4 --untar
    ```

4. Enter the following command to package the chart into a chart archive:

    ```terminal
    $ helm package ./etherpad
    ```

    ```terminal title="Example output:"
    Successfully packaged chart and saved it to: /home/user/linux-amd64/etherpad-0.0.4.tgz
    ```

5. Log in to Project Quay using `helm registry login`:

    ```terminal
    $ helm registry login quay370.apps.quayperf370.perfscale.devcluster.openshift.com
    ```

6. Push the chart to your repository using the `helm push` command:

    ```terminal
    $ helm push etherpad-0.0.4.tgz oci://quay370.apps.quayperf370.perfscale.devcluster.openshift.com
    ```

    ```terminal title="Example output:"
    Pushed: quay370.apps.quayperf370.perfscale.devcluster.openshift.com/etherpad:0.0.4
    Digest: sha256:a6667ff2a0e2bd7aa4813db9ac854b5124ff1c458d170b70c2d2375325f2451b
    ```

7. Ensure that the push worked by deleting the local copy, and then pulling the chart from the repository:

    ```terminal
    $ rm -rf etherpad-0.0.4.tgz
    ```

    ```terminal
    $ helm pull oci://quay370.apps.quayperf370.perfscale.devcluster.openshift.com/etherpad --version 0.0.4
    ```

    ```terminal title="Example output:"
    Pulled: quay370.apps.quayperf370.perfscale.devcluster.openshift.com/etherpad:0.0.4
    Digest: sha256:4f627399685880daf30cf77b6026dc129034d68c7676c7e07020b70cf7130902
    ```

### Annotation parsing { #annotation-parsing-oras }

Some OCI media types do not include labels for metadata such as expiration. You can use ORAS annotations with Project Quay to embed that metadata in artifacts.

Tools such as ORAS (OCI Registry as Storage) can now be used to embed information with artifact types to help ensure that images operate properly, for example, to expire.

The following procedure uses ORAS to add an expiration date to an OCI media artifact.

!!! warning

    If you pushed an image with `podman push`, and then add an annotation with `oras`, the MIME type is changed. Consequently, you will not be able to pull the same image with `podman pull` because Podman does not recognize that MIME type.

**Prerequisites**

- You have downloaded the `oras` CLI.
- You have pushed an OCI media artifact to your Project Quay repository.

**Procedure**

- By default, some OCI media types, like `application/vnd.oci.image.manifest.v1+json`, do not use certain labels, like expiration timestamps. You can use a CLI tool like ORAS (`oras`) to add annotations to OCI media types. For example:

    ```terminal
    $ oras push --annotation "quay.expires-after=2d" \
    --annotation "expiration = 2d" \
    quay.io/<organization_name>/<repository>/<image_name>:<tag>
    ```

    where:

    `--annotation "quay.expires-after=2d"`
    :   Specifies that the expiration time is set for 2 days, indicated by `2d`.

    `--annotation "expiration = 2d"`
    :   Specifies that the expiration label is added.

    ```terminal title="Example output"
    ✓ Exists    application/vnd.oci.empty.v1+json                                                                                   2/2  B 100.00%     0s
      └─ sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
    ✓ Uploaded  application/vnd.oci.image.manifest.v1+json                                                                      561/561  B 100.00%  511ms
      └─ sha256:9b4f2d43b62534423894d077f0ff0e9e496540ec8b52b568ea8b757fc9e7996b
    Pushed [registry] quay.io/stevsmit/testorg3/oci-image:v1
    ArtifactType: application/vnd.unknown.artifact.v1
    Digest: sha256:9b4f2d43b62534423894d077f0ff0e9e496540ec8b52b568ea8b757fc9e7996b
    ```

**Verification**

1. Pull the image with `oras`. For example:

    ```terminal
    $ oras pull quay.io/<organization_name>/<repository>/<image_name>:<tag>
    ```

2. Inspect the changes using `oras`. For example:

    ```terminal
    $ oras manifest fetch quay.io/<organization_name>/<repository>/<image_name>:<tag>
    ```

    ```terminal title="Example output"
    {"schemaVersion":2,"mediaType":"application/vnd.oci.image.manifest.v1+json","artifactType":"application/vnd.unknown.artifact.v1","config":{"mediaType":"application/vnd.oci.empty.v1+json","digest":"sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a","size":2,"data":"e30="},"layers":[{"mediaType":"application/vnd.oci.empty.v1+json","digest":"sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a","size":2,"data":"e30="}],"annotations":{"org.opencontainers.image.created":"2024-07-11T15:22:42Z","version ":" 8.11"}}
    ```

**Additional resources**

- [Installation](https://oras.land/docs/installation)

### Attach referrers to an image tag { #attaching-referrers-image-tag }

To attach referrers to an image tag in Project Quay, you can use the oras CLI with OCI distribution spec 1.1 referrers schemas.

This procedure shows you how to attach referrers to an image tag using different schemas supported by the OCI distribution spec 1.1 using the `oras` CLI. This is useful for attaching and managing additional metadata like referrers to container images.

**Prerequisites**

- You have downloaded the `oras` CLI.
- You have access to an OCI media artifact.

**Procedure**

1. Tag an OCI media artifact by entering the following command:

    ```terminal
    $ podman tag <myartifact_image> <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag>
    ```

2. Push the artifact to your Project Quay registry. For example:

    ```terminal
    $ podman push <myartifact_image> <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag>
    ```

3. Enter the following command to attach a manifest using the OCI 1.1  referrers `API` schema with `oras`:

    ```terminal
    $ oras attach --artifact-type <MIME_type> --distribution-spec v1.1-referrers-api <myartifact_image> \
    <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag> \
    <example_file>.txt
    ```

    ```terminal title="Example output"
    -spec v1.1-referrers-api quay.io/testorg3/myartifact-image:v1.0 hi.txt
    ✓ Exists    hi.txt                                                               3/3  B 100.00%     0s
      └─ sha256:98ea6e4f216f2fb4b69fff9b3a44842c38686ca685f3f55dc48c5d3fb1107be4
    ✓ Exists    application/vnd.oci.empty.v1+json                                    2/2  B 100.00%     0s
      └─ sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
    ✓ Uploaded  application/vnd.oci.image.manifest.v1+json                       723/723  B 100.00%  677ms
      └─ sha256:31c38e6adcc59a3cfbd2ef971792aaf124cbde8118e25133e9f9c9c4cd1d00c6
    Attached to [registry] quay.io/testorg3/myartifact-image@sha256:db440c57edfad40c682f9186ab1c1075707ce7a6fdda24a89cb8c10eaad424da
    Digest: sha256:31c38e6adcc59a3cfbd2ef971792aaf124cbde8118e25133e9f9c9c4cd1d00c6
    ```

4. Enter the following command to attach a manifest using the OCI 1.1 referrers `tag` schema:

    ```terminal
    $ oras attach --artifact-type <MIME_type> --distribution-spec v1.1-referrers-tag \
    <myartifact_image> <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag> \
    <example_file>.txt
    ```

    ```terminal title="Example output"
    ✓ Exists    hi.txt                                                             3/3  B 100.00%     0s
      └─ sha256:98ea6e4f216f2fb4b69fff9b3a44842c38686ca685f3f55dc48c5d3fb1107be4
    ✓ Exists    application/vnd.oci.empty.v1+json                                  2/2  B 100.00%     0s
      └─ sha256:44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
    ✓ Uploaded  application/vnd.oci.image.manifest.v1+json                     723/723  B 100.00%  465ms
      └─ sha256:2d4b54201c8b134711ab051389f5ba24c75c2e6b0f0ff157fce8ffdfe104f383
    Attached to [registry] quay.io/testorg3/myartifact-image@sha256:db440c57edfad40c682f9186ab1c1075707ce7a6fdda24a89cb8c10eaad424da
    Digest: sha256:2d4b54201c8b134711ab051389f5ba24c75c2e6b0f0ff157fce8ffdfe104f383
    ```

5. Enter the following command to discoverer referrers of the artifact using the `tag` schema:

    ```terminal
    $ oras discover --insecure --distribution-spec v1.1-referrers-tag \
    <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag>
    ```

    ```terminal title="Example output"
    quay.io/testorg3/myartifact-image@sha256:db440c57edfad40c682f9186ab1c1075707ce7a6fdda24a89cb8c10eaad424da
    └── doc/example
        └── sha256:2d4b54201c8b134711ab051389f5ba24c75c2e6b0f0ff157fce8ffdfe104f383
    ```

6. Enter the following command to discoverer referrers of the artifact using the `API` schema:

    ```terminal
    $ oras discover --distribution-spec v1.1-referrers-api \
    <quay-server.example.com>/<organization_name>/<repository>/<image_name>:<tag>
    ```

    ```terminal title="Example output"
    Discovered 3 artifacts referencing v1.0
    Digest: sha256:db440c57edfad40c682f9186ab1c1075707ce7a6fdda24a89cb8c10eaad424da

    Artifact Type   Digest
                    sha256:2d4b54201c8b134711ab051389f5ba24c75c2e6b0f0ff157fce8ffdfe104f383
                    sha256:22b7e167793808f83db66f7d35fbe0088b34560f34f8ead36019a4cc48fd346b
                    sha256:bb2b7e7c3a58fd9ba60349473b3a746f9fe78995a88cb329fc2fd1fd892ea4e4
    ```

7. Optional. You can also discover referrers by using the `/v2/<organization_name>/<repository_name>/referrers/<sha256_digest>` endpoint. For this to work, you must generate a v2 API token and set `FEATURE_REFERRERS_API: true` in your `config.yaml` file.

    1. Update your `config.yaml` file to include the `FEATURE_REFERRERS_API` field. For example:

        ```yaml
        # ...
        FEATURE_REFERRERS_API: true
        # ...
        ```

    2. Enter the following command to Base64 encode your credentials:

        ```terminal
        $ echo -n '<username>:<password>' | base64
        ```

        ```terminal title="Example output"
        abcdeWFkbWluOjE5ODlraWROZXQxIQ==
        ```

    3. Enter the following command to use the base64 encoded token and modify the URL endpoint to your Project Quay server:

        ```terminal
        $ curl --location '<quay-server.example.com>/v2/auth?service=<quay-server.example.com>&scope=repository:quay/listocireferrs:pull,push' --header 'Authorization: Basic <base64_username:password_encode_token>' -k | jq
        ```

        ```terminal title="Example output"
        {
          "token": "<example_token_output>..."
        }
        ```

8. Enter the following command, using the v2 API token, to list OCI referrers of a manifest under a repository:

    ```terminal
    $ GET https://<quay-server.example.com>/v2/<organization_name>/<repository_name>/referrers/sha256:0de63ba2d98ab328218a1b6373def69ec0d0e7535866f50589111285f2bf3fb8
    --header 'Authorization: Bearer <v2_bearer_token> -k | jq
    ```

    ```terminal title="Example output"
    {
      "schemaVersion": 2,
      "mediaType": "application/vnd.oci.image.index.v1+json",
      "manifests": [
        {
          "mediaType": "application/vnd.oci.image.manifest.v1+json",
          "digest": "sha256:2d4b54201c8b134711ab051389f5ba24c75c2e6b0f0ff157fce8ffdfe104f383",
          "size": 793
        },
      ]
    }
    ```

**Additional resources**

- [Installation](https://oras.land/docs/installation)

**Additional resources**

- [Project Quay API guide](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/red_hat_quay_api_reference/index)
