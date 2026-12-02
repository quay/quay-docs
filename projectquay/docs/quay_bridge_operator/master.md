---
title: Quay Bridge Operator
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Quay Bridge Operator { #quay-bridge-operator }

To replace the integrated container registry in OpenShift Container Platform with a Project Quay registry, you can use the Quay Bridge Operator. The Quay Bridge Operator duplicates registry features and synchronizes namespaces, image streams, and robot accounts between your clusters.

## Quay Bridge Operator features { #quay-bridge-operator-features }

The Quay Bridge Operator duplicates integrated OpenShift Container Platform registry features in Project Quay and synchronizes namespaces, image streams, and robot accounts between your clusters.

The features enabled with the Quay Bridge Operator include:

- Synchronizing OpenShift Container Platform namespaces as Project Quay organizations.
- Creating robot accounts for each default namespace service account.
- Creating secrets for each created robot account, and associating each robot secret to a service account as `Mountable` and `Image Pull Secret`.
- Synchronizing OpenShift Container Platform image streams as Project Quay repositories.
- Automatically rewriting new builds making use of image streams to output to Project Quay.
- Automatically importing an image stream tag after a build completes.

## Set up Project Quay for the Quay Bridge Operator { #setting-up-quay-for-qbo }

To enable the Quay Bridge Operator to communicate with your Project Quay registry, you can create a dedicated organization and generate an OAuth token with the required permissions.

**Prerequisites**

- You are logged in to Project Quay as a user with administrative privileges.

**Procedure**

1. Log in to Project Quay through the web UI.

2. Select the organization for which you configure the external application.

3. On the navigation pane, select **Applications**.

4. Select **Create New Application** and enter a name for the new application, for example, `openshift`.

5. On the **OAuth Applications** page, select your application, for example, `openshift`.

6. On the navigation pane, select **Generate Token**.

7. Select the following fields:

    - **Administer Organization**
    - **Administer Repositories**
    - **Create Repositories**
    - **View all visible repositories**
    - **Read/Write to any accessible repositories**
    - **Super User Access**
    - **Administer User**
    - **Read User Information**

8. Review the assigned permissions.

9. Select **Authorize Application** and then confirm the authorization by selecting **Authorize Application**.

10. Save the generated access token.

    !!! warning

        Project Quay does not offer token management. You cannot list tokens, delete tokens, or modify tokens. The generated access token is only shown once and cannot be re-obtained after closing the page.

## Install the Quay Bridge Operator on OpenShift Container Platform { #installing-qbo-on-ocp }

To enable the Quay Bridge Operator to synchronize your OpenShift Container Platform registry with Project Quay, you can install the operator from OperatorHub in the OpenShift Container Platform web console.

!!! warning

    The Quay Bridge Operator integrates OpenShift Container Platform resources, such as `ImageStreams`, with Project Quay. It does not replace the OpenShift Container Platform internal image registry. Do not remove or disable the internal image registry, even after installing the Quay Bridge Operator.

**Prerequisites**

- You have configured Project Quay and obtained an OAuth access token.
- You are logged in to OpenShift Container Platform as a user with administrative privileges.

**Procedure**

1. Open the **Administrator** perspective of the web console and navigate to **Operators** → **OperatorHub** on the navigation pane.
2. Search for `Quay Bridge Operator`, click the **Quay Bridge Operator** title, and then click **Install**.
3. Select the version to install, for example, **stable-5**, and then click **Install**.
4. Click **View Operator** when the installation finishes to go to the Quay Bridge Operator’s **Details** page. Alternatively, you can click **Installed Operators** → **Red Hat Quay Bridge Operator** to go to the **Details** page.

## Create an OpenShift Container Platform secret for the OAuth token { #creating-ocp-secret-for-oauth-token }

To enable the Quay Bridge Operator to communicate with your Project Quay deployment, you can create a secret in OpenShift Container Platform that stores the OAuth access token.

**Prerequisites**

- You have configured Project Quay and obtained an access token.
- You have deployed the Quay Bridge Operator on OpenShift Container Platform.
- You have installed the OpenShift CLI (`oc`).

**Procedure**

- Create a secret that contains the access token in the `openshift-operators` namespace:

    ```terminal
    $ oc create secret -n openshift-operators generic <secret_name> --from-literal=token=<access_token>
    ```

    \*\*`<secret_name>` specifies the name of the secret to create, for example, `quay-bridge-operator-token`.

    - `<access_token>` specifies the access token generated during "Setting up Project Quay for the Quay Bridge Operator".

## Creating the QuayIntegration custom resource { #creating-quay-integration-cr }

The `QuayIntegration` custom resource connects your OpenShift Container Platform cluster to a Project Quay registry and defines the configuration that the Quay Bridge Operator uses to synchronize projects, organizations, and robot accounts.

The `QuayIntegration` custom resource can be created by using the OpenShift Container Platform web console, or from the command-line interface.

### Create the QuayIntegration custom resource using the CLI { #creating-quay-integration-custom-resource-cli }

To create the `QuayIntegration` custom resource from the command line, you can define the configuration in a YAML file and apply it using the oc create command.

**Prerequisites**

- You have installed the Quay Bridge Operator on OpenShift Container Platform.
- You have created a secret containing the OAuth access token in OpenShift Container Platform.
- You have installed the OpenShift CLI (`oc`).

**Procedure**

1. Create a `quay-integration.yaml`:

    ```
    $ touch quay-integration.yaml
    ```

2. Use the following configuration for a minimal deployment of the `QuayIntegration` custom resource:

    ```yaml
      apiVersion: quay.redhat.com/v1
      kind: QuayIntegration
      metadata:
        name: example-quayintegration
      spec:
        clusterID: openshift
        credentialsSecret:
          namespace: openshift-operators
          name: quay-integration
        quayHostname: https://<QUAY_URL>
        insecureRegistry: false
    ```

    where:

    `spec.clusterID`
    :   Specifies the unique identifier for the OpenShift Container Platform cluster. This value is required and defaults to `openshift`.

    `spec.credentialsSecret`
    :   Specifies the namespace and name of the secret containing the token that was previously created.

    `spec.quayHostname`
    :   Specifies the hostname of your Project Quay instance.

    `spec.insecureRegistry`
    :   Specifies whether Project Quay uses self signed certificates. When Project Quay uses self signed certificates, set the property to `insecureRegistry: true`.

    For a list of all configuration fields, see "`QuayIntegration` configuration fields".

3. Create the `QuayIntegration` custom resource by entering the following command:

    ```
    $ oc create -f quay-integration.yaml
    ```

### Create the QuayIntegration custom resource using the web console { #creating-quay-integration-custom-resource-web-console }

To create the `QuayIntegration` custom resource using the web console, you can use the **Create Instance** option from the Quay Bridge Operator operator details page and enter the required configuration fields.

After the `QuayIntegration` custom resource is created, your OpenShift Container Platform cluster is linked to your Project Quay instance. Organizations within your Project Quay registry should be created for the related namespace for the OpenShift Container Platform environment.

**Prerequisites**

- You have installed the Quay Bridge Operator on OpenShift Container Platform.
- You have created a secret containing the OAuth access token in OpenShift Container Platform.
- You are logged in to OpenShift Container Platform as a cluster administrator.

**Procedure**

1. Open the **Administrator** perspective of the web console and navigate to **Operators** → **Installed Operators**.

2. Click **Red Hat Quay Bridge Operator**.

3. On the **Details** page of the Quay Bridge Operator, click **Create Instance** on the **Quay Integration** API card.

4. On the **Create QuayIntegration** page, enter the following required information in either **Form view** or **YAML view**:

    - **Name**: The name that refers to the `QuayIntegration` custom resource object.
    - **Cluster ID**: The ID associated with this cluster. This value should be unique across the entire ecosystem. Defaults to `openshift` if left unspecified.
    - **Credentials secret**: Refers to the namespace and name of the secret containing the token that was previously created.
    - **Quay hostname**: The hostname of the Quay registry.

## Use the Quay Bridge Operator { #quay-bridge-operator-test }

To verify that the Quay Bridge Operator synchronizes your OpenShift Container Platform projects with Project Quay, you can create a test project and confirm that organizations, robot accounts, and image repositories are created automatically.

**Prerequisites**

- You have installed the Project Quay Operator.
- You have logged into OpenShift Container Platform as a cluster administrator.
- You have logged into your Project Quay registry.
- You have installed the Quay Bridge Operator.
- You have configured the `QuayIntegration` custom resource.

**Procedure**

1. Enter the following command to create a new OpenShift Container Platform project called `e2e-demo`:

    ```terminal
    $ oc new-project e2e-demo
    ```

2. After you have created a new project, a new Organization is created in Project Quay. Navigate to the Project Quay registry and confirm that you have created a new Organization named `openshift_e2e-demo`.

    !!! note

        The `openshift` value of the Organization might be different if the clusterID in your `QuayIntegration` resource used a different value.

3. On the Project Quay UI, click the name of the new Organization, for example, **openshift_e2e-demo**.

4. Click **Robot Accounts** in the navigation pane. As part of new project, the following Robot Accounts should have been created:

    - **openshift_e2e-demo+deployer**
    - **openshift_e2e-demo+default**
    - **openshift_e2e-demo+builder**

5. Enter the following command to confirm three secrets containing Docker configuration associated with the applicable Robot Accounts were created:

    ```terminal
    $ oc get secrets builder-quay-openshift deployer-quay-openshift default-quay-openshift
    ```

    ```terminal title="Example output"
    stevsmit@stevsmit ocp-quay $ oc get secrets builder-quay-openshift deployer-quay-openshift default-quay-openshift
    NAME                      TYPE                             DATA   AGE
    builder-quay-openshift    kubernetes.io/dockerconfigjson   1      77m
    deployer-quay-openshift   kubernetes.io/dockerconfigjson   1      77m
    default-quay-openshift    kubernetes.io/dockerconfigjson   1      77m
    ```

6. Enter the following command to display detailed information about `builder` ServiceAccount (SA), including its secrets, token expiration, and associated roles and role bindings. This ensures that the project is integrated via the Quay Bridge Operator.

    ```terminal
    $ oc describe sa builder default deployer
    ```

    ```terminal title="Example output"
    ...
    Name:                builder
    Namespace:           e2e-demo
    Labels:              <none>
    Annotations:         <none>
    Image pull secrets:  builder-dockercfg-12345
                         builder-quay-openshift
    Mountable secrets:   builder-dockercfg-12345
                         builder-quay-openshift
    Tokens:              builder-token-12345
    Events:              <none>
    ...
    ```

7. Enter the following command to create and deploy a new application called `httpd-template`:

    ```terminal
    $ oc new-app --template=httpd-example
    ```

    ```terminal title="Example output"
    --> Deploying template "e2e-demo/httpd-example" to project e2e-demo
    ...
    --> Creating resources ...
        service "httpd-example" created
        route.route.openshift.io "httpd-example" created
        imagestream.image.openshift.io "httpd-example" created
        buildconfig.build.openshift.io "httpd-example" created
        deploymentconfig.apps.openshift.io "httpd-example" created
    --> Success
        Access your application via route 'httpd-example-e2e-demo.apps.quay-ocp.gcp.quaydev.org' 
        Build scheduled, use 'oc logs -f buildconfig/httpd-example' to track its progress.
        Run 'oc status' to view your app.
    ```

    After running this command, `BuildConfig`, `ImageStream`, `Service,` `Route`, and `DeploymentConfig` resources are created. When the `ImageStream` resource is created, an associated repository is created in Project Quay.

8. The `ImageChangeTrigger` for the `BuildConfig` triggers a new Build when the Apache HTTPD image, located in the `openshift` namespace, is resolved. As the new Build is created, the `MutatingWebhookConfiguration` automatically rewrites the output to point at Project Quay. You can confirm that the build is complete by querying the output field of the build by running the following command:

    ```terminal
    $ oc get build httpd-example-1 --template='{{ .spec.output.to.name }}'
    ```

    ```terminal title="Example output"
    example-registry-quay-quay-enterprise.apps.quay-ocp.gcp.quaydev.org/openshift_e2e-demo/httpd-example:latest
    ```

9. On the Project Quay UI, navigate to the `openshift_e2e-demo` Organization and select the **httpd-example** repository.

10. Click **Tags** in the navigation pane and confirm that the `latest` tag has been successfully pushed.

11. Enter the following command to ensure that the latest tag has been resolved:

    ```terminal
    $ oc describe is httpd-example
    ```

    ```terminal title="Example output"
    Name:			httpd-example
    Namespace:		e2e-demo
    Created:		55 minutes ago
    Labels:			app=httpd-example
    			template=httpd-example
    Description:		Keeps track of changes in the application image
    Annotations:		openshift.io/generated-by=OpenShiftNewApp
    			openshift.io/image.dockerRepositoryCheck=2023-10-02T17:56:45Z
    Image Repository:	image-registry.openshift-image-registry.svc:5000/e2e-demo/httpd-example
    Image Lookup:		local=false
    Unique Images:		0
    Tags:			1

    latest
      tagged from example-registry-quay-quay-enterprise.apps.quay-ocp.gcp.quaydev.org/openshift_e2e-demo/httpd-example:latest
    ```

12. After the `ImageStream` is resolved, a new deployment should have been triggered. Enter the following command to generate a URL output:

    ```terminal
    $ oc get route httpd-example --template='{{ .spec.host }}'
    ```

    ```terminal title="Example output"
    httpd-example-e2e-demo.apps.quay-ocp.gcp.quaydev.org
    ```

13. Navigate to the URL. If a sample web page appears, the deployment was successful.

14. Enter the following command to delete the resources and clean up your Project Quay repository:

    ```terminal
    $ oc delete project e2e-demo
    ```

    !!! note

        The command waits until the project resources have been removed. This can be bypassed by adding the `--wait=false` to the above command

15. After the command completes, navigate to your Project Quay repository and confirm that the `openshift_e2e-demo` Organization is no longer available.

## Change the Quay Bridge Operator update channel { #qbo-operator-upgrade }

To receive the latest Project Quay upgrades and features, you can upgrade the Quay Bridge Operator by changing the update channel in the operator subscription.

**Prerequisites**

- You have installed Project Quay.
- You are logged in to OpenShift Container Platform as a cluster administrator.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Quay Bridge Operator**.
2. Click the **Subscription** tab.
3. Under **Update channel**, click **stable-3.15** → **Save**.

**Additional resources**

- [OpenShift Container Platform documentation](https://docs.openshift.com/container-platform/4.22/security/certificate_types_descriptions/proxy-certificates.html)
