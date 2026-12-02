---
title: Configure Project Quay
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Configure Project Quay { #configure-quay }

To configure Project Quay for on-premises and Operator-based deployments, you can use this guide. You can modify your configuration and review required and optional registry settings, environment variables, and Clair scanner options.

## Getting started with Project Quay configuration { #config-intro }

Project Quay is a secure artifact registry that can be deployed as a self-managed installation or through the Project Quay on OpenShift Container Platform Operator, and then configured by adjusting settings to meet the needs of your environment.

Each deployment type offers a different approach to configuration and management, but each relies on the same set of configuration parameters to control registry behavior. Common configuration parameters allow administrators to define how their registry interacts with users, storage backends, authentication providers, security policies, and other integrated services.

You can configure Project Quay in one of two ways, depending on your deployment type:

- **On-premises Project Quay**: With an on-premises Project Quay deployment, a registry administrator provides a `config.yaml` file that includes all required parameters. For this deployment type, the registry is unable to start without a valid configuration.
- **Project Quay Operator**: By default, the Project Quay Operator automatically configures your Project Quay deployment by generating the minimal required values and deploying the necessary components for you. After the initial deployment, you can customize your registry’s behavior by modifying the `QuayRegistry` custom resource, or by using the OpenShift Container Platform **Web Console**.

This guide offers an overview of the following configuration concepts:

- How to retrieve, inspect, and modify your current configuration for both on-premises and Operator-based Project Quay deployment types.
- The minimal configuration fields required for startup.
- An overview of all available Project Quay configuration fields and YAML examples for those fields.

## Project Quay configuration disclaimer  { #config-disclaimer }

Some Project Quay configuration parameters and feature flags are undocumented or not actively supported. Modifying these settings can cause unexpected behavior in your deployment, so you should use them only with caution.

In both self-managed and Operator-based deployments of Project Quay, certain features and configuration parameters are not actively used or implemented. As a result, some feature flags, such as those that enable or disable specific functionality, or configuration parameters that are not explicitly documented or supported by or requested for documentation by Red Hat Support, should only be modified with caution.

## Understanding the Project Quay configuration file { #understanding-configuration-file }

The Project Quay `config.yaml` file defines registry behavior.

The `config.yaml` file must include all required configuration fields for the registry to start. Project Quay administrators can also define optional parameters that customize their registry, such as authentication parameters, storage parameters, proxy cache parameters, and so on.

The `config.yaml` file must be written using valid YAML ("YAML Ain’t Markup Language") syntax, and Project Quay cannot start if the file itself contains any formatting errors or missing required fields. Regardless of deployment type, whether on-premises or Project Quay on OpenShift Container Platform with the Operator, the YAML principles stay the same, even if the required configuration fields are slightly different.

The following section outlines basic YAML syntax relevant to creating and editing the Project Quay `config.yaml` file. For a more complete overview of YAML, see "What is YAML?".

### Key-value pairs { #key-value-pairs }

Configuration fields within a `config.yaml` file are written as key-value pairs in the following form:

```yaml
# ...
EXAMPLE_FIELD_NAME: <value>
# ...
```

The `# ...` comment denotes fields before and after this specific field. Note that by supplying the `#`, or hash symbol, comments can be provided within the YAML file.

Each line within a `config.yaml` file contains a field name, followed by a colon, a space, and then an appropriate value that matches with the key. The following example shows you how the `AUTHENTICATION_TYPE` configuration field must be formatted in your `config.yaml` file.

```yaml
AUTHENTICATION_TYPE: Database
# ...
```

`AUTHENTICATION_TYPE`
:   Specifies the authentication engine to use for credential authentication.

In the previous example, the `AUTHENTICATION_TYPE` is set to `Database`, however, different deployment types require a different value. The following example shows you how your `config.yaml` file might look if `LDAP`, or Lightweight Directory Access Protocol, was used for authentication:

```yaml
AUTHENTICATION_TYPE: LDAP
# ...
```

### Indentation and nesting { #indentation-nesting }

Many Project Quay configuration fields require indentation to indicate nested structures. Indentation must be done by using *white spaces*, or literal space characters; tab characters are not allowed by design. Indentation must be consistent across the file. The following YAML snippet shows you how the `BUILDLOGS_REDIS` field uses indentation for the required `host`, `password,` and `port` fields:

```yaml
# ...
BUILDLOGS_REDIS:
    host: quay-server.example.com
    password: example-password
    port: 6379
# ...
```

### Lists { #lists }

In some cases, the Project Quay configuration field relies on lists to define certain values. You format lists by using a hyphen (`-`) followed by a space. The following example shows you how the `SUPER_USERS` configuration field uses a list to define superusers:

```yaml
# ...
SUPER_USERS:
- quayadmin
# ...
```

### Quoted values { #quoted-values }

Some Project Quay configuration fields require the use of quotation marks (`""`) to properly define a variable. This is generally not required. The following examples shows you how the `FOOTER_LINKS` configuration field uses quotation marks to define the `TERMS_OF_SERVICE_URL`, `PRIVACY_POLICY_URL`, `SECURITY_URL`, and `ABOUT_URL`:

```yaml
FOOTER_LINKS:
  "TERMS_OF_SERVICE_URL": "https://www.index.hr"
  "PRIVACY_POLICY_URL": "https://www.jutarnji.hr"
  "SECURITY_URL": "https://www.bug.hr"
  "ABOUT_URL": "https://www.zagreb.hr"
```

### Comments { #comments }

The hash symbol, or `#`, can be placed at the beginning of a line to add comments or to temporarily disable a configuration field. The configuration parser ignores them, so they do not affect registry behavior. For example:

```yaml
# ...
# FEATURE_UI_V2: true
# ...
```

In this example, the configuration parser ignores the `FEATURE_UI_V2` configuration, meaning that the option to use the v2 UI is disabled. Using the `#` symbol on a required configuration field results in failure for the registry to start.

**Additional resources**

- [What is YAML?](https://www.redhat.com/en/topics/automation/what-is-yaml)

## On-premise Project Quay configuration overview { #on-prem-configuration-overview }

For on-premise Project Quay deployments, you manage a `config.yaml` file that Project Quay reads at container startup. You must restart the registry container after you change the file because Project Quay does not reload configuration dynamically.

This chapter provides an overview of the following concepts:

- The minimal required configuration fields.
- How to edit and manage your configuration after deployment.

This section applies specifically to on-premise Project Quay deployment types. For information about configuring Project Quay on OpenShift Container Platform, see "Project Quay on OpenShift Container Platform configuration overview".

### Minimal required fields for standalone config { #config-file-minimal }

The following configuration fields are required to start an on-premises Project Quay deployment. You must include each field in your `config.yaml` file before the registry can start.

**Required configuration fields**

<table>
<thead>
<tr>
  <th><strong>Field</strong></th>
  <th><strong>Type</strong></th>
  <th><strong>Description</strong></th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>AUTHENTICATION_TYPE</strong> (Required)</td>
  <td>String</td>
  <td>The authentication engine to use for credential authentication. <strong>Values:</strong> One of <code>Database</code>, <code>LDAP</code>, <code>JWT</code>, <code>Keystone</code>, <code>OIDC</code>. <strong>Default:</strong> <code>Database</code>.</td>
</tr>
<tr>
  <td><strong>BUILDLOGS_REDIS</strong> (Required)</td>
  <td>Object</td>
  <td>Redis connection details for build logs caching.</td>
</tr>
<tr>
  <td><strong>.host</strong> (Required)</td>
  <td>String</td>
  <td>The hostname at which Redis is accessible.</td>
</tr>
<tr>
  <td><strong>.password</strong></td>
  <td>String</td>
  <td>The password to connect to the Redis instance.</td>
</tr>
<tr>
  <td><strong>DATABASE_SECRET_KEY</strong> (Required)</td>
  <td>String</td>
  <td>Key used to encrypt sensitive fields within the database. This value should never be changed once set, otherwise all reliant fields, for example, repository mirror username and password configurations, are invalidated. This value is set automatically by the Project Quay Operator for Operator-based deployments. For standalone deployments, administrators can provide their own key using Open SSL or a similar tool. Key length should not exceed 63 characters.</td>
</tr>
<tr>
  <td><strong>DB_URI</strong> (Required)</td>
  <td>String</td>
  <td>The URI for accessing the database, including any credentials.</td>
</tr>
<tr>
  <td><strong>DISTRIBUTED_STORAGE_CONFIG</strong> (Required)</td>
  <td>Object</td>
  <td>Configuration for storage engine(s) to use in Project Quay. Each key represents an unique identifier for a storage engine. The value consists of a tuple of (key, value) forming an object describing the storage engine parameters. <strong>Default:</strong> <code>[]</code></td>
</tr>
<tr>
  <td><strong>SECRET_KEY</strong> (Required)</td>
  <td>String</td>
  <td>Key used to encrypt the session cookie and the CSRF token needed for correct interpretation of the user session. The value should not be changed when set. Should be persistent across all Project Quay instances. If not persistent across all instances, login failures and other errors related to session persistence might occur.</td>
</tr>
<tr>
  <td><strong>SERVER_HOSTNAME</strong> (Required)</td>
  <td>String</td>
  <td>The URL at which Project Quay is accessible, without the scheme.</td>
</tr>
<tr>
  <td><strong>SETUP_COMPLETE</strong> (Required)</td>
  <td>Boolean</td>
  <td>This is an artifact left over from earlier versions of the software and currently it <strong>must</strong> be specified with a value of <code>True</code>.</td>
</tr>
<tr>
  <td><strong>USER_EVENTS_REDIS</strong> (Required)</td>
  <td>Object</td>
  <td>Redis connection details for user event handling.</td>
</tr>
<tr>
  <td><strong>.host</strong> (Required)</td>
  <td>String</td>
  <td>The hostname at which Redis is accessible.</td>
</tr>
<tr>
  <td><strong>.port</strong> (Required)</td>
  <td>Number</td>
  <td>The port at which Redis is accessible.</td>
</tr>
<tr>
  <td><strong>.password</strong></td>
  <td>String</td>
  <td>The password to connect to the Redis instance.</td>
</tr>
</tbody>
</table>


### Minimal configuration file examples { #sample-config-file-minimal }

You can use minimal `config.yaml` file examples to start an on-premises Project Quay registry with local or cloud-based storage. These examples show only the required fields.

This section provides two examples of a minimal configuration file: one example that uses local storage, and another example that uses cloud-based storage with Google Cloud Platform.

#### Minimal configuration using local storage { #minimal-configuration-local-storage }

A minimal `config.yaml` for on-premises Project Quay uses local storage for images. Use this example only for proof of concept deployments, not production.

!!! warning

    Only use local storage when deploying a registry for proof of concept purposes. Local storage is not intended for production purposes. When using local storage, you must map the registry to a local directory to the `datastorage` path in the container when starting the registry. For more information, see [Proof of Concept - Deploying Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index)

```yaml title="Local storage minimal configuration"
AUTHENTICATION_TYPE: Database
BUILDLOGS_REDIS:
    host: <quay-server.example.com>
    password: <password>
    port: <port>
DATABASE_SECRET_KEY: <example_database_secret_key>
DB_URI: postgresql://<username>:<password>@<registry_url>.com:<port>/quay
DISTRIBUTED_STORAGE_CONFIG:
  default:
    - LocalStorage
    - storage_path: /datastorage/registry
SECRET_KEY: <example_secret_key>
SERVER_HOSTNAME: <server_host_name>
SETUP_COMPLETE: true
USER_EVENTS_REDIS:
  host: <redis_events_url>
  password: <password>
  port: <port>
```

#### Minimal configuration using cloud-based storage { #minimal-configuration-cloud-based-storage }

A minimal `config.yaml` for on-premises Project Quay can use cloud-based object storage such as Google Cloud Platform. Use this pattern when you deploy Project Quay with a supported enterprise storage backend.

In most production environments, Project Quay administrators use cloud or enterprise-grade storage backends provided by supported vendors. The following example shows you how to configure Project Quay to use Google Cloud Platform for image storage. For a complete list of supported storage providers, see "Image storage".

!!! note

    When using a cloud or enterprise-grade storage backend, additional configuration, such as mapping the registry to a local directory, is not required.

```yaml title="Cloud storage minimal configuration"
AUTHENTICATION_TYPE: Database
BUILDLOGS_REDIS:
    host: <quay-server.example.com>
    password: <password>
    port: <port>
DATABASE_SECRET_KEY: <example_database_secret_key>
DB_URI: postgresql://<username>:<password>@<registry_url>.com:<port>/quay
DISTRIBUTED_STORAGE_CONFIG:
    default:
        - GoogleCloudStorage
        - access_key: <access_key>
          bucket_name: <bucket_name>
          secret_key: <secret_key>
          storage_path: /datastorage/registry
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
SECRET_KEY: <example_secret_key>
SERVER_HOSTNAME: <server_host_name>
SETUP_COMPLETE: true
USER_EVENTS_REDIS:
  host: <redis_events_url>
  password: <password>
  port: <port>
```

### Modify your configuration file after deployment { #modifying-config-file-post-deployment-on-prem }

To update your on-premises Project Quay configuration after deployment, you can edit the `config.yaml` file and restart the `quay-registry` container. You can retrieve the file from the container if you do not have direct access to it.

After deploying a Project Quay registry with an initial `config.yaml` file, Project Quay administrators can update the configuration file to enable or disable features as needed. This flexibility allows administrators to tailor the registry to fit their specific environment needs, or to meet certain security policies.

!!! note

    Because the `config.yaml` file is not dynamically reloaded, you must restart the Project Quay container after making changes for them to take effect.

The following procedure shows you how to retrieve the `config.yaml` file from the `quay-registry` container, how to enable a new feature by adding that feature’s configuration field to the file, and how to restart the `quay-registry` container using Podman.

**Prerequisites**

- You have deployed Project Quay.
- You are a registry administrator.

**Procedure**

1. If you have access to the `config.yaml` file:

    1. Navigate to the directory that is storing the `config.yaml` file. For example:

        ```terminal
        $ cd /home/<username>/<quay-deployment-directory>/config
        ```

    2. Make changes to the `config.yaml` file by adding a new feature flag. The following example enables the v2 UI:

        ```yaml
        # ...
        FEATURE_UI_V2: true
        # ...
        ```

    3. Save the changes made to the `config.yaml` file.

    4. Restart the `quay-registry` pod by entering the following command:

        ```terminal
        $ podman restart <container_id>
        ```

2. If you do not have access to the `config.yaml` file and need to create a new file while keeping the same credentials:

    1. Retrieve the container ID of your `quay-registry` pod by entering the following command:

        ```terminal
        $ podman ps
        ```

        ```terminal title="Example output"
        CONTAINER ID  IMAGE                                                                     COMMAND         CREATED       STATUS       PORTS                                                                       NAMES
        5f2297ef53ff  registry.redhat.io/rhel8/postgresql-13:1-109                              run-postgresql  20 hours ago  Up 20 hours  0.0.0.0:5432->5432/tcp                                                      postgresql-quay
        3b40fb83bead  registry.redhat.io/rhel8/redis-5:1                                        run-redis       20 hours ago  Up 20 hours  0.0.0.0:6379->6379/tcp                                                      redis
        0b4b8fbfca6d  registry-proxy.engineering.redhat.com/rh-osbs/quay-quay-rhel8:v3.14.0-14  registry        20 hours ago  Up 20 hours  0.0.0.0:80->8080/tcp, 0.0.0.0:443->8443/tcp, 7443/tcp, 9091/tcp, 55443/tcp  quay
        ```

    2. Copy the `config.yaml` file from the `quay-registry` pod to a directory by entering the following command:

        ```terminal
        $ podman cp <container_id>:/quay-registry/conf/stack/config.yaml ./config.yaml
        ```

    3. Make changes to the `config.yaml` file by adding a new feature flag. The following example sets the `AUTHENTICATION_TYPE` to `LDAP`

        ```yaml
        # ...
        AUTHENTICATION_TYPE: LDAP
        # ...
        ```

    4. Re-deploy the registry, mounting the `config.yaml` file into the `quay-registry` configuration volume by entering the following command:

        ```terminal
        $ sudo podman run -d --rm -p 80:8080 -p 443:8443 \
           --name=quay \
           -v /home/<username>/<quay-deployment-directory>/config:/conf/stack:Z \
           registry.redhat.io/quay/quay-rhel8:v3.14.0
        ```

### Troubleshoot the configuration file for standalone deployments { #config-file-verification }

To identify configuration errors that prevent your on-premises Project Quay registry from starting, you can deploy the `quay-registry` container interactively and review the validation output.

Failure to add all of the required configuration field, or to provide the proper information for some parameters, might result in the `quay-registry` container failing to deploy. Use the following procedure to view and troubleshoot a failed on-premises deployment type.

**Prerequisites**

- You have created a minimal configuration file.

**Procedure**

- Attempt to deploy the `quay-registry` container by entering the following command. Note that this command uses the `-it`, which shows you debugging information:

    ```terminal
    $ podman run -it --rm -p 80:8080 -p 443:8443 --name=quay -v /home/<username>/<quay-deployment-directory>/config:/conf/stack:Z    -v /home/<username>/<quay-deployment-directory>/storage:/datastorage:Z 33f1c3dc86be
    ```

    ```terminal title="Example output"
    ---
    +------------------------+-------+--------+
    | LDAP                   | -     | X      |
    +------------------------+-------+--------+
    | LDAP_ADMIN_DN is required      | X      |
    +-----------------------------------------+
    | LDAP_ADMIN_PSSWD is required   | X      |
    +-----------------------------------------+
    | . . . Connection refused       | X      |
    +-----------------------------------------+
    ---
    ```

    In this example, the `quay-registry` container failed to deploy because improper LDAP credentials were provided.

## How Operator configuration works { #operator-components-intro }

When deploying Project Quay on OpenShift Container Platform, the registry configuration is managed declaratively through two primary mechanisms: the `QuayRegistry` custom resource (CR) and the `configBundleSecret` resource. You use these mechanisms to configure and manage your registry deployment.

### Understanding the QuayRegistry CR { #understanding-quayregistry-cr }

The `QuayRegistry` CR is used to determine whether a component is *managed*, or automatically handled by the Operator, or *unmanaged*, or provided externally by the user. 

By default, the `QuayRegistry` CR contains the following key fields:

- `configBundleSecret`: The name of a Kubernetes Secret containing the `config.yaml` file which defines additional configuration parameters.

- `name`: The name of your Project Quay registry.

- `namespace`: The namespace, or project, in which the registry was created.

- `spec.components`: A list of components that the Operator automatically manages. Each component entry includes the following fields:

    - `kind`: The name of the component
    - `managed`: A boolean that addresses whether the component lifecycle is handled by the Project Quay Operator. Setting `managed: true` to a component in the `QuayRegistry` CR means that the Operator manages the component.
    - `secretRef`: Optional. For the `tls` component only, references an external `kubernetes.io/tls` Secret when `managed` is `false`. For more information, see Referencing an external TLS Secret for Project Quay on OpenShift Container Platform.

All `QuayRegistry` components are automatically managed and auto-filled upon reconciliation for visibility unless specified otherwise. The following sections highlight the major `QuayRegistry` components and provide an example YAML file that shows the default settings.

**Additional resources**

- [Referencing an external TLS Secret for Project Quay on OpenShift Container Platform](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/securing_red_hat_quay/index#operator-external-tls-secret-reference)

### Managed components { #operator-components-managed }

Managed components are Project Quay registry components that the Operator automatically configures and installs. By using managed components, you simplify deployment and reduce manual configuration tasks. 

**QuayRegistry required fields**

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
  <td><code>quay</code></td>
  <td>Boolean</td>
  <td>Holds overrides for deployment of Project Quay on OpenShift Container Platform, such as environment variables and number of replicas. This component cannot be set to unmanaged (<code>managed: false</code>).</td>
</tr>
<tr>
  <td><code>postgres</code></td>
  <td>Boolean</td>
  <td>Used for storing registry metadata. Currently, PostgreSQL version 13 is used.</td>
</tr>
<tr>
  <td><code>clair</code></td>
  <td>Boolean</td>
  <td>Provides image vulnerability scanning. You can override ephemeral scratch storage for image layer extraction by using <code>overrides.volumeSize</code> and <code>overrides.storageClassName</code>.</td>
</tr>
<tr>
  <td><code>redis</code></td>
  <td>Boolean</td>
  <td>Stores live builder logs and the locking mechanism that is required for garbage collection. You can override CPU and memory resources for this component when it is managed.</td>
</tr>
<tr>
  <td><code>cache</code></td>
  <td>Boolean</td>
  <td>Configures Project Quay to use Redis as a shared data model cache. When <code>managed: true</code>, the Operator configures Redis-backed caching for Quay pods. When <code>managed: false</code>, Project Quay falls back to the internal Memcached instance unless you provide a customized <code>DATA_MODEL_CACHE_CONFIG</code> in the config bundle. On upgrade, if this component is omitted, the Operator defaults <code>cache</code> from the Redis management state.</td>
</tr>
<tr>
  <td><code>horizontalpodautoscaler</code></td>
  <td>Boolean</td>
  <td>Adjusts the number of <code>quay</code> pods depending on your memory and CPU consumption.</td>
</tr>
<tr>
  <td><code>objectstorage</code></td>
  <td>Boolean</td>
  <td>Stores image layer blobs. When set to <code>managed: true</code>, utilizes the <code>ObjectBucketClaim</code> Kubernetes API which is provided by NooBaa or Red Hat OpenShift Data Foundation. Setting this field to <code>managed: false</code> requires you to provide your own object storage.</td>
</tr>
<tr>
  <td><code>route</code></td>
  <td>Boolean</td>
  <td>Provides an external entrypoint to the Project Quay registry from outside of OpenShift Container Platform.</td>
</tr>
<tr>
  <td><code>mirror</code></td>
  <td>Boolean</td>
  <td>Configures repository mirror workers to support optional repository mirroring.</td>
</tr>
<tr>
  <td><code>monitoring</code></td>
  <td>Boolean</td>
  <td>Features include a Grafana dashboard, access to individual metrics, and notifications for frequently restarting <code>quay</code> pods.</td>
</tr>
<tr>
  <td><code>tls</code></td>
  <td>Boolean</td>
  <td>Configures whether SSL/TLS is automatically handled. When <code>managed</code> is <code>false</code>, you can optionally set <code>secretRef</code> to reference an external <code>kubernetes.io/tls</code> Secret instead of embedding <code>ssl.cert</code> and <code>ssl.key</code> in the <code>configBundleSecret</code>.</td>
</tr>
<tr>
  <td><code>clairpostgres</code></td>
  <td>Boolean</td>
  <td>Configures a managed Clair database. This is a separate database than the PostgreSQL database that is used to deploy Project Quay.</td>
</tr>
</tbody>
</table>


The following example shows you the default configuration for the `QuayRegistry` custom resource provided by the Project Quay Operator. It is available on the OpenShift Container Platform web console.

```yaml
apiVersion: quay.redhat.com/v1
kind: QuayRegistry
metadata:
  name: <example_registry>
  namespace: <namespace>
  spec:
    configBundleSecret: config-bundle-secret
    components:
    - kind: quay
      managed: true
    - kind: postgres
      managed: true
    - kind: clair
      managed: true
    - kind: redis
      managed: true
    - kind: cache
      managed: true
    - kind: horizontalpodautoscaler
      managed: true
    - kind: objectstorage
      managed: true
    - kind: route
      managed: true
    - kind: mirror
      managed: true
    - kind: monitoring
      managed: true
    - kind: tls
      managed: true
    - kind: clairpostgres
      managed: true
```

### Reference an external TLS Secret for Project Quay on OpenShift Container Platform { #operator-external-tls-secret-reference }

Reference an external `kubernetes.io/tls` Secret from the `tls` component of the `QuayRegistry` custom resource (CR) to enable  automated certificate rotation from sources such as cert-manager, HashiCorp Vault, or manual Secret updates.

With this approach, the Project Quay Operator uses the certificate and private key from the referenced Secret instead of embedding `ssl.cert` and `ssl.key` files in the `configBundleSecret` resource.

When you use an external TLS Secret, set `spec.components[kind: tls].managed` to `false` and specify `secretRef`. The Operator watches the referenced Secret and performs a rolling restart of Project Quay pods when the certificate data changes.

!!! warning

    - `secretRef` is valid only when the `tls` component is unmanaged (`managed: false`).
    - Do not configure both `secretRef` and `ssl.cert` / `ssl.key` files in the `configBundleSecret` resource. The Operator reports a conflict if both TLS sources are present.
    - The certificate Subject Alternative Name (SAN) must include the hostname clients use to reach the registry. If the hostname does not match, the Operator can report `RolloutBlocked=True` until the certificate is corrected.
    - Existing deployments that use embedded `ssl.cert` and `ssl.key` files in the config bundle continue to work without changes.

**Prerequisites**

- You have deployed the Project Quay Operator and a `QuayRegistry` CR.
- You have a TLS Secret of type `kubernetes.io/tls` in the same namespace as the `QuayRegistry`, with `tls.crt` and `tls.key` data keys.
- The certificate and private key are valid (format, key match, chain, and hostname).

**Procedure**

1. Create a TLS Secret in the registry namespace, for example:

    ```yaml
    apiVersion: v1
    kind: Secret
    metadata:
      name: my-quay-tls
      namespace: <namespace>
    type: kubernetes.io/tls
    data:
      tls.crt: <base64_encoded_certificate>
      tls.key: <base64_encoded_private_key>
    ```

2. Set the `tls` component to unmanaged and reference the Secret by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"components":[{"kind":"tls","managed":false,"secretRef":{"name":"my-quay-tls"}}]}}'
    ```

3. Verify that the `QuayRegistry` CR contains the expected configuration:

    ```terminal
    $ oc get quayregistry <registry_name> -n <namespace> -o yaml
    ```

    ```yaml title="Example output"
    spec:
      components:
      - kind: tls
        managed: false
        secretRef:
          name: my-quay-tls
    ```

4. Wait for the Operator to reconcile the registry. When certificate data in the referenced Secret changes, the Operator triggers a rolling restart of Project Quay pods to load the updated certificate.

5. Verify that TLS from the external Secret is ready by entering the following command. When the TLS component is healthy, the `ComponentTLSReady` condition reports `status: "True"`.

    ```terminal
    $ oc wait quayregistry <registry_name> -n <namespace> --for=condition=ComponentTLSReady=True --timeout=300s
    ```

    You can also review all component conditions in the OpenShift Container Platform web console on the **QuayRegistry** details page, or by entering `oc get quayregistry <registry_name> -n <namespace> -o yaml` and checking `status.conditions`.

**Additional resources**

- [QuayRegistry TLS component fields in the Project Quay 3.18 release notes](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/release_notes/index#quayregistry-tls-secretref)

### Modifying the QuayRegistry CR after deployment { #modifying-quayregistry-cr-after-deployment }

Modifying the `QuayRegistry` custom resource (CR) in Project Quay after deployment lets you customize or reconfigure aspects of your Project Quay environment.

Project Quay administrators might modify the `QuayRegistry` CR for the following reasons:

- **To change component management**: Switch components from `managed: true` to `managed: false` in order to bring your own infrastructure. For example, you might set `kind: objectstorage` to unmanaged to integrate external object storage platforms such as Google Cloud Storage or Nutanix.
- **To apply custom configuration**: Update or replace the `configBundleSecret` to apply new configuration settings, for example, authentication providers, external SSL/TLS settings, feature flags.
- **To enable or disable features**: Toggle features like repository mirroring, Clair scanning, or horizontal pod autoscaling by modifying the `spec.components` list.
- **To scale the deployment**: Adjust environment variables or replica counts for the Quay application.
- **To integrate with external services**: Provide configuration for external PostgreSQL, Redis, or Clair databases, and update endpoints or credentials.

#### Modify the QuayRegistry CR by using the OpenShift Container Platform web console { #modifying-quayregistry-cr-ocp-console }

To modify the `QuayRegistry` custom resource in Project Quay, you can use the OpenShift Container Platform web console to change component management settings. You can set managed components to unmanaged and use your own infrastructure.

**Prerequisites**

- You are logged into OpenShift Container Platform as a user with admin privileges.
- You have installed the Project Quay Operator.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators**.

2. Click **Red Hat Quay**.

3. Click **Quay Registry**.

4. Click the name of your Project Quay registry, for example, **example-registry**.

5. Click **YAML**.

6. Adjust the `managed` field of the desired component to either `True` or `False`.

7. Click **Save**.

    !!! note

        Setting a component to unmanaged (`managed: false`) might require additional configuration. For more information about setting unmanaged components in the `QuayRegistry` CR, see [Using unmanaged components for dependencies](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index#operator-components-unmanaged).

#### Modify the QuayRegistry CR by using the CLI { #modifying-quayregistry-cr-cli }

To modify the `QuayRegistry` custom resource in Project Quay, you can use the CLI to change component management settings. You can set managed components to unmanaged and use your own infrastructure.

**Prerequisites**

- You are logged in to your OpenShift Container Platform cluster as a user with admin privileges.

**Procedure**

1. Edit the `QuayRegistry` CR by entering the following command:

    ```terminal
    $ oc edit quayregistry <registry_name> -n <namespace>
    ```

2. Make the desired changes to the `QuayRegistry` CR.

    !!! note

        Setting a component to unmanaged (`managed: false`) might require additional configuration. For more information about setting unmanaged components in the `QuayRegistry` CR, see [Using unmanaged components for dependencies](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index#operator-components-unmanaged).

3. Save the changes.

#### Understanding the configBundleSecret resource { #operator-config-bundle-secret }

The `configBundleSecret` resource is a Kubernetes Secret that stores the `config.yaml` file for Project Quay. You use this secret to configure authentication backends, feature flags, TLS settings, and other registry parameters that the Operator merges with managed component settings.

Project Quay administrators might update this secret for the following reasons:

- Enable a new authentication method
- Add custom SSL/TLS certificates
- Enable features
- Modify security scanning settings

If this field is omitted, the Project Quay Operator automatically generates a configuration secret based on default values and managed component settings. If you provide this field, Project Quay uses the `config.yaml` contents as the base configuration and merges them with values from managed components to form the final configuration, which is mounted into the `quay` application pods.

How the `QuayRegistry` CR is configured determines which fields must be included in the `configBundleSecret`’s `config.yaml` file for Project Quay on OpenShift Container Platform. The following example shows you a default `config.yaml` file when the Operator manages all components. Note that this example looks different depending on whether components are managed or unmanaged (`managed: false`).

```yaml
ALLOW_PULLS_WITHOUT_STRICT_LOGGING: false
AUTHENTICATION_TYPE: Database
DEFAULT_TAG_EXPIRATION: 2w
ENTERPRISE_LOGO_URL: /static/img/RH_Logo_Quay_Black_UX-horizontal.svg
FEATURE_BUILD_SUPPORT: false
FEATURE_DIRECT_LOGIN: true
FEATURE_MAILING: false
REGISTRY_TITLE: Red Hat Quay
REGISTRY_TITLE_SHORT: Red Hat Quay
SETUP_COMPLETE: true
TAG_EXPIRATION_OPTIONS:
- 2w
TEAM_RESYNC_STALE_TIME: 60m
TESTING: false
```

In some cases, you might opt to manage certain components yourself, for example, object storage. In that scenario, you would modify the `QuayRegistry` CR as follows:

```yaml
# ...
    - kind: objectstorage
      managed: false
# ...
```

If you are managing your own components, your deployment must be configured to include the necessary information or resources for that component. For example, if the `objectstorage` component is set to `managed: false`, you would include the relevant information depending on your storage provider inside of the `config.yaml` file. The following example shows you a distributed storage configuration using Google Cloud Storage:

```yaml
# ...
DISTRIBUTED_STORAGE_CONFIG:
    default:
        - GoogleCloudStorage
        - access_key: <access_key>
          bucket_name: <bucket_name>
          secret_key: <secret_key>
          storage_path: /datastorage/registry
# ...
```

Similarly, if you are managing the `horizontalpodautoscaler` component, you must create an accompanying `HorizontalPodAutoscaler` custom resource.

**Additional resources**

- [Disabling the horizontal pod autoscaler](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index#operator-hpa-overview)

##### Modify the configuration file by using the OpenShift Container Platform web console { #modifying-configuration-file-ocp }

To modify the `config.yaml` file stored in the `configBundleSecret`, you can use the OpenShift Container Platform web console to edit the secret and add configuration key-value pairs.

**Prerequisites**

- You are logged in to the OpenShift Container Platform cluster as a user with admin privileges.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

2. Click **Quay Registry**.

3. Click the name of your Project Quay registry, for example, **example-registry**.

4. On the **QuayRegistry details** page, click the name of your **Config Bundle Secret**, for example, **example-registry-config-bundle**.

5. Click **Actions** → **Edit Secret**.

6. In the **Value** box, add the desired key/value pair. For example, to add a superuser to your Project Quay on OpenShift Container Platform deployment, add the following reference:

    ```yaml
    SUPER_USERS:
    - quayadmin
    ```

7. Click **Save**.

    !!! note

        You must base64 encode any updated `config.yaml` file before placing it in the Secret. Ensure the Secret name matches the value specified in `spec.configBundleSecret` resource. Once the Secret is updated, the Operator detects the change and automatically rolls out updates to the Project Quay pods.

        For detailed steps, see "Updating configuration secrets through the Project Quay UI."

**Verification**

1. Verify that the changes have been accepted:

    1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

    2. Click **Quay Registry**.

    3. Click the name of your Project Quay registry, for example, **example-registry**.

    4. Click **Events**. If successful, the following message is displayed:

        ```text
        All objects created/updated successfully
        ```

##### Modify the configuration file by using the CLI { #operator-config-cli-download }

To modify the `config.yaml` file for your Project Quay registry and enable new features, you can download the existing configuration from the `configBundleSecret` by using the CLI. After making changes, you can re-upload the `configBundleSecret` resource to apply the changes.

!!! note

    Modifying the `config.yaml` file that is stored by the `configBundleSecret` resource is a multi-step procedure that requires base64 decoding the existing configuration file and then uploading the changes. For most cases, using the OpenShift Container Platform web console to make changes to the `config.yaml` file is simpler.

**Prerequisites**

- You are logged in to the OpenShift Container Platform cluster as a user with admin privileges.

**Procedure**

1. Describe the `QuayRegistry` resource by entering the following command:

    ```terminal
    $ oc describe quayregistry -n <quay_namespace>
    ```

    ```terminal
    # ...
      Config Bundle Secret: example-registry-config-bundle-v123x
    # ...
    ```

2. Obtain the secret data by entering the following command:

    ```terminal
    $ oc get secret -n <quay_namespace> <example-registry-config-bundle-v123x> -o jsonpath='{.data}'
    ```

    ```yaml
    {
        "config.yaml": "RkVBVFVSRV9VU0 ... MDAwMAo="
    }
    ```

3. Decode the data into a YAML file into the current directory by passing in the `>> config.yaml` flag. For example:

    ```terminal
    $ echo 'RkVBVFVSRV9VU0 ... MDAwMAo=' | base64 --decode >> config.yaml
    ```

4. Make the desired changes to your `config.yaml` file, and then save the file as `config.yaml`.

5. Create a new `configBundleSecret` YAML by entering the following command.

    ```terminal
    $ touch <new_configBundleSecret_name>.yaml
    ```

6. Create the new `configBundleSecret` resource, passing in the `config.yaml` file\` by entering the following command:

    ```terminal
    $ oc -n <namespace> create secret generic <secret_name> \
      --from-file=config.yaml=</path/to/config.yaml> \
      --dry-run=client -o yaml > <new_configBundleSecret_name>.yaml
    ```

    where:

    &lt;/path/to/config.yaml>
    :   Specifies your base64 decoded `config.yaml` file.

7. Create the `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc create -n <namespace> -f <new_configBundleSecret_name>.yaml
    ```

    ```terminal
    secret/config-bundle created
    ```

8. Update the `QuayRegistry` YAML file to reference the new `configBundleSecret` object by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"configBundleSecret":"<new_configBundleSecret_name>"}}'
    ```

    ```terminal
    quayregistry.quay.redhat.com/example-registry patched
    ```

**Verification**

1. Verify that the `QuayRegistry` CR has been updated with the new `configBundleSecret`:

    ```terminal
    $ oc describe quayregistry -n <quay_namespace>
    ```

    ```terminal
    # ...
      Config Bundle Secret: <new_configBundleSecret_name>
    # ...
    ```

    After patching the registry, the Project Quay Operator automatically reconciles the changes.

## Retrieve active configuration settings by using the API { #retrieving-config-file-api }

To retrieve Project Quay configuration settings from the command line, you can enable `FEATURE_SUPERUSER_CONFIGDUMP` and call the `v1/superuser/config` API endpoint with a superuser OAuth 2 access token. 

As a Project Quay superuser, you can return all Flask configuration fields that are set, which you can use to show proof of compliance for various security policies, such as PCI-DSS 4.0.

**Prerequisites**

- You have set `FEATURE_SUPERUSER_CONFIGDUMP: true` in your `config.yaml` file.
- You have assigned the superuser role to a user in your `config.yaml` file.
- You have generated an OAuth 2 access token for the superuser.

**Procedure**

- Retrieve configuration settings by using the `v1/superuser/config` API endpoint. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <bearer_token>" "http://<quay-server.example.com>/api/v1/superuser/config" | jq -r .config
    ```

    ```terminal title="Example output"
    ...
      "TEAM_RESYNC_STALE_TIME": "30m",
      "UI_DELAY_AFTER_WRITE_SECONDS": 3,
      "UI_MODELCARD_ANNOTATION": {},
      "UI_MODELCARD_ARTIFACT_TYPE": "application/x-mlmodel",
      "UI_MODELCARD_LAYER_ANNOTATION": {
        "org.opencontainers.image.title": "README.md"
      }
    ...
    ```

- You can pass in one of `.config`, `.env`, `.warning`, or `.schema` to return specific information. For example:

    ```terminal
    $ curl -X GET -H "Authorization: Bearer <bearer_token>" "http://<quay-server.example.com>/api/v1/superuser/config" | jq -r .warning
    ```

    ```terminal title="Example output"
    ...
      "BILLING_TYPE": "FakeStripe",
      "BUILDLOGS_OPTIONS": [],
      "BUILD_MANAGER": null,
      "CDN_SPECIFIC_NAMESPACES": [],
      "CHANNEL_COLORS": [
      ]
    ...
    ```

### New configuration fields with Project Quay 3.18 { #config-updates-318 }

Project Quay 3.18 adds configuration fields for QuayRegistry TLS Secrets and related status conditions. You can use these fields when you deploy Project Quay on OpenShift Container Platform with an external TLS Secret.

#### QuayRegistry TLS component fields { #config-updates-quayregistry-tls-secretref }

The following fields apply to the `tls` entry in `spec.components` of the `QuayRegistry` CR when deploying Project Quay on OpenShift Container Platform.

**QuayRegistry TLS component fields**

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
  <td><code>secretRef</code></td>
  <td>Object</td>
  <td>References an external TLS Secret in the same namespace as the <code>QuayRegistry</code>. Valid only when <code>managed</code> is <code>false</code>. The Secret must be of type <code>kubernetes.io/tls</code> and contain <code>tls.crt</code> and <code>tls.key</code> data keys. The Operator watches the Secret and triggers a rolling restart of Project Quay pods when certificate data changes. Do not use with <code>ssl.cert</code> and <code>ssl.key</code> files in the <code>configBundleSecret</code>.</td>
</tr>
<tr>
  <td><code>secretRef.name</code></td>
  <td>String</td>
  <td>Name of the Kubernetes Secret that stores the TLS certificate and private key.</td>
</tr>
</tbody>
</table>


**QuayRegistry TLS status condition**

<table>
<thead>
<tr>
  <th>Condition</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><code>ComponentTLSReady</code></td>
  <td>Status</td>
  <td>Reports whether TLS from the configured source (external Secret or config bundle) is valid and applied to the registry deployment.</td>
</tr>
</tbody>
</table>


## Required configuration field categories { #config-fields-required-intro }

Project Quay requires a minimal set of configuration fields to operate correctly. These fields define essential aspects of your deployment, such as how the registry is accessed, where image content is stored, how metadata is persisted, and how background services such as logs are managed.

The required configuration fields fall into four main categories:

- **General required configuration fields**. Core fields such as the authentication type, URL scheme, server hostname, database secret key, and secret key are covered in this section.
- **Database configuration fields**. Project Quay requires a PostgreSQL relational database to store metadata about repositories, users, teams, and tags.
- **Object storage configuration fields**. Object storage defines the backend where container image blobs and manifests are stored. Your storage backend must be supported by Project Quay, such as Ceph/RadosGW, AWS S3 storage, Google Cloud Storage, and Nutanix.
- **Redis configuration fields**. Redis is used as a backend for data such as push logs, user notifications, and other operations.

### General required configuration fields { #config-fields-required-general }

General required fields must be present in every Project Quay configuration to start the registry. Use this reference to confirm values for authentication, URL settings, and secret keys.

**General required fields**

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
  <td><strong>AUTHENTICATION_TYPE</strong> (Required)</td>
  <td>String</td>
  <td>The authentication engine to use for credential authentication. <strong>Values:</strong> One of <code>Database</code>, <code>LDAP</code>, <code>JWT</code>, <code>Keystone</code>, <code>OIDC</code>. <strong>Default:</strong> <code>Database</code>.</td>
</tr>
<tr>
  <td><strong>PREFERRED_URL_SCHEME</strong> (Required)</td>
  <td>String</td>
  <td>The URL scheme to use when accessing Project Quay. <strong>Values:</strong> One of <code>http</code>, <code>https</code>. <strong>Default:</strong> <code>http</code>.</td>
</tr>
<tr>
  <td><strong>SERVER_HOSTNAME</strong> (Required)</td>
  <td>String</td>
  <td>The URL at which Project Quay is accessible, without the scheme. <strong>Example:</strong> <code>quay-server.example.com</code>.</td>
</tr>
<tr>
  <td><strong>DATABASE_SECRET_KEY</strong> (Required)</td>
  <td>String</td>
  <td>Key used to encrypt sensitive fields within the database. This value should never be changed once set, otherwise all reliant fields, for example, repository mirror username and password configurations, are invalidated. This value is set automatically by the Project Quay Operator for Operator-based deployments. For standalone deployments, administrators can provide their own key using Open SSL or a similar tool. Key length should not exceed 63 characters.</td>
</tr>
<tr>
  <td><strong>SECRET_KEY</strong> (Required)</td>
  <td>String</td>
  <td>Key used to encrypt the session cookie and the CSRF token needed for correct interpretation of the user session. The value should not be changed when set. The value should be persistent across all Project Quay instances. If the value is not persistent across all instances, login failures and other errors related to session persistence might occur.</td>
</tr>
<tr>
  <td><strong>SETUP_COMPLETE</strong> (Required)</td>
  <td>Boolean</td>
  <td>This is an artifact left over from earlier versions of the software and currently it <strong>must</strong> be specified with a value of <code>True</code>.</td>
</tr>
</tbody>
</table>


```yaml title="General required fields example"
AUTHENTICATION_TYPE: Database
PREFERRED_URL_SCHEME: https
SERVER_HOSTNAME: <quay-server.example.com>
SECRET_KEY: <secret_key_value>
DATABASE_SECRET_KEY: <database_secret_key_value>
SETUP_COMPLETE: true
# ...
```

### Database configuration fields { #config-fields-db }

You must configure database connectivity for Project Quay by setting the `DB_URI` field. You can optionally define connection settings such as SSL/TLS behavior by using `DB_CONNECTION_ARGS`.

#### Database URI { #database-uri }

You configure the database connection for Project Quay by setting the required `DB_URI` field.

The following table describes the `DB_URI` configuration field:

**Database URI**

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
  <td><strong>DB_URI</strong> (Required)</td>
  <td>String</td>
  <td>The URI for accessing the database, including any credentials.</td>
</tr>
</tbody>
</table>


```yaml title="Database URI example"
# ...
DB_URI: postgresql://quayuser:quaypass@quay-server.example.com:5432/quay
# ...
```

#### Database connection arguments { #database-connection-arguments }

You can define optional connection arguments by using the `DB_CONNECTION_ARGS` parameter. Some of the key-value pairs under `DB_CONNECTION_ARGS` are generic, while others are database specific.

**Database connection arguments**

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
  <td><strong>DB_CONNECTION_ARGS</strong></td>
  <td>Object</td>
  <td>Optional connection arguments for the database, such as timeouts and SSL/TLS.</td>
</tr>
<tr>
  <td><strong>.autorollback</strong></td>
  <td>Boolean</td>
  <td>Whether to use thread-local connections. Should <strong>always</strong> be <code>True</code>.</td>
</tr>
<tr>
  <td><strong>.threadlocals</strong></td>
  <td>Boolean</td>
  <td>Whether to use auto-rollback connections. Should <strong>always</strong> be <code>True</code>.</td>
</tr>
</tbody>
</table>


```yaml title="Database connection arguments example"
# ...
DB_URI: postgresql://quayuser:quaypass@quay-server.example.com:5432/quay
DB_CONNECTION_ARGS:
  autorollback: true
  threadlocals: true
# ...
```

#### SSL/TLS connection arguments { #config-fields-postgres }

With SSL/TLS, configuration depends on the database you are deploying.

The `sslmode` option determines whether Project Quay negotiates a secure SSL/TLS TCP/IP connection with the server, and with what priority. The following modes are available:

**`sslmode` options**

| Mode                                 | Description                                                                                                                                                                  |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **sslmode**                          | Determines whether, or with, what priority a secure SSL/TLS or TCP/IP connection is negotiated with the server.                                                              |
| \*\*\*    **: disable**              | Your configuration only tries non-SSL/TLS connections.                                                                                                                       |
| \*\*\*    **: allow**                | Your configuration first tries a non-SSL/TLS connection. Upon failure, tries an SSL/TLS connection.                                                                          |
| \*\*\*    **: prefer**     (Default) | Your configuration first tries an SSL/TLS connection. Upon failure, tries a non-SSL/TLS connection.                                                                          |
| \*\*\*    **: require**              | Your configuration only tries an SSL/TLS connection. If a root CA file is present, it verifies the certificate in the same way as if verify-ca was specified.                |
| \*\*\*    **: verify-ca**            | Your configuration only tries an SSL/TLS connection, and verifies that the server certificate is issued by a trusted certificate authority (CA).                             |
| \*\*\*    **: verify-full**          | Only tries an SSL/TLS connection, and verifies that the server certificate is issued by a trusted CA and that the requested server hostname matches that in the certificate. |

For more information on the valid arguments for PostgreSQL, see *Database Connection Control Functions* in Additional resources.

```yaml title="PostgreSQL SSL/TLS configuration"
# ...
DB_CONNECTION_ARGS:
  sslmode: <value>
  sslrootcert: path/to/.postgresql/root.crt
# ...
```

**Additional resources**

- [Database Connection Control Functions](https://www.postgresql.org/docs/current/libpq-connect.html)

### Storage object configuration fields { #config-fields-storage }

Storage fields define the backend where container image blobs and manifests are stored. 

The following storage providers are supported by Project Quay:

- Amazon Web Services (AWS) S3
- AWS STS S3 (Security Token Service)
- AWS CloudFront (CloudFront S3Storage)
- Google Cloud Storage
- Microsoft Azure Blob Storage
- Swift Storage
- Nutanix Object Storage
- IBM Cloud Object Storage
- NetApp ONTAP S3 Object Storage
- Hitachi Content Platform (HCP) Object Storage

!!! note

    Many of the supported storage providers use the `RadosGWStorage` driver due to their S3-compatible APIs.

#### Storage configuration fields { #config-fields-storage-fields }

You configure backend storage for Project Quay by setting distributed storage fields such as engine configuration, default locations, and preferences. Use this reference to review field types, defaults, and an example configuration.

**Storage configuration fields**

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
  <td><strong>DISTRIBUTED_STORAGE_CONFIG</strong> (Required)</td>
  <td>Object</td>
  <td>Configuration for storage engine(s) to use in Project Quay. Each key represents an unique identifier for a storage engine. The value consists of a tuple of (key, value) forming an object describing the storage engine parameters. <strong>Default:</strong> <code>[]</code></td>
</tr>
<tr>
  <td><strong>DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS</strong> (Required)</td>
  <td>Array of string</td>
  <td>The list of storage engine(s) (by ID in <code>DISTRIBUTED_STORAGE_CONFIG</code>) whose images should be fully replicated, by default, to all other storage engines.</td>
</tr>
<tr>
  <td><strong>DISTRIBUTED_STORAGE_PREFERENCE</strong> (Required)</td>
  <td>Array of string</td>
  <td>The preferred storage engine(s) (by ID in <code>DISTRIBUTED_STORAGE_CONFIG</code>) to use. A preferred engine means it is first checked for pulling and images are pushed to it. <strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>MAXIMUM_LAYER_SIZE</strong> (Optional)</td>
  <td>String</td>
  <td>Maximum allowed size of an image layer. <strong>Pattern</strong>: <code>^[0-9]+(G|M)$</code> <strong>Example</strong>: <code>100G</code> <strong>Default:</strong> <code>20G</code></td>
</tr>
</tbody>
</table>


```yaml title="Storage configuration example"
DISTRIBUTED_STORAGE_CONFIG:
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
MAXIMUM_LAYER_SIZE: 100G
```

#### Local storage { #config-fields-storage-local }

You can configure Project Quay to use local filesystem storage for proof of concept deployments. Use this example to map registry data to the `datastorage` path in the container.

!!! warning

    Only use local storage when deploying a registry for *proof of concept* purposes. It is not intended for production purposes. When using local storage, you must map the registry to a local directory to the `datastorage` path in the container when starting the registry. For more information, see *Proof of Concept - Deploying Project Quay* in Additional resources.

```yaml title="Local storage example"
DISTRIBUTED_STORAGE_CONFIG:
  default:
    - LocalStorage
    - storage_path: /datastorage/registry
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
```

**Additional resources**

- [Proof of Concept - Deploying Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index)

#### Red Hat OpenShift Data Foundation { #config-fields-storage-noobaa }

You can configure Project Quay to use Red Hat OpenShift Data Foundation object storage by defining a `DISTRIBUTED_STORAGE_CONFIG` entry for the storage backend. Use this example as a starting point for required fields and optional tuning parameters.

The following YAML shows a sample configuration using an Red Hat OpenShift Data Foundation:

```yaml
DISTRIBUTED_STORAGE_CONFIG:
  rhocsStorage:
    - RHOCSStorage
    - access_key: <access_key_here>
      secret_key: <secret_key_here>
      bucket_name: <bucket_name>
      hostname: <hostname>
      is_secure: 'true'
      port: '443'
      storage_path: /datastorage/registry
      maximum_chunk_size_mb: 100
      server_side_assembly: true
```

where:

`DISTRIBUTED_STORAGE_CONFIG.rhocsStorage.maximum_chunk_size_mb`
:   Specifies the maximum chunk size, in MB, for the final copy. Defaults to `100`. Has no effect if `server_side_assembly` is set to `False`. This field is optional. The `RHOCSStorage` driver does not support `maximum_chunk_size_gb`.

`DISTRIBUTED_STORAGE_CONFIG.rhocsStorage.server_side_assembly`
:   Specifies whether Project Quay tries to use server-side assembly and the final chunked copy instead of client assembly. Defaults to `True`. This field is optional.

#### Ceph Object Gateway (RadosGW) storage example { #config-fields-storage-rados }

You can configure Project Quay to use Ceph Object Gateway (RadosGW) as an S3-compatible storage backend. Use this example to set required authentication fields and optional assembly settings.

!!! note

    RadosGW is an on-premises S3-compatible storage solution. It implements the S3 API and requires the same authentication fields, such as `access_key`, `secret_key`, and `bucket_name`.

The following YAML shows an example configuration using RadosGW.

```yaml title="RadosGW with general s3 access example"
DISTRIBUTED_STORAGE_CONFIG:
  radosGWStorage:
    - RadosGWStorage
    - access_key: <access_key_here>
      bucket_name: <bucket_name_here>
      hostname: <hostname_here>
      is_secure: true
      port: '443'
      secret_key: <secret_key_here>
      storage_path: /datastorage/registry
      maximum_chunk_size_mb: 100
      server_side_assembly: true
```

where:

`DISTRIBUTED_STORAGE_CONFIG.radosGWStorage`
:   Specifies general S3 access. Note that general S3 access is not strictly limited to Amazon Web Services (AWS) S3, and can be used with RadosGW or other storage services. For an example of general S3 access using the AWS S3 driver, see "AWS S3 storage".

`DISTRIBUTED_STORAGE_CONFIG.radosGWStorage.maximum_chunk_size_mb`
:   Specifies the maximum chunk size in MB for the final copy. Defaults to `100`. Has no effect if `server_side_assembly` is set to `False`. This field is optional. The `RadosGWStorage` driver does not support `maximum_chunk_size_gb`.

`DISTRIBUTED_STORAGE_CONFIG.radosGWStorage.server_side_assembly`
:   Specifies whether Project Quay tries to use server-side assembly and the final chunked copy instead of client assembly. Defaults to `True`. This field is optional.

**Additional resources**

- [Red Hat Ceph Storage](https://www.redhat.com/en/technologies/storage/ceph)
- [Ceph Object Gateway](https://www.ibm.com/docs/en/storage-ceph/8.0.0?topic=ceph-object-gateway)
- [AWS S3 storage](#config-fields-storage-aws)

#### Amazon Web Services storage backends { #supported-aws-storage-backends }

You can configure Project Quay to use AWS S3, STS, or CloudFront storage backends in `DISTRIBUTED_STORAGE_CONFIG`. Use these examples to set credentials, regions, and distribution settings for each backend.

Project Quay supports multiple Amazon Web Services (AWS) storage backends:

- **S3 storage**: Standard support for AWS S3 buckets that uses AWS’s native object storage service.
- **STS S3 storage**: Support for AWS Security Token Service (STS) to assume IAM roles, allowing for more secure S3 operations.
- **CloudFront S3 storage**: Integrates with AWS CloudFront to enable high-availability distribution of content while still using AWS S3 as the origin.

The following sections provide example YAML configurations and additional information about each AWS storage backend.

##### Amazon Web Services S3 storage { #config-fields-storage-aws }

Project Quay supports using AWS S3 as an object storage backend. AWS S3 is an object storage service designed for data availability, scalability, security, and performance. The following YAML shows an example configuration using AWS S3.

```yaml title="AWS S3 example"
# ...
DISTRIBUTED_STORAGE_CONFIG:
  default:
    - S3Storage
    - host: s3.us-east-2.amazonaws.com
      s3_access_key: ABCDEFGHIJKLMN
      s3_secret_key: OL3ABCDEFGHIJKLMN
      s3_bucket: quay_bucket
      s3_region: <region>
      storage_path: /datastorage/registry
      maximum_chunk_size_gb: 5
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
# ...
```

where:

`DISTRIBUTED_STORAGE_CONFIG.default`
:   Specifies the `S3Storage` storage driver for AWS S3 buckets. Note that this differs from general S3 access, where the RadosGW driver or other storage services can be used. For an example, see "Example B: Using RadosGW with general S3 access".

`DISTRIBUTED_STORAGE_CONFIG.default.s3_region`
:   Specifies the Amazon Web Services region. Defaults to `us-east-1`.

`DISTRIBUTED_STORAGE_CONFIG.default.maximum_chunk_size_gb`
:   Specifies the maximum chunk size, in GB, for multipart uploads. Defaults to `5`. AWS S3 enforces a hard limit of 5 GB per multipart upload part; setting a higher value causes S3 to reject upload parts. This field is optional and is supported by the `S3Storage` and `STSS3Storage` drivers.

##### Amazon Web Services STS S3 storage { #config-fields-storage-aws-sts }

AWS Security Token Service (STS) provides temporary, limited-privilege credentials for accessing AWS resources, improving security by avoiding the need to store long-term access keys. This is useful in environments such as OpenShift Container Platform where credentials can be rotated or managed through IAM roles.

The following YAML shows an example configuration for using AWS STS with Project Quay on OpenShift Container Platform configurations.

```yaml title="AWS STS S3 storage example"
# ...
DISTRIBUTED_STORAGE_CONFIG:
   default:
    - STSS3Storage
    - sts_role_arn: <role_arn>
      s3_bucket: <s3_bucket_name>
      storage_path: <storage_path>
      sts_user_access_key: <s3_user_access_key>
      sts_user_secret_key: <s3_user_secret_key>
      s3_region: <region>
      maximum_chunk_size_gb: 5
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
# ...
```

where:

`DISTRIBUTED_STORAGE_CONFIG.default.sts_role_arn`
:   Specifies the unique Amazon Resource Name (ARN).

`DISTRIBUTED_STORAGE_CONFIG.default.sts_user_access_key`
:   Specifies the generated AWS S3 user access key.

`DISTRIBUTED_STORAGE_CONFIG.default.sts_user_secret_key`
:   Specifies the generated AWS S3 user secret key.

`DISTRIBUTED_STORAGE_CONFIG.default.s3_region`
:   Specifies the Amazon Web Services region. Defaults to `us-east-1`.

`DISTRIBUTED_STORAGE_CONFIG.default.maximum_chunk_size_gb`
:   Specifies the maximum chunk size, in GB, for multipart uploads. Defaults to `5`. AWS S3 enforces a hard limit of 5 GB per multipart upload part; setting a higher value causes S3 to reject upload parts. This field is optional.

##### AWS CloudFront storage { #aws-cloudfront-storage-example }

AWS CloudFront is a content delivery network (CDN) service that caches and distributes content closer to users for improved performance and lower latency. Project Quay supports CloudFront through the `CloudFrontedS3Storage` driver, which enables secure, signed access to S3 buckets via CloudFront distributions.

Use the following example when configuring AWS CloudFront for your Project Quay deployment.

!!! note

    - When configuring AWS CloudFront storage, the following conditions must be met for proper use with Project Quay:

        - You must set an **Origin path** that is consistent with Project Quay’s storage path as defined in your `config.yaml` file. Failure to meet this requirement results in a `403` error when pulling an image.
        - You must configure a **Bucket policy** and a **Cross-origin resource sharing (CORS)** policy.

```yaml title="Cloudfront S3 example YAML"
DISTRIBUTED_STORAGE_CONFIG:
    default:
      - CloudFrontedS3Storage
      - cloudfront_distribution_domain: <CLOUDFRONT_DISTRIBUTION_DOMAIN>
        cloudfront_key_id: <CLOUDFRONT_KEY_ID>
        cloudfront_privatekey_filename: <CLOUDFRONT_PRIVATE_KEY_FILENAME>
        host: <S3_HOST>
        s3_access_key: <S3_ACCESS_KEY>
        s3_bucket: <S3_BUCKET_NAME>
        s3_secret_key: <S3_SECRET_KEY>
        storage_path: <STORAGE_PATH>
        s3_region: <S3_REGION>
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS:
  - default
DISTRIBUTED_STORAGE_PREFERENCE:
  - default
```

```json title="Bucket policy example"
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "AWS": "arn:aws:iam::<AWS_ACCOUNT_ID>:user/CloudFront Origin Access Identity <CLOUDFRONT_OAI_ID>"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::<S3_BUCKET_NAME>/*"
        },
        {
            "Effect": "Allow",
            "Principal": {
                "AWS": "arn:aws:iam::<AWS_ACCOUNT_ID>:user/CloudFront Origin Access Identity <CLOUDFRONT_OAI_ID>"
            },
            "Action": "s3:ListBucket",
            "Resource": "arn:aws:s3:::<S3_BUCKET_NAME>"
        }
    ]
}
```

- `<AWS_ACCOUNT_ID>` is the identifier, or account ID, of the AWS account that owns the CloudFront OAI and S3 bucket.
- `<CLOUDFRONT_OAI_ID>` is the CloudFront Origin Access Identity (OAI) that accesses the S3 bucket.
- `arn:aws:s3:::<S3_BUCKET_NAME>` specifies that CloudFront can access the specified bucket in the S3 bucket.

**Additional resources**

- [Origin path](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/distribution-web-values-specify.html#DownloadDistValuesOriginPath)
- [Bucket policy](https://docs.aws.amazon.com/whitepapers/latest/secure-content-delivery-amazon-cloudfront/s3-origin-with-cloudfront.html)
- [Cross-origin resource sharing (CORS)](https://docs.aws.amazon.com/AmazonS3/latest/userguide/cors.html)
- [Example B: Using RadosGW with general S3 access](#config-fields-storage-rados)

#### Google Cloud Storage { #config-fields-storage-gcp }

You can configure Project Quay to use Google Cloud Storage (GCS) as an object storage backend. Use this example to set bucket credentials and optional connection timeout settings.

```yaml title="Google Cloud Storage example"
DISTRIBUTED_STORAGE_CONFIG:
    googleCloudStorage:
        - GoogleCloudStorage
        - access_key: <access_key>
          bucket_name: <bucket_name>
          secret_key: <secret_key>
          storage_path: /datastorage/registry
          boto_timeout: 120
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - googleCloudStorage
```

`DISTRIBUTED_STORAGE_CONFIG.googleCloudStorage.boto_timeout`
:   Specifies the time, in seconds, until a timeout exception is thrown when attempting to read from a connection. The default is `60` seconds. Also encompasses the time, in seconds, until a timeout exception is thrown when attempting to make a connection. The default is `60` seconds. This field is optional.

#### Microsoft Azure Blob Storage { #config-fields-storage-azure }

You can configure Project Quay to use Microsoft Azure Blob Storage as an object storage backend. Use this example to set account credentials, container details, and optional government cloud endpoints.

```yaml title="Microsoft Azure Blob Storage example"
DISTRIBUTED_STORAGE_CONFIG:
  azureStorage:
    - AzureStorage
    - azure_account_name: <azure_account_name>
      azure_container: <azure_container_name>
      storage_path: /datastorage/registry
      azure_account_key: <azure_account_key>
      sas_token: some/path/
      endpoint_url: https://[account-name].blob.core.usgovcloudapi.net
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - azureStorage
```

`DISTRIBUTED_STORAGE_CONFIG.azureStorage.endpoint_url`
:   Specifies the endpoint URL for Azure storage. This parameter is optional and can be used with Microsoft Azure Government (MAG) endpoints. If left blank, the `endpoint_url` connects to the normal Azure region.

You must use the Primary endpoint of your MAG Blob service. Using the Secondary endpoint of your MAG Blob service results in the following error: `AuthenticationErrorDetail:Cannot find the claimed account when trying to GetProperties for the account whusc8-secondary`.

**Additional resources**

- [Microsoft Azure Blob Storage](https://azure.microsoft.com/en-us/products/storage/blobs)

#### Swift object storage { #config-fields-storage-swift }

You can configure Project Quay to use Red Hat OpenStack Platform (RHOSP) Swift object storage as a backend. Use this example to set authentication credentials, container details, and tenant options.

```yaml title="Swift object storage example"
DISTRIBUTED_STORAGE_CONFIG:
  swiftStorage:
    - SwiftStorage
    - swift_user: <swift_username>
      swift_password: <swift_password>
      swift_container: <swift_container>
      auth_url: https://example.org/swift/v1/quay
      auth_version: 3
      os_options:
        tenant_id: <osp_tenant_id>
        user_domain_name: <osp_domain_name>
      ca_cert_path: /conf/stack/swift.cert
      storage_path: /datastorage/registry
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - swiftStorage
```

**Additional resources**

- [Red Hat OpenStack Platform (RHOSP) Object Storage service](https://docs.redhat.com/en/documentation/red_hat_openstack_platform/17.1/html/configuring_persistent_storage/assembly_swift-configuring-the-object-storage-service_cinder-advanced)

#### Nutanix Objects Storage { #config-fields-nutanix }

You can configure Project Quay to use Nutanix Objects Storage as an object storage backend. Use this example to set credentials, bucket details, and connection options for private cloud infrastructure.

```yaml title="Nutanix Objects Storage example"
DISTRIBUTED_STORAGE_CONFIG:
  nutanixStorage: # storage config name
    - RadosGWStorage # actual driver
    - access_key: <access_key>
      secret_key: <secret_key>
      bucket_name: <bucket_name>
      hostname: <hostname>
      is_secure: 'true'
      port: '443'
      storage_path: /datastorage/registry
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE: # must contain name of the storage config
    - nutanixStorage
```

**Additional resources**

- [Nutanix Objects Storage](https://www.nutanix.com/products/objects)

#### IBM Cloud Object Storage { #config-fields-ibmcloudstorage }

You can configure Project Quay to use IBM Cloud Object Storage as an object storage backend. Use this example to set credentials, bucket details, and optional chunk size parameters.

```yaml title="IBM Cloud Object Storage"
DISTRIBUTED_STORAGE_CONFIG:
  default:
  - IBMCloudStorage # actual driver
  - access_key: <access_key> # parameters
    secret_key: <secret_key>
    bucket_name: <bucket_name>
    hostname: <hostname>
    is_secure: 'true'
    port: '443'
    storage_path: /datastorage/registry
    maximum_chunk_size_mb: 100
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS:
- default
DISTRIBUTED_STORAGE_PREFERENCE:
- default
```

where:

`DISTRIBUTED_STORAGE_CONFIG.default.maximum_chunk_size_mb`
:   Specifies the maximum chunk size, in MB. Defaults to `100`. This field is optional. The `IBMCloudStorage` driver does not support `maximum_chunk_size_gb`.

**Additional resources**

- [IBM Cloud Object Storage](https://www.ibm.com/products/cloud-object-storage)
- [Red Hat Support](https://access.redhat.com/support)

#### NetApp ONTAP S3 object storage { #config-fields-netapp-ontap }

You can configure Project Quay to use NetApp ONTAP S3 as an object storage backend. Use this example to set credentials, bucket details, and connection options.

```yaml title="Netapp ONTAP S3 example"
DISTRIBUTED_STORAGE_CONFIG:
  local_us:
  - RadosGWStorage
  - access_key: <access_key>
    bucket_name: <bucket_name>
    hostname: <host_url_address>
    is_secure: true
    port: <port>
    secret_key: <secret_key>
    storage_path: /datastorage/registry
    signature_version: v4
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS:
- local_us
DISTRIBUTED_STORAGE_PREFERENCE:
- local_us
```

**Additional resources**

- [NetApp ONTAP S3](https://docs.netapp.com/us-en/ontap/object-storage-management)

#### Hitachi Content Platform object storage { #config-fields-hcp }

You can configure Project Quay to use Hitachi Content Platform (HCP) as an object storage backend. Use this example to set credentials, bucket details, and connection options.

```yaml title="HCP storage configuration example"
DISTRIBUTED_STORAGE_CONFIG:
  hcp_us:
  - RadosGWStorage
  - access_key: <access_key>
    bucket_name: <bucket_name>
    hostname: <hitachi_hostname_example>
    is_secure: true
    secret_key: <secret_key>
    storage_path: /datastorage/registry
    signature_version: v4
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS:
- hcp_us
DISTRIBUTED_STORAGE_PREFERENCE:
- hcp_us
```

**Additional resources**

- [Hitachi Content Platform (HCP)](https://www.hitachivantara.com/en-us/products/storage-platforms/object-storage)

### Redis configuration fields { #config-fields-redis }

Redis is used by Project Quay to support backend tasks and services, such as build triggers and notifications. There are configuration types related to Redis: build logs and user events. The following sections detail the configuration fields available for each type.

#### Build logs { #config-fields-redis-build-logs }

Project Quay uses Redis to temporarily store build logs before they are accessed through the user interface or API. Use this reference to configure Redis connection settings for build log caching.

**Build logs configuration fields**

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
  <td><strong>BUILDLOGS_REDIS</strong> (Required)</td>
  <td>Object</td>
  <td>Redis connection details for build logs caching.</td>
</tr>
<tr>
  <td><strong>.host</strong> (Required)</td>
  <td>String</td>
  <td>The hostname at which Redis is accessible. <strong>Example:</strong> <code>quay-server.example.com</code></td>
</tr>
<tr>
  <td><strong>.port</strong> (Required)</td>
  <td>Number</td>
  <td>The port at which Redis is accessible. <strong>Example:</strong> <code>6379</code></td>
</tr>
<tr>
  <td><strong>.password</strong></td>
  <td>String</td>
  <td>The password to connect to the Redis instance. <strong>Example:</strong> <code>strongpassword</code></td>
</tr>
<tr>
  <td><strong>.ssl</strong> (Optional)</td>
  <td>Boolean</td>
  <td>Whether to enable TLS communication between Redis and Quay. Defaults to false.</td>
</tr>
</tbody>
</table>


```yaml title="Build logs configuration example"
# ...
BUILDLOGS_REDIS:
  host: <quay-server.example.com>
  password: <example_password>
  port: 6379
  ssl: true
# ...
```

If your deployment uses Azure Cache for Redis and `ssl` is set to `True`, the port defaults to `6380`.

#### User events { #user-event-fields-redis }

User events record activity in Project Quay and store it in Redis for access through the API or web interface. Use these fields to configure the Redis connection for user event handling.

**User events config**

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
  <td><strong>USER_EVENTS_REDIS</strong> (Required)</td>
  <td>Object</td>
  <td>Redis connection details for user event handling.</td>
</tr>
<tr>
  <td><strong>.host</strong> (Required)</td>
  <td>String</td>
  <td>The hostname at which Redis is accessible. <strong>Example:</strong> <code>quay-server.example.com</code>.</td>
</tr>
<tr>
  <td><strong>.port</strong> (Required)</td>
  <td>Number</td>
  <td>The port at which Redis is accessible. <strong>Example:</strong> <code>6379</code>.</td>
</tr>
<tr>
  <td><strong>.password</strong></td>
  <td>String</td>
  <td>The password to connect to the Redis instance. <strong>Example:</strong> <code>strongpassword</code>.</td>
</tr>
<tr>
  <td><strong>.ssl</strong></td>
  <td>Boolean</td>
  <td>Whether to enable TLS communication between Redis and Quay. Defaults to false.</td>
</tr>
<tr>
  <td><strong>.ssl_keyfile</strong> (Optional)</td>
  <td>String</td>
  <td>The key database file that contains the client certificate key. <strong>Example:</strong> <code>ssl_keyfile: /path/to/server/privatekey.pem</code>.</td>
</tr>
<tr>
  <td><strong>.ssl_certfile</strong> (Optional)</td>
  <td>String</td>
  <td>The file path of the SSL certificate. <strong>Example:</strong> <code>ssl_certfile: /path/to/server/certificate.pem</code>.</td>
</tr>
<tr>
  <td><strong>.ssl_cert_reqs</strong> (Optional)</td>
  <td>String</td>
  <td>The certificate validation level to use during the SSL/TLS handshake. <strong>Example:</strong> <code>ssl_cert_reqs: CERT_REQUIRED</code>.</td>
</tr>
<tr>
  <td><strong>.ssl_ca_certs</strong> (Optional)</td>
  <td>String</td>
  <td>The path to a file containing trusted CA certificates. <strong>Example:</strong> <code>ssl_ca_certs: /path/to/ca_certs.pem</code>.</td>
</tr>
<tr>
  <td><strong>.ssl_ca_data</strong> (Optional)</td>
  <td>String</td>
  <td>A string that contains trusted CA certificates in PEM format. <strong>Example:</strong> <code>ssl_ca_data: &lt;certificate&gt;</code>.</td>
</tr>
<tr>
  <td><strong>.ssl_check_hostname</strong> (Optional)</td>
  <td>Boolean</td>
  <td>Whether the client checks that the hostname in the server SSL/TLS certificate matches the hostname of the server it connects to. <strong>Example:</strong> <code>ssl_check_hostname: true</code>.</td>
</tr>
</tbody>
</table>


```yaml title="Redis user events example"
# ...
USER_EVENTS_REDIS:
  host: <quay-redis.example.com>
  port: 6379
  password: <example_password>
  ssl: true
  ssl_keyfile: /etc/ssl/private/redis-client.key
  ssl_certfile: /etc/ssl/certs/redis-client.crt
  ssl_cert_reqs: <required_certificate>
  ssl_ca_certs: /etc/ssl/certs/ca-bundle.crt
  ssl_check_hostname: true
# ...
```

## Automation configuration options { #config-preconfigure-automation-intro }

Project Quay supports various mechanisms for automating deployment and configuration, which allows the integration of Project Quay into GitOps and CI/CD pipelines. By defining these options and leveraging the API, Project Quay can be initialized and managed without using the UI.

!!! note

    Because the Project Quay Operator manages the `config.yaml` file through the `configBundleSecret` custom resource (CR), pre-configuring Project Quay on OpenShift Container Platform requires an administrator to manually create a valid `config.yaml` file with the desired configuration. This file must then be bundled into a new Kubernetes Secret and used to replace the default `configBundleSecret` CR referenced by the `QuayRegistry` CR. This allows Project Quay on OpenShift Container Platform to be deployed in a fully automated manner, bypassing the web-based configuration UI. For more information, see "Modifying the QuayRegistry CR after deployment" in Additional resources.

    For on-premise Project Quay deployments, pre-configuration is done by manually creating a valid `config.yaml` file and then deploying the registry.

Automation options are ideal for environments that require declarative Project Quay deployments, such as disconnected or air-gapped clusters.

**Additional resources**

- [Modify Red Hat Quay configuration on OpenShift Container Platform](#modifying-quayregistry-cr-after-deployment)
- [Project Quay API guide](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index)
- [Project Quay API reference](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_reference/index)

### Pre-configuration options for automation { #config-preconfigure-automation }

Project Quay provides configuration options that enable registry administrators to automate early setup tasks and API accessibility. These options are useful for new deployments and controlling how API calls can be made. 

The following options support automation and administrative control.

**Automation configuration fields**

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
  <td><strong>FEATURE_USER_INITIALIZE</strong></td>
  <td>Boolean</td>
  <td>Enables initial user bootstrapping in a newly deployed Project Quay registry. When this field is set to <code>True</code> in the <code>config.yaml</code> file prior to deployment, it allows an administrator to create the first user by calling the <code>api/v1/user/initialize</code> endpoint.</td>
</tr>
<tr>
  <td><strong>BROWSER_API_CALLS_XHR_ONLY</strong></td>
  <td>Boolean</td>
  <td>Controls whether the registry API only accepts calls from browsers. To allow general browser-based access to the API, administrators must set this field to <code>False</code>. If set to <code>True</code>, API calls are blocked, preventing both administrators and users from interacting with the API.</td>
</tr>
<tr>
  <td><strong>SUPER_USERS</strong></td>
  <td>String</td>
  <td>Defines a list of administrative users, or superusers, who have full privileges and unrestricted access to the registry. Project Quay administrators should configure <code>SUPER_USERS</code> in the <code>config.yaml</code> before deployment to ensure immediate administrative access without requiring a redeploy. Setting this field post-deployment requires restarting the registry to take effect.</td>
</tr>
<tr>
  <td><strong>FEATURE_USER_CREATION</strong></td>
  <td>Boolean</td>
  <td>Relegates the creation of new users to only superusers when this field is set to <code>False</code>. This setting is useful in controlled environments where user access must be provisioned manually by administrators.</td>
</tr>
</tbody>
</table>


!!! note

    Unlike all other registry API calls that require an OAuth 2 access token generated by an OAuth application in an existing organization, the `api/v1/user/initialize` endpoint does not require authentication. For more information about OAuth 2 access tokens, see "Project Quay API guide" in Additional resources.

The following YAML shows you the suggested configuration for automation:

```yaml title="Suggested configuration for automation"
# ...
FEATURE_USER_INITIALIZE: true
BROWSER_API_CALLS_XHR_ONLY: false
SUPER_USERS:
- quayadmin
FEATURE_USER_CREATION: false
# ...
```

**Additional resources**

- [OAuth 2 access token overview](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#token-overview)
- [Project Quay API guide](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index)

## Component and feature configuration fields { #config-fields-optional-intro }

The Component and Feature Configuration section describes the configurable fields available for fine-tuning Project Quay across its various subsystems. These fields allow administrators to customize registry behavior, enable or disable specific features, and integrate with external services and infrastructure. While not required for a basic deployment, these options support advanced use cases related to security, automation, scalability, compliance, and performance.

### Core configuration overview { #config-fields-core }

The following core configuration fields set the registry hostname, protocol, authentication, and other fundamental Project Quay behavior.

#### Registry branding and identity fields { #config-fields-basic }

Customize registry branding, contact information, and footer links that appear in the Project Quay user interface.

The following configuration fields allow you to modify the branding, identity, and contact information displayed in your Project Quay deployment. With these fields, you can customize how the registry appears to users by specifying titles, headers, footers, and organizational contact links shown throughout the UI.

!!! note

    Some of the following fields are not available on the Project Quay v2 UI.

**Registry branding and identity configuration fields**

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
  <td><strong>REGISTRY_TITLE</strong></td>
  <td>String</td>
  <td>If specified, the long-form title for the registry. Displayed in frontend of your Project Quay deployment, for example, at the sign in page of your organization. Should not exceed 35 characters. <strong>Default:</strong> <code>Red Hat Quay</code></td>
</tr>
<tr>
  <td><strong>REGISTRY_TITLE_SHORT</strong></td>
  <td>String</td>
  <td>If specified, the short-form title for the registry. Title is displayed on various pages of your organization, for example, as the title of the tutorial on your organization's <strong>Tutorial</strong> page. <strong>Default:</strong> <code>Red Hat Quay</code></td>
</tr>
<tr>
  <td><strong>CONTACT_INFO</strong></td>
  <td>Array of String</td>
  <td>If specified, contact information to display on the contact page. If only a single piece of contact information is specified, the contact footer will link directly.</td>
</tr>
<tr>
  <td><strong>[0]</strong></td>
  <td>String</td>
  <td>Adds a link to send an e-mail. <strong>Pattern:</strong> <code>^mailto:(.)+$</code> <strong>Example:</strong> <code>mailto:support@quay.io</code></td>
</tr>
<tr>
  <td><strong>[1]</strong></td>
  <td>String</td>
  <td>Adds a link to visit an IRC chat room. <strong>Pattern:</strong> <code>^irc://(.)+$</code> <strong>Example:</strong> <code>irc://chat.freenode.net:6665/quay</code></td>
</tr>
<tr>
  <td><strong>[2]</strong></td>
  <td>String</td>
  <td>Adds a link to call a phone number. <strong>Pattern:</strong> <code>^tel:(.)+$</code> <strong>Example:</strong> <code>tel:+1-888-930-3475</code></td>
</tr>
<tr>
  <td><strong>[3]</strong></td>
  <td>String</td>
  <td>Adds a link to a defined URL. <strong>Pattern:</strong> <code>^http(s)?://(.)+$</code> <strong>Example:</strong> <code>https://twitter.com/quayio</code></td>
</tr>
</tbody>
</table>


**Branding configuration fields**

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
  <td><strong>BRANDING</strong></td>
  <td>Object</td>
  <td>Custom branding for logos and URLs in the Project Quay UI.</td>
</tr>
<tr>
  <td><strong>.logo</strong> (Required)</td>
  <td>String</td>
  <td>Main logo image URL. The header logo defaults to 205x30 PX. The form logo on the Project Quay sign in screen of the web UI defaults to 356.5x39.7 PX. <strong>Example:</strong> <code>/static/img/quay-horizontal-color.svg</code></td>
</tr>
<tr>
  <td><strong>.footer_img</strong></td>
  <td>String</td>
  <td>Logo for UI footer. Defaults to 144x34 PX. <strong>Example:</strong> <code>/static/img/RedHat.svg</code></td>
</tr>
<tr>
  <td><strong>.footer_url</strong></td>
  <td>String</td>
  <td>Link for footer image. <strong>Example:</strong> <code>https://redhat.com</code></td>
</tr>
</tbody>
</table>


**Footer links configuration fields**

| Field                     | Type   | Description                                                                          |
| ------------------------- | ------ | ------------------------------------------------------------------------------------ |
| **FOOTER_LINKS**          | Object | Enable customization of footer links in Project Quay’s UI for on-prem installations. |
| **.TERMS_OF_SERVICE_URL** | String | Custom terms of service for on-prem installations. **Example:** `https://index.hr`   |
| **.PRIVACY_POLICY_URL**   | String | Custom privacy policy for on-prem installations. **Example:** `https://example.hr`   |
| **.SECURITY_URL**         | String | Custom security page for on-prem installations. **Example:** `https://example.hr`    |
| **.ABOUT_URL**            | String | Custom about page for on-prem installations. **Example:** `https://example.hr`       |

```yaml title="Registry branding and identity example YAML"
# ...
REGISTRY_TITLE: "Example Container Registry"
REGISTRY_TITLE_SHORT: "Example Quay"
CONTACT_INFO:
  - mailto:support@example.io
  - irc://chat.freenode.net:6665/examplequay
  - tel:+1-800-555-1234
  - https://support.example.io
BRANDING:
    logo: https://www.mend.io/wp-content/media/2020/03/5-tips_small.jpg
    footer_img: https://www.mend.io/wp-content/media/2020/03/5-tips_small.jpg
    footer_url: https://opensourceworld.org/
FOOTER_LINKS:
  "TERMS_OF_SERVICE_URL": "https://www.index.hr"
  "PRIVACY_POLICY_URL": "https://www.example.hr"
  "SECURITY_URL": "https://www.example.hr"
  "ABOUT_URL": "https://www.example.hr"
# ...
```

#### SSL/TLS configuration fields { #config-fields-ssl }

Configure SSL/TLS settings, hostname, cipher suites, and session cookie security for Project Quay.

**SSL configuration fields**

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
  <td><strong>PREFERRED_URL_SCHEME</strong></td>
  <td>String</td>
  <td>One of <code>http</code> or <code>https</code>. Note that users only set their <code>PREFERRED_URL_SCHEME</code> to <code>http</code> when there is no TLS encryption in the communication path from the client to Quay. Users must set their <code>PREFERRED_URL_SCHEME</code>to <code>https</code> when using a TLS-terminating load balancer, a reverse proxy (for example, Nginx), or when using Quay with custom SSL certificates directly. In most cases, the <code>PREFERRED_URL_SCHEME</code> should be <code>https</code>. <strong>Default:</strong> <code>http</code></td>
</tr>
<tr>
  <td><strong>SERVER_HOSTNAME</strong> (Required)</td>
  <td>String</td>
  <td>The URL at which Project Quay is accessible, without the scheme <strong>Example:</strong> <code>quay-server.example.com</code></td>
</tr>
<tr>
  <td><strong>SSL_CIPHERS</strong></td>
  <td>Array of String</td>
  <td>If specified, the nginx-defined list of SSL ciphers to enabled and disabled <strong>Example:</strong> [<code>ECDHE-RSA-AES128-GCM-SHA256</code>, <code>ECDHE-ECDSA-AES128-GCM-SHA256</code>, <code>ECDHE-RSA-AES256-GCM-SHA384</code>, <code>ECDHE-ECDSA-AES256-GCM-SHA384</code>, <code>DHE-RSA-AES128-GCM-SHA256</code>, <code>DHE-DSS-AES128-GCM-SHA256</code>, <code>kEDH+AESGCM</code>, <code>ECDHE-RSA-AES128-SHA256</code>, <code>ECDHE-ECDSA-AES128-SHA256</code>, <code>ECDHE-RSA-AES128-SHA</code>, <code>ECDHE-ECDSA-AES128-SHA</code>, <code>ECDHE-RSA-AES256-SHA384</code>, <code>ECDHE-ECDSA-AES256-SHA384</code>, <code>ECDHE-RSA-AES256-SHA</code>, <code>ECDHE-ECDSA-AES256-SHA</code>, <code>DHE-RSA-AES128-SHA256</code>, <code>DHE-RSA-AES128-SHA</code>, <code>DHE-DSS-AES128-SHA256</code>, <code>DHE-RSA-AES256-SHA256</code>, <code>DHE-DSS-AES256-SHA</code>, <code>DHE-DSS-AES256-SHA</code>, <code>AES128-GCM-SHA256</code>, <code>AES256-GCM-SHA384</code>, <code>AES128-SHA256</code>, <code>AES256-SHA256</code>, <code>AES128-SHA</code>, <code>AES256-SHA</code>, <code>AES</code>, <code>!3DES"</code>, <code>!aNULL</code>, <code>!eNULL</code>, <code>!EXPORT</code>, <code>DES</code>, <code>!RC4</code>, <code>MD5</code>, <code>!PSK</code>, <code>!aECDH</code>, <code>!EDH-DSS-DES-CBC3-SHA</code>, <code>!EDH-RSA-DES-CBC3-SHA</code>, <code>!KRB5-DES-CBC3-SHA</code>]</td>
</tr>
<tr>
  <td><strong>SSL_PROTOCOLS</strong></td>
  <td>Array of String</td>
  <td>If specified, nginx is configured to enabled a list of SSL protocols defined in the list. Removing an SSL protocol from the list disables the protocol during Project Quay startup. <strong>Example:</strong> <code>['TLSv1','TLSv1.1','TLSv1.2', </code>TLSv1.3<code>]</code></td>
</tr>
<tr>
  <td><strong>SESSION_COOKIE_SECURE</strong></td>
  <td>Boolean</td>
  <td>Whether the <code>secure</code> property should be set on session cookies <strong>Default:</strong> False <strong>Recommendation:</strong> Set to True for all installations using SSL</td>
</tr>
<tr>
  <td><strong>EXTERNAL_TLS_TERMINATION</strong></td>
  <td>Boolean</td>
  <td>Set to <code>True</code> if TLS is supported, but terminated at a layer before Quay. Set to <code>False</code> when Quay is running with its own SSL certificates and receiving TLS traffic directly.</td>
</tr>
</tbody>
</table>


```yaml title="SSL configuration example YAML"
# ...
PREFERRED_URL_SCHEME: https
SERVER_HOSTNAME: quay-server.example.com
SSL_CIPHERS:
  - ECDHE-RSA-AES128-GCM-SHA256
SSL_PROTOCOLS:
  - TLSv1.3
SESSION_COOKIE_SECURE: true
EXTERNAL_TLS_TERMINATION: true
# ...
```

<a name="additional-resources"></a>**Additional resources**

- [SSL and TLS for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#ssl-tls-quay-overview)

#### IPv6 configuration field { #config-fields-ipv6 }

Use the `FEATURE_LISTEN_IP_VERSION` field to configure whether Project Quay listens on IPv4, IPv6, or dual-stack networks.

You can use the `FEATURE_LISTEN_IP_VERSION` configuration field to specify which IP protocol family Project Quay should listen on: IPv4, IPv6, or both (dual-stack). This field is critical in environments where the registry must operate on IPv6-only or dual-stack networks.

**IPv6 configuration field**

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
  <td><strong>FEATURE_LISTEN_IP_VERSION</strong></td>
  <td>String</td>
  <td>Enables IPv4, IPv6, or dual-stack protocol family. This configuration field must be properly set, otherwise Project Quay fails to start. <strong>Default:</strong> <code>IPv4</code> <strong>Additional configurations:</strong> <code>IPv6</code>, <code>dual-stack</code></td>
</tr>
</tbody>
</table>


```yaml title="IPv6 example YAML"
# ...
FEATURE_LISTEN_IP_VERSION: dual-stack
# ...
```

**Additional resources**

- [Deploying IPv6 on Project Quay on OpenShift Container Platform](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#proc_manage-ipv6-dual-stack)
- [IPv6 and dual-stack deployments](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#proc_manage-ipv6-dual-stack)

#### Logging and debugging variables { #config-debug-variables }

Configure logging, debugging, and health check variables for troubleshooting Project Quay.

The following variables control how Project Quay logs events, exposes debugging information, and interacts with system health checks. These settings are useful for troubleshooting and monitoring your registry

**Logging and debug configuration variables**

<table>
<thead>
<tr>
  <th>Variable</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>DEBUGLOG</strong></td>
  <td>Boolean</td>
  <td>Whether to enable or disable debug logs.</td>
</tr>
<tr>
  <td><strong>USERS_DEBUG</strong></td>
  <td>Integer. Either <code>0</code> or <code>1</code>.</td>
  <td>Used to debug LDAP operations in clear text, including passwords. Must be used with <code>DEBUGLOG=TRUE</code>.<br><br>[IMPORTANT] ==== Setting <code>USERS_DEBUG=1</code> exposes credentials in clear text. This variable should be removed from the Project Quay deployment after debugging. The log file that is generated with this environment variable should be scrutinized, and passwords should be removed before sending to other users. Use with caution. ====</td>
</tr>
<tr>
  <td><strong>ALLOW_PULLS_WITHOUT_STRICT_LOGGING</strong></td>
  <td>Boolean</td>
  <td>If true, pulls will still succeed even if the pull audit log entry cannot be written . This is useful if the database is in a read-only state and it is desired for pulls to continue during that time. <strong>Default:</strong>  False</td>
</tr>
<tr>
  <td><strong>ENABLE_HEALTH_DEBUG_SECRET</strong></td>
  <td>String</td>
  <td>If specified, a secret that can be given to health endpoints to see full debug info when not authenticated as a superuser</td>
</tr>
<tr>
  <td><strong>HEALTH_CHECKER</strong></td>
  <td>String</td>
  <td>The configured health check <strong>Example:</strong> <code>('RDSAwareHealthCheck', {'access_key': 'foo', 'secret_key': 'bar'})</code></td>
</tr>
<tr>
  <td><strong>FEATURE_AGGREGATED_LOG_COUNT_RETRIEVAL</strong></td>
  <td>Boolean</td>
  <td>Whether to allow retrieval of aggregated log counts <strong>Default:</strong> True</td>
</tr>
</tbody>
</table>


```yaml title="Logging and debugging example YAML"
#...
DEBUGLOG: true
USERS_DEBUG: 1
ALLOW_PULLS_WITHOUT_STRICT_LOGGING: "true"
ENABLE_HEALTH_DEBUG_SECRET: "<secret_value>"
HEALTH_CHECKER: "('RDSAwareHealthCheck', {'access_key': 'foo', 'secret_key': 'bar'})"
FEATURE_AGGREGATED_LOG_COUNT_RETRIEVAL: true
# ...
```

**Additional resources**

- [Troubleshooting Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/troubleshooting_red_hat_quay/index)

#### Registry state and system behavior configuration fields { #config-fields-registry-state }

The following configuration fields control Project Quay registry operational state, including read-only mode and webhook hostname restrictions.

**Registry state and system behavior configuration fields**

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
  <td><strong>REGISTRY_STATE</strong></td>
  <td>String</td>
  <td>The state of the registry. <strong>Values:</strong> <code>normal</code> or <code>read-only</code></td>
</tr>
<tr>
  <td><strong>WEBHOOK_HOSTNAME_BLACKLIST</strong></td>
  <td>Array of String</td>
  <td>The set of hostnames to disallow from webhooks when validating, beyond localhost</td>
</tr>
</tbody>
</table>


```yaml title="Registry state and system behavior example YAML"
# ...
REGISTRY_STATE: normal 
WEBHOOK_HOSTNAME_BLACKLIST:
  - "169.254.169.254"
  - "internal.example.com"
  - "127.0.0.2"
# ...
```

**Additional resources**

- [Enabling read-only mode for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#optional-enabling-read-only-mode-backup-restore-standalone)

#### Storage health check configuration fields { #config-fields-health-check }

The following configuration fields control how Project Quay validates storage engine availability during health checks. These fields allow you to tune the `GET /health/instance` and `GET /health/endtoend` endpoints for geo-replicated deployments and Kubernetes liveness probes.

**Storage health check configuration fields**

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
  <td><strong>HEALTH_CHECKER_INSTANCE_CHECK_PREFERRED_STORAGE</strong> (Optional)</td>
  <td>Boolean</td>
  <td>When set to <code>true</code>, the <code>/health/instance</code> endpoint includes a <code>preferred_storage</code> check that validates the first preferred storage engine. The endpoint returns <code>503</code> if the preferred storage is unavailable, which causes Kubernetes to remove the pod from load balancing. Automatically skipped when the registry is in readonly mode.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>DISTRIBUTED_STORAGE_VALIDATE_ENDTOEND</strong> (Optional)</td>
  <td>Boolean</td>
  <td>When set to <code>true</code>, the <code>/health/endtoend</code> endpoint validates <strong>all</strong> configured storage engines instead of only the preferred engine. Recommended for geo-replicated environments to detect partial storage failures across sites. See also <code>DISTRIBUTED_STORAGE_REQUIRES_ALL_AVAILABLE</code>.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>DISTRIBUTED_STORAGE_REQUIRES_ALL_AVAILABLE</strong> (Optional)</td>
  <td>Boolean</td>
  <td>When set to <code>true</code>, the <code>/health/endtoend</code> health check returns <code>503</code> if any single storage engine is unavailable. When <code>false</code>, <code>503</code> is returned only if all storage engines fail simultaneously, allowing the registry to remain operational during partial outages. Only takes effect when <code>DISTRIBUTED_STORAGE_VALIDATE_ENDTOEND</code> is <code>true</code>.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="Storage health check configuration example YAML"
# ...
# Add preferred_storage check to /health/instance (recommended for Kubernetes liveness probes)
HEALTH_CHECKER_INSTANCE_CHECK_PREFERRED_STORAGE: true

# Validate all storage engines on /health/endtoend (recommended for geo-replication)
DISTRIBUTED_STORAGE_VALIDATE_ENDTOEND: true

# false = return 503 only when ALL engines fail (tolerate partial outages)
# true  = return 503 if ANY single engine is unavailable
DISTRIBUTED_STORAGE_REQUIRES_ALL_AVAILABLE: false
# ...
```

### User Experience and Interface { #config-fields-ui-ux }

The following fields configure how users interact with the UI, including branding, pagination, browser behavior, and accessibility options like recaptcha. This also covers user-facing performance and display settings.

#### Web UI and user experience configuration fields { #config-fields-web-ui }

The following configuration fields control the behavior and appearance of the Project Quay web interface and overall user experience. Options in this section allow administrators to customize login behavior, avatar display, user autocomplete, session handling, and catalog visibility.

**Web UI and UX configuration fields**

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
  <td><strong>AVATAR_KIND</strong></td>
  <td>String</td>
  <td>The types of avatars to display, either generated inline (local) or Gravatar (gravatar) <strong>Values:</strong> <code>local</code>, <code>gravatar</code></td>
</tr>
<tr>
  <td><strong>FRESH_LOGIN_TIMEOUT</strong></td>
  <td>String</td>
  <td>The time after which a fresh login requires users to re-enter their password <strong>Example:</strong> <code>5m</code></td>
</tr>
<tr>
  <td><strong>FEATURE_UI_V2</strong></td>
  <td>Boolean</td>
  <td>When set, allows users to try the v2 beta UI environment.<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_UI_V2_REPO_SETTINGS</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, enables repository settings in the Project Quay v2 UI.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_DIRECT_LOGIN</strong></td>
  <td>Boolean</td>
  <td>Whether users can directly login to the UI<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_PARTIAL_USER_AUTOCOMPLETE</strong></td>
  <td>Boolean</td>
  <td>If set to true, autocompletion will apply to partial usernames+<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_LIBRARY_SUPPORT</strong></td>
  <td>Boolean</td>
  <td>Whether to allow for "namespace-less" repositories when pulling and pushing from Docker<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_PERMANENT_SESSIONS</strong></td>
  <td>Boolean</td>
  <td>Whether sessions are permanent<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_PUBLIC_CATALOG</strong></td>
  <td>Boolean</td>
  <td>If set to true, the <code>_catalog</code> endpoint returns public repositories. Otherwise, only private repositories can be returned.<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>DISABLE_ANGULAR_UI</strong></td>
  <td>Boolean</td>
  <td>Disable legacy Angular UI pages and redirects.<br><br><strong>Default</strong>: False</td>
</tr>
<tr>
  <td><strong>DEFAULT_UI</strong></td>
  <td>String</td>
  <td>Allows Project Quay administrators the option to set the default UI to the angular theme (legacy) or react theme (v2 UI).<br><br><strong>Options</strong>: <code>react</code>, <code>angular</code></td>
</tr>
</tbody>
</table>


```yaml title="Example YAML"
# ...
AVATAR_KIND: local
FRESH_LOGIN_TIMEOUT: 5m
FEATURE_UI_V2: true
FEATURE_UI_V2_REPO_SETTINGS: false
FEATURE_DIRECT_LOGIN: true
FEATURE_PARTIAL_USER_AUTOCOMPLETE: true
FEATURE_LIBRARY_SUPPORT: true
FEATURE_PERMANENT_SESSIONS: true
FEATURE_PUBLIC_CATALOG: false
# ...
```

#### Session timeout configuration field  { #config-fields-session-logout }

The following configuration field sets how long permanent user sessions remain active in Project Quay before they expire.

This field relies on on the Flask API configuration field of the same name.

!!! warning

    Altering session lifetime is not recommended. Administrators should be aware of the allotted time when setting a session timeout. If you set the time too early, it might interrupt your workflow.

**Session logout configuration field**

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
  <td><strong>PERMANENT_SESSION_LIFETIME</strong></td>
  <td>Integer</td>
  <td>A <code>timedelta</code> which is used to set the expiration date of a permanent session. The default is 31 days, which makes a permanent session survive for roughly one month.<br><br><strong>Default:</strong> <code>2678400</code></td>
</tr>
</tbody>
</table>


```yaml title="Session timeout example YAML"
# ...
PERMANENT_SESSION_LIFETIME: 3000
# ...
```

### User and Access Management { #config-fields-user-access }

Use the following fields to configure how users are created, authenticated, and managed. This includes settings for superusers, account recovery, app-specific tokens, login behavior, and external identity providers like LDAP, OAuth, and OIDC.

#### User configuration fields { #config-fields-user }

The following configuration fields define how user accounts behave in your Project Quay deployment. 

These fields enable control over user creation, access levels, metadata tracking, recovery options, and namespace management. You can also enforce restrictions, such as invite-only creation or superuser privileges, to match your organization’s governance and security policies.

**User configuration fields**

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
  <td><strong>FEATURE_SUPER_USERS</strong></td>
  <td>Boolean</td>
  <td>Whether superusers are supported<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USER_CREATION</strong></td>
  <td>Boolean</td>
  <td>Whether users can be created (by non-superusers)<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USER_LAST_ACCESSED</strong></td>
  <td>Boolean</td>
  <td>Whether to record the last time a user was accessed<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USER_LOG_ACCESS</strong></td>
  <td>Boolean</td>
  <td>If set to true, users will have access to audit logs for their namespace<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USER_METADATA</strong></td>
  <td>Boolean</td>
  <td>Whether to collect and support user metadata<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USERNAME_CONFIRMATION</strong></td>
  <td>Boolean</td>
  <td>If set to true, users can confirm and modify their initial usernames when logging in via OpenID Connect (OIDC) or a non-database internal authentication provider like LDAP.<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_USER_RENAME</strong></td>
  <td>Boolean</td>
  <td>If set to true, users can rename their own namespace.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_INVITE_ONLY_USER_CREATION</strong></td>
  <td>Boolean</td>
  <td>Whether users being created must be invited by another user<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FRESH_LOGIN_TIMEOUT</strong></td>
  <td>String</td>
  <td>The time after which a fresh login requires users to re-enter their password<br><br><strong>Example</strong>: <code>5m</code></td>
</tr>
<tr>
  <td><strong>USERFILES_LOCATION</strong></td>
  <td>String</td>
  <td>ID of the storage engine in which to place user-uploaded files<br><br><strong>Example</strong>: <code>s3_us_east</code></td>
</tr>
<tr>
  <td><strong>USERFILES_PATH</strong></td>
  <td>String</td>
  <td>Path under storage in which to place user-uploaded files<br><br><strong>Example</strong>: <code>userfiles</code></td>
</tr>
<tr>
  <td><strong>USER_RECOVERY_TOKEN_LIFETIME</strong></td>
  <td>String</td>
  <td>The length of time a token for recovering a user accounts is valid <strong>Pattern</strong>: <code>^[0-9]+(w|m|d|h|s)$</code><br><br><strong>Default</strong>: <code>30m</code></td>
</tr>
<tr>
  <td><strong>FEATURE_SUPERUSERS_FULL_ACCESS</strong></td>
  <td>Boolean</td>
  <td>Grants superusers the ability to read, write, and delete content from other repositories in namespaces that they do not own or have explicit permissions for.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_SUPERUSERS_ORG_CREATION_ONLY</strong></td>
  <td>Boolean</td>
  <td>Whether to only allow superusers to create organizations.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_SUPERUSER_CONFIGDUMP</strong></td>
  <td>Boolean</td>
  <td>Enables a full config dump of the running Framework, environment and schema for validation.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_RESTRICTED_USERS</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code> with <code>RESTRICTED_USERS_WHITELIST</code>:<br><br>* All normal users and superusers are restricted from creating organizations or content in their own namespace unless they are allowlisted via <code>RESTRICTED_USERS_WHITELIST</code>.<br><br>* Restricted users retain their normal permissions within organizations based on team memberships.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>RESTRICTED_USERS_WHITELIST</strong></td>
  <td>String</td>
  <td>When set with <code>FEATURE_RESTRICTED_USERS: true</code>, specific users are excluded from the <code>FEATURE_RESTRICTED_USERS</code> setting.</td>
</tr>
<tr>
  <td><strong>GLOBAL_READONLY_SUPER_USERS</strong></td>
  <td>String</td>
  <td>When set, grants users of this list read access to all repositories, regardless of whether they are public repositories.</td>
</tr>
</tbody>
</table>


```yaml title="User example YAML"
# ...
FEATURE_SUPER_USERS: true
FEATURE_USER_CREATION: true
FEATURE_INVITE_ONLY_USER_CREATION: false
FEATURE_USER_RENAME: true
FEATURE_SUPERUSERS_FULL_ACCESS: true
FEATURE_SUPERUSERS_ORG_CREATION_ONLY: false
FEATURE_SUPERUSER_CONFIGDUMP: true
FEATURE_RESTRICTED_USERS: true
RESTRICTED_USERS_WHITELIST:
      - user1
GLOBAL_READONLY_SUPER_USERS:
      - quayadmin
FRESH_LOGIN_TIMEOUT: "5m"
USER_RECOVERY_TOKEN_LIFETIME: "30m"
USERFILES_LOCATION: "s3_us_east"
USERFILES_PATH: "userfiles"
# ...
```

When the `RESTRICTED_USERS_WHITELIST` field is set, allowlisted users can create organizations, or read or write content from the repository even if `FEATURE_RESTRICTED_USERS` is set to `True`. Other users, for example, `user2`, `user3`, and `user4` are restricted from creating organizations, reading, or writing content.

#### Robot account configuration fields { #config-fields-robot-account }

The following configuration fields control whether robot account creation and interaction is allowed globally in Project Quay.

**Robot account configuration fields**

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
  <td><strong>ROBOTS_DISALLOW</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, robot accounts are prevented from all interactions, as well as from being created + <strong>Default</strong>: <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="Robot account disallow example YAML"
# ...
ROBOTS_DISALLOW: true
# ...
```

**Additional resources**

- [Disable robot accounts](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/use_red_hat_quay/index#disabling-robot-account)

#### Robot API token configuration fields { #config-fields-robot-api-tokens }

Review configuration fields that control robot API tokens and federated token exchange for the Project Quay management API.

!!! warning

    Robot API tokens and federated token exchange for the management API are Technology Preview features in Project Quay 5. Technology Preview features are not supported with Red Hat production service-level agreements (SLAs) and might not be functionally complete. Red Hat does not recommend using Technology Preview features in production environments. These features provide early access to upcoming product features, enabling customers to test functionality and provide feedback during the development process.

**Robot API token configuration fields**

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
  <td><strong>FEATURE_ROBOT_API_TOKENS</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, robot accounts can hold expiring, scoped <code>qro_</code> tokens for the management API, and the token lifecycle endpoints are available + <strong>Default</strong>: <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_ROBOT_API_TOKEN_EXCHANGE</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, the <code>POST /sts/token</code> endpoint is available, which exchanges an external OIDC token for a management API access token. Requires <code>FEATURE_ROBOT_API_TOKENS</code> to be set to <code>True</code> + <strong>Default</strong>: <code>False</code></td>
</tr>
<tr>
  <td><strong>API_TOKEN_MAXIMUM_TOKEN_COUNT</strong></td>
  <td>Integer</td>
  <td>The maximum number of active robot API tokens that a single user or robot account can hold. A token is active when it has neither expired nor been revoked. Set to <code>null</code> to remove the limit. Creating a token beyond the token limit can result in a <code>400</code> error that states <code>Token limit reached</code>. + <strong>Default</strong>: <code>20</code></td>
</tr>
</tbody>
</table>


```yaml title="Robot API token example YAML"
# ...
FEATURE_ROBOT_API_TOKENS: true
FEATURE_ROBOT_API_TOKEN_EXCHANGE: true
API_TOKEN_MAXIMUM_TOKEN_COUNT: 20
# ...
```

!!! note

    If a robot account is blocked by the `ROBOTS_DISALLOW` configuration field and is not explicitly permitted by `ROBOTS_WHITELIST`, the following actions occur:

    - The robot account cannot create or authenticate with ` qro_ robot  `API tokens and returns a `401 Unauthorized` error.
    - STS token exchanges targeting the robot account return an `invalid_grant` error.
    - Managing existing tokens for listing and revoking through authorized organization administrators remains functional.

**Additional resources**

- [Technology Preview Features Support Scope](https://access.redhat.com/support/offerings/techpreview/)

#### LDAP configuration fields { #config-fields-ldap }

The following configuration fields allow administrators to integrate Project Quay with an LDAP-based authentication system. 

When `AUTHENTICATION_TYPE` is set to `LDAP`, Project Quay can authenticate users against an LDAP directory and support additional, optional features such as team synchronization, superuser access control, restricted user roles, and secure connection parameters.

This section provides YAML examples for the following LDAP scenarios:

- Basic LDAP configuration
- LDAP restricted user configuration
- LDAP superuser configuration

**Additional resources**

- [LDAP Authentication setup for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#ldap-authentication-setup-for-quay-enterprise)

**LDAP configuration**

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
  <td><strong>AUTHENTICATION_TYPE</strong> (Required)</td>
  <td>String</td>
  <td>Must be set to <code>LDAP</code>.</td>
</tr>
<tr>
  <td><strong>FEATURE_TEAM_SYNCING</strong></td>
  <td>Boolean</td>
  <td>Whether to allow for team membership to be synced from a backing group in the authentication engine (OIDC, LDAP, or Keystone). <strong>Default:</strong>  <code>True</code></td>
</tr>
<tr>
  <td><strong>FEATURE_NONSUPERUSER_TEAM_SYNCING_SETUP</strong></td>
  <td>Boolean</td>
  <td>If enabled, non-superusers can setup team syncrhonization.<br><br><strong>Default:</strong>  <code>False</code></td>
</tr>
<tr>
  <td><strong>LDAP_ADMIN_DN</strong></td>
  <td>String</td>
  <td>The admin DN for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_ADMIN_PASSWD</strong></td>
  <td>String</td>
  <td>The admin password for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_ALLOW_INSECURE_FALLBACK</strong></td>
  <td>Boolean</td>
  <td>Whether or not to allow SSL insecure fallback for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_BASE_DN</strong></td>
  <td>Array of String</td>
  <td>The base DN for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_EMAIL_ATTR</strong></td>
  <td>String</td>
  <td>The email attribute for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_UID_ATTR</strong></td>
  <td>String</td>
  <td>The uid attribute for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_URI</strong></td>
  <td>String</td>
  <td>The LDAP URI.</td>
</tr>
<tr>
  <td><strong>LDAP_USER_FILTER</strong></td>
  <td>String</td>
  <td>The user filter for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_USER_RDN</strong></td>
  <td>Array of String</td>
  <td>The user RDN for LDAP authentication.</td>
</tr>
<tr>
  <td><strong>LDAP_SECONDARY_USER_RDNS</strong></td>
  <td>Array of String</td>
  <td>Provide Secondary User Relative DNs if there are multiple Organizational Units where user objects are located.</td>
</tr>
<tr>
  <td><strong>TEAM_RESYNC_STALE_TIME</strong></td>
  <td>String</td>
  <td>If team syncing is enabled for a team, how often to check its membership and resync if necessary. <strong>Pattern:</strong> <code>^[0-9]+(w|m|d|h|s)$</code> <strong>Example:</strong> <code>2h</code><br><br><strong>Default:</strong> <code>30m</code></td>
</tr>
<tr>
  <td><strong>LDAP_SUPERUSER_FILTER</strong></td>
  <td>String</td>
  <td>Subset of the <code>LDAP_USER_FILTER</code> configuration field. When configured, allows Project Quay administrators the ability to configure Lightweight Directory Access Protocol (LDAP) users as superusers when Project Quay uses LDAP as its authentication provider.<br><br>With this field, administrators can add or remove superusers without having to update the Project Quay configuration file and restart their deployment.<br><br>This field requires that your <code>AUTHENTICATION_TYPE</code> is set to <code>LDAP</code>.</td>
</tr>
<tr>
  <td><strong>LDAP_GLOBAL_READONLY_SUPERUSER_FILTER</strong></td>
  <td>String</td>
  <td>Subset of the <code>LDAP_USER_FILTER</code> configuration field. When configured, grants LDAP users who match this filter read access to all repositories, regardless of whether they are public. Project Quay evaluates this filter separately from <code>LDAP_SUPERUSER_FILTER</code>; matching users do not need to be LDAP superusers.</td>
</tr>
<tr>
  <td><strong>LDAP_RESTRICTED_USER_FILTER</strong></td>
  <td>String</td>
  <td>Subset of the <code>LDAP_USER_FILTER</code> configuration field. When configured, allows Project Quay administrators the ability to configure Lightweight Directory Access Protocol (LDAP) users as restricted users when Project Quay uses LDAP as its authentication provider.<br><br>This field requires that your <code>AUTHENTICATION_TYPE</code> is set to <code>LDAP</code>.</td>
</tr>
<tr>
  <td><strong>FEATURE_RESTRICTED_USERS</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code> with <code>LDAP_RESTRICTED_USER_FILTER</code> active, only the listed users in the defined LDAP group are restricted.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>LDAP_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>Specifies the time limit, in seconds, for LDAP operations. This limits the amount of time an LDAP search, bind, or other operation can take. Similar to the <code>-l</code> option in <code>ldapsearch</code>, it sets a client-side operation timeout.<br><br><strong>Default:</strong> <code>10</code></td>
</tr>
<tr>
  <td><strong>LDAP_NETWORK_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>Specifies the time limit, in seconds, for establishing a connection to the LDAP server. This is the maximum time Project Quay waits for a response during network operations, similar to the <code>-o nettimeout</code> option in <code>ldapsearch</code>.<br><br><strong>Default:</strong> <code>10</code></td>
</tr>
<tr>
  <td><strong>FEATURE_LDAP_CACHING</strong></td>
  <td>Boolean</td>
  <td>enable in-memory caching for LDAP permission check results (superuser, restricted user). Reduces LDAP server load.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>LDAP_CACHE_TTL</strong></td>
  <td>Integer</td>
  <td>Time-to-live, in seconds, for cached LDAP permission results.<br><br><strong>Default:</strong> <code>60</code></td>
</tr>
</tbody>
</table>


```yaml title="Basic LDAP configuration example YAML"
# ...
AUTHENTICATION_TYPE: LDAP
# ...
LDAP_ADMIN_DN: uid=<name>,ou=Users,o=<organization_id>,dc=<example_domain_component>,dc=com
LDAP_ADMIN_PASSWD: ABC123
LDAP_ALLOW_INSECURE_FALLBACK: false
LDAP_BASE_DN:
  - dc=example
  - dc=com
LDAP_EMAIL_ATTR: mail
LDAP_UID_ATTR: uid
LDAP_URI: ldap://<example_url>.com
LDAP_USER_FILTER: (memberof=cn=developers,ou=Users,dc=<domain_name>,dc=com)
LDAP_USER_RDN:
  - ou=people
LDAP_SECONDARY_USER_RDNS:
    - ou=<example_organization_unit_one>
    - ou=<example_organization_unit_two>
    - ou=<example_organization_unit_three>
    - ou=<example_organization_unit_four>
FEATURE_LDAP_CACHING: true
LDAP_CACHE_TTL: 10
```

where:

`AUTHENTICATION_TYPE`
:   Specifies `LDAP` for LDAP authentication type.

`LDAP_ADMIN_DN`
:   Specifies the admin DN for LDAP authentication. This field is required.

`LDAP_ADMIN_PASSWD`
:   Specifies the admin password for LDAP authentication. This field is required.

`LDAP_ALLOW_INSECURE_FALLBACK`
:   Specifies whether to allow SSL/TLS insecure fallback for LDAP authentication. This field is required.

`LDAP_BASE_DN`
:   Specifies the base DN for LDAP authentication. This field is required.

`LDAP_EMAIL_ATTR`
:   Specifies the email attribute for LDAP authentication. This field is required.

`LDAP_UID_ATTR`
:   Specifies the UID attribute for LDAP authentication. This field is required.

`LDAP_URI`
:   Specifies the LDAP URI. This field is required.

`LDAP_USER_FILTER`
:   Specifies the user filter for LDAP authentication. This field is required.

`LDAP_USER_RDN`
:   Specifies the user RDN for LDAP authentication. This field is required.

`LDAP_SECONDARY_USER_RDNS`
:   Specifies secondary User Relative DNs if there are multiple Organizational Units where user objects are located. This field is optional.

`FEATURE_LDAP_CACHING`
:   Specifies whether to enable in-memory caching for LDAP permission check results (superuser, restricted user). Reduces LDAP server load. Defaults to `False`. This field is optional.

`LDAP_CACHE_TTL`
:   Specifies the time-to-live, in seconds, for cached LDAP permission results. Defaults to `60`.

```yaml title="LDAP restricted user configuration example YAML"
# ...
AUTHENTICATION_TYPE: LDAP
# ...
FEATURE_RESTRICTED_USERS: true
# ...
LDAP_ADMIN_DN: uid=<name>,ou=Users,o=<organization_id>,dc=<example_domain_component>,dc=com
LDAP_ADMIN_PASSWD: ABC123
LDAP_ALLOW_INSECURE_FALLBACK: false
LDAP_BASE_DN:
    - o=<organization_id>
    - dc=<example_domain_component>
    - dc=com
LDAP_EMAIL_ATTR: mail
LDAP_UID_ATTR: uid
LDAP_URI: ldap://<example_url>.com
LDAP_USER_FILTER: (memberof=cn=developers,ou=Users,o=<example_organization_unit>,dc=<example_domain_component>,dc=com)
LDAP_RESTRICTED_USER_FILTER: (<filterField>=<value>)
LDAP_USER_RDN:
    - ou=<example_organization_unit>
    - o=<organization_id>
    - dc=<example_domain_component>
    - dc=com
FEATURE_LDAP_CACHING: true
LDAP_CACHE_TTL: 10
# ...
```

where:

`FEATURE_RESTRICTED_USERS`
:   Specify `True` when configuring an LDAP restricted user.

`LDAP_RESTRICTED_USER_FILTER`
:   Specifies configured users as restricted users.

```yaml title="LDAP superuser configuration reference example YAML"
# ...
AUTHENTICATION_TYPE: LDAP
# ...
LDAP_ADMIN_DN: uid=<name>,ou=Users,o=<organization_id>,dc=<example_domain_component>,dc=com
LDAP_ADMIN_PASSWD: ABC123
LDAP_ALLOW_INSECURE_FALLBACK: false
LDAP_BASE_DN:
    - o=<organization_id>
    - dc=<example_domain_component>
    - dc=com
LDAP_EMAIL_ATTR: mail
LDAP_UID_ATTR: uid
LDAP_URI: ldap://<example_url>.com
LDAP_USER_FILTER: (memberof=cn=developers,ou=Users,o=<example_organization_unit>,dc=<example_domain_component>,dc=com)
LDAP_SUPERUSER_FILTER: (<filterField>=<value>)
LDAP_USER_RDN:
    - ou=<example_organization_unit>
    - o=<organization_id>
    - dc=<example_domain_component>
    - dc=com
FEATURE_LDAP_CACHING: true
LDAP_CACHE_TTL: 10
# ...
```

`LDAP_SUPERUSER_FILTER`
:   Specify configured users as superusers.

#### OAuth configuration fields { #config-fields-oauth }

The following configuration fields define the behavior of Project Quay when handling authentication through external identity providers using OAuth. 

You can configure global OAuth options such as token assignment and whitelisted client IDs, as well as provider-specific settings for GitHub and Google.

**OAuth fields**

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
  <td><strong>DIRECT_OAUTH_CLIENTID_WHITELIST</strong></td>
  <td>Array of String</td>
  <td>A list of client IDs for <strong>Quay-managed</strong> applications that are allowed to perform direct OAuth approval without user approval.</td>
</tr>
<tr>
  <td><strong>FEATURE_ASSIGN_OAUTH_TOKEN</strong></td>
  <td>Boolean</td>
  <td>Allows organization administrators to assign OAuth tokens to other users.</td>
</tr>
</tbody>
</table>


```yaml title="Global OAuth example YAML"
# ...
DIRECT_OAUTH_CLIENTID_WHITELIST:
  - <quay_robot_client>
  - <quay_app_token_issuer>
FEATURE_ASSIGN_OAUTH_TOKEN: true
# ...
```

**GitHub OAuth configuration fields**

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
  <td><strong>FEATURE_GITHUB_LOGIN</strong></td>
  <td>Boolean</td>
  <td>Whether GitHub login is supported<br><br><strong>Default: <code>False</code></strong></td>
</tr>
<tr>
  <td><strong>GITHUB_LOGIN_CONFIG</strong></td>
  <td>Object</td>
  <td>Configuration for using GitHub (Enterprise) as an external login provider.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.ALLOWED_ORGANIZATIONS</strong></td>
  <td>Array of String</td>
  <td>The names of the GitHub (Enterprise) organizations whitelisted to work with the ORG_RESTRICT option.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.API_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint of the GitHub (Enterprise) API to use. Must be overridden for github.com <strong>Example:</strong> <code>https://api.github.com/</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_ID</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client ID for this Project Quay instance; cannot be shared with <code>GITHUB_TRIGGER_CONFIG</code>. <strong>Example:</strong> <code>&lt;client_id&gt;</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_SECRET</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client secret for this Project Quay instance. <strong>Example:</strong> <code>&lt;client_secret&gt;</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.GITHUB_ENDPOINT</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The endpoint for GitHub (Enterprise).<br><br><strong>Example</strong>: <code>https://github.com/</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.ORG_RESTRICT</strong></td>
  <td>Boolean</td>
  <td>If true, only users within the organization whitelist can login using this provider.</td>
</tr>
</tbody>
</table>


```yaml title="Github OAth example YAML"
# ...
FEATURE_GITHUB_LOGIN: true
GITHUB_LOGIN_CONFIG:
  ALLOWED_ORGANIZATIONS:
    - <myorg>
    - <dev-team>
  API_ENDPOINT: <https://api.github.com/>
  CLIENT_ID: <client_id>
  CLIENT_SECRET: <client_secret>
  GITHUB_ENDPOINT: <https://github.com/>
  ORG_RESTRICT: true
# ...
```

**Google OAuth configuration fields**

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
  <td><strong>FEATURE_GOOGLE_LOGIN</strong></td>
  <td>Boolean</td>
  <td>Whether Google login is supported.<br><br><strong>Default: <code>False</code></strong></td>
</tr>
<tr>
  <td><strong>GOOGLE_LOGIN_CONFIG</strong></td>
  <td>Object</td>
  <td>Configuration for using Google for external authentication.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_ID</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client ID for this Project Quay instance.<br><br><strong>Example:</strong> <code>&lt;client_id&gt;</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_SECRET</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client secret for this Project Quay instance.<br><br><strong>Example:</strong> <code>&lt;client_secret&gt;</code></td>
</tr>
</tbody>
</table>


```yaml title="Google OAuth example YAML"
# ...
FEATURE_GOOGLE_LOGIN: true
GOOGLE_LOGIN_CONFIG:
  CLIENT_ID: <client_id>
  CLIENT_SECRET: <client_secret>
# ...
```

**Additional resources**

- [Reassigning an OAuth access token](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_api_guide/index#reassigning-oauth-access-token)

#### OIDC configuration fields { #oidc-config-fields }

Configure OpenID Connect client credentials, endpoints, and token behavior for Project Quay login.

You can configure Project Quay to authenticate users through any OpenID Connect (OIDC)-compatible identity provider, including Azure Entra ID (formerly Azure AD), Okta, Keycloak, and others. These fields define the necessary client credentials, endpoints, and token behavior used during the OIDC login flow.

**OIDC fields**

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
  <td><strong><string>_LOGIN_CONFIG</strong> (Required)</td>
  <td>String</td>
  <td>The parent key that holds the OIDC configuration settings. Typically the name of the OIDC provider, for example, <code>AZURE_LOGIN_CONFIG</code>, however any arbitrary string is accepted.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.CLIENT_ID</strong> (Required)</td>
  <td>String</td>
  <td>The registered client ID for this Project Quay instance. <strong>Example:</strong> <code>0e8dbe15c4c7630b6780</code></td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.CLIENT_SECRET</strong> (Required)</td>
  <td>String</td>
  <td>The registered client secret for this Project Quay instance. <strong>Example:</strong> <code>e4a58ddd3d7408b7aec109e85564a0d153d3e846</code></td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.LOGIN_BINDING_FIELD</strong></td>
  <td>String</td>
  <td>Used when the internal authorization is set to LDAP. Project Quay reads this parameter and tries to search through the LDAP tree for the user with this username. If it exists, it automatically creates a link to that LDAP account.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.LOGIN_SCOPES</strong></td>
  <td>Object</td>
  <td>Scopes Project Quay requests during the OIDC login flow. Must include <code>openid</code>. Each scope listed here must also appear in the IdP's <code>scopes_supported</code> array from <code>/.well-known/openid-configuration</code>.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_ENDPOINT_CUSTOM_PARAMS</strong></td>
  <td>String</td>
  <td>Support for custom query parameters on OIDC endpoints. The following endpoints are supported: <code>authorization_endpoint</code>, <code>token_endpoint</code>, and <code>user_endpoint</code>.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_ISSUER</strong></td>
  <td>String</td>
  <td>Allows the user to define the issuer to verify. For example, JWT tokens container a parameter known as <code>iss</code> which defines who issued the token. By default, this is read from the <code>.well-know/openid/configuration</code> endpoint, which is exposed by every OIDC provider. If this verification fails, there is no login.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_ISSUERS</strong></td>
  <td>Array of String</td>
  <td>Accepted issuer URLs for this provider. When set, Project Quay accepts tokens whose <code>iss</code> claim matches any entry. Use this field to accept multiple issuers, for example Microsoft Entra ID v1.0 and v2.0 URLs during migration. If not set, Project Quay uses <code>OIDC_ISSUER</code>.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_AUDIENCES</strong></td>
  <td>Array of String</td>
  <td>Accepted audience values for bearer token and On-Behalf-Of (OBO) flows. When set, Project Quay validates the token <code>aud</code> claim against this list. <code>CLIENT_ID</code> is always implicitly included. If not set, audience validation defaults to <code>CLIENT_ID</code>.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_ALLOWED_CLIENTS</strong></td>
  <td>Array of String</td>
  <td>Optional whitelist of authorized party (<code>azp</code>) client IDs. When set, only tokens from these client applications are accepted. If not set, all clients are accepted. When restricting OBO clients, include your application's own <code>CLIENT_ID</code> so direct user login continues to work.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_SERVER</strong> (Required)</td>
  <td>String</td>
  <td>The OIDC discovery base URL for authentication. Project Quay uses path joining for OIDC discovery, so the URL must end with a trailing <code>/</code>. <strong>Example:</strong> <code>\https://login.microsoftonline.com/&lt;tenant-id&gt;/v2.0/</code></td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.PREFERRED_USERNAME_CLAIM_NAME</strong></td>
  <td>String</td>
  <td>Sets the preferred username to a parameter from the token.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.SERVICE_ICON</strong></td>
  <td>String</td>
  <td>Changes the icon on the login screen.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.SERVICE_NAME</strong> (Required)</td>
  <td>String</td>
  <td>The name of the service that is being authenticated. <strong>Example:</strong> <code>Microsoft Entra ID</code></td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.VERIFIED_EMAIL_CLAIM_NAME</strong></td>
  <td>String</td>
  <td>The name of the claim that is used to verify the email address of the user.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.PREFERRED_GROUP_CLAIM_NAME</strong></td>
  <td>String</td>
  <td>The key name within the OIDC token payload that holds information about the user's group memberships.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.SUPERUSER_GROUP</strong></td>
  <td>String</td>
  <td>The unique identifier of the OIDC group whose members are granted superuser privileges at login. Users are dynamically added to or removed from the superuser role on each login based on their current group membership in the OIDC token. The identifier format depends on your OIDC provider; for example, Microsoft Entra ID uses a group object ID (UUID), while Keycloak uses a group name. Users listed in <code>SUPER_USERS</code> are never deregistered. This field is optional.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.GLOBAL_READONLY_SUPERUSER_GROUP</strong></td>
  <td>String</td>
  <td>The unique identifier of the OIDC group whose members are granted global read-only superuser privileges at login. Members of this group can view all repositories regardless of visibility. The identifier format depends on your OIDC provider. This field is optional.</td>
</tr>
<tr>
  <td><strong>&#160;&#160;&#160;.OIDC_DISABLE_USER_ENDPOINT</strong></td>
  <td>Boolean</td>
  <td>Whether to allow or disable the <code>/userinfo</code> endpoint. If using Azure Entra ID, this field must be set to <code>True</code> because Azure obtains the user's information from the token instead of calling the <code>/userinfo</code> endpoint.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>USE_PKCE</strong></td>
  <td>Boolean</td>
  <td>Whether to enable support for Proof Key for Code Exchange.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>PKCE_METHOD</strong></td>
  <td>Integer</td>
  <td>The code challenge method used to generate the <code>code_challenge</code> sent in the initial authorization request.<br><br><strong>Default:</strong> <code>S256</code></td>
</tr>
<tr>
  <td><strong>PUBLIC_CLIENT</strong></td>
  <td>Boolean</td>
  <td>Whether to omit <code>client_secret</code> during token request when the client is public.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="OIDC example YAML"
AUTHENTICATION_TYPE: OIDC
# ...
<oidc_provider>_LOGIN_CONFIG:
  CLIENT_ID: <client_id>
  CLIENT_SECRET: <client_secret>
  LOGIN_BINDING_FIELD: <login_binding_field>
  LOGIN_SCOPES:
    - openid
    - email
    - profile
  OIDC_ENDPOINT_CUSTOM_PARAMS:
    authorization_endpoint:
      some: "param"
    token_endpoint:
      some: "param"
    user_endpoint:
      some: "param"
  OIDC_ISSUER: <oidc_issuer_url>
  OIDC_ISSUERS:
    - <issuer_url_1>
    - <issuer_url_2>
  OIDC_AUDIENCES:
    - <client_id>
    - <custom_api_audience>
  OIDC_ALLOWED_CLIENTS:
    - <client_id>
    - <upstream_client_id>
  OIDC_SERVER: <oidc_server_address>
  PREFERRED_USERNAME_CLAIM_NAME: <preferred_username_claim>
  SERVICE_ICON: <service_icon_url>
  SERVICE_NAME: <service_name>
  VERIFIED_EMAIL_CLAIM_NAME: <verified_email_claim>
  PREFERRED_GROUP_CLAIM_NAME: <preferred_group_claim>
  SUPERUSER_GROUP: <oidc_superuser_group>
  GLOBAL_READONLY_SUPERUSER_GROUP: <oidc_global_readonly_superuser_group>
  OIDC_DISABLE_USER_ENDPOINT: true
  USE_PKCE: True
  PKCE_METHOD: "S256"
  PUBLIC_CLIENT: True
# ...
```

**Additional resources**

- [Configuring OIDC for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#configuring-entra-oidc)
- [Configure Microsoft Entra ID v2 and multi-issuer OIDC](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#configuring-entra-v2-multi-issuer-oidc)

```yaml title="OIDC example YAML for Microsoft Entra ID v2 with dual-issuer support"
AUTHENTICATION_TYPE: OIDC
# ...
AZURE_LOGIN_CONFIG:
  CLIENT_ID: <quay_app_client_id>
  CLIENT_SECRET: <quay_app_client_secret>
  OIDC_SERVER: https://login.microsoftonline.com/<tenant-id>/v2.0/
  SERVICE_NAME: Microsoft Entra ID
  OIDC_DISABLE_USER_ENDPOINT: true
  OIDC_ISSUERS:
    - https://sts.windows.net/<tenant-id>/
    - https://login.microsoftonline.com/<tenant-id>/v2.0
  OIDC_AUDIENCES:
    - <quay_app_client_id>
    - api://quay-api
  OIDC_ALLOWED_CLIENTS:
    - <quay_app_client_id>
    - <upstream_app_client_id>
  USE_PKCE: true
  PKCE_METHOD: "S256"
  PUBLIC_CLIENT: true
# ...
```

#### Recaptcha configuration fields { #config-fields-recaptcha }

The following configuration fields enable Recaptcha protection for user login and account recovery forms in Project Quay.

**Recaptcha configuration fields**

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
  <td><strong>FEATURE_RECAPTCHA</strong></td>
  <td>Boolean</td>
  <td>Whether Recaptcha is necessary for user login and recovery<br><br><strong>Default:</strong>  False</td>
</tr>
<tr>
  <td><strong>RECAPTCHA_SECRET_KEY</strong></td>
  <td>String</td>
  <td>If recaptcha is enabled, the secret key for the Recaptcha service</td>
</tr>
<tr>
  <td><strong>RECAPTCHA_SITE_KEY</strong></td>
  <td>String</td>
  <td>If recaptcha is enabled, the site key for the Recaptcha service</td>
</tr>
</tbody>
</table>


```yaml title="Recaptcha example YAML"
# ...
FEATURE_RECAPTCHA: true
RECAPTCHA_SITE_KEY: "<site_key>"
RECAPTCHA_SECRET_KEY: "<secret_key>"
# ...
```

#### JWT configuration fields { #config-fields-jwt }

The following configuration fields enable external authentication using JSON Web Tokens (JWT). 

JWT integration allows third-party identity providers or token issuers to authenticate and authorize users by calling specific endpoints that handle token verification, user lookup, and permission queries.

**JWT configuration fields**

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
  <td><strong>JWT_AUTH_ISSUER</strong></td>
  <td>String</td>
  <td>The endpoint for JWT users <strong>Pattern</strong>: <code>^http(s)?://(.)+$</code> <strong>Example</strong>: <code>http://192.168.99.101:6060</code></td>
</tr>
<tr>
  <td><strong>JWT_GETUSER_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint for JWT users <strong>Pattern</strong>: <code>^http(s)?://(.)+$</code> <strong>Example</strong>: <code>http://192.168.99.101:6060</code></td>
</tr>
<tr>
  <td><strong>JWT_QUERY_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint for JWT queries <strong>Pattern</strong>: <code>^http(s)?://(.)+$</code> <strong>Example</strong>: <code>http://192.168.99.101:6060</code></td>
</tr>
<tr>
  <td><strong>JWT_VERIFY_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint for JWT verification <strong>Pattern</strong>: <code>^http(s)?://(.)+$</code> <strong>Example</strong>: <code>http://192.168.99.101:6060</code></td>
</tr>
</tbody>
</table>


```yaml title="JWT example YAML"
# ...
JWT_AUTH_ISSUER: "http://192.168.99.101:6060"
JWT_GETUSER_ENDPOINT: "http://192.168.99.101:6060/getuser"
JWT_QUERY_ENDPOINT: "http://192.168.99.101:6060/query"
JWT_VERIFY_ENDPOINT: "http://192.168.99.101:6060/verify"
# ...
```

#### App tokens configuration fields { #config-fields-app-tokens }

App-specific tokens allow users to authenticate with Project Quay using token-based credentials. These fields might be useful for CLI tools like Docker. 

**App tokens configuration fields**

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
  <td><strong>FEATURE_APP_SPECIFIC_TOKENS</strong></td>
  <td>Boolean</td>
  <td>If enabled, users can create tokens for use by the Docker CLI<br><br><strong>Default: True</strong></td>
</tr>
<tr>
  <td><strong>APP_SPECIFIC_TOKEN_EXPIRATION</strong></td>
  <td>String</td>
  <td>The expiration for external app tokens.<br><br><strong>Default None</strong><br><br><strong>Pattern:</strong> <code>^[0-9]+(wmdhs)$</code></td>
</tr>
<tr>
  <td><strong>EXPIRED_APP_SPECIFIC_TOKEN_GC</strong></td>
  <td>String</td>
  <td>Duration of time expired external app tokens will remain before being garbage collected<br><br><strong>Default: <code>1d</code></strong></td>
</tr>
</tbody>
</table>


```yaml title="App tokens example YAML"
# ...
FEATURE_APP_SPECIFIC_TOKENS: true
APP_SPECIFIC_TOKEN_EXPIRATION: "30d"
EXPIRED_APP_SPECIFIC_TOKEN_GC: "1d"
# ...
```

#### Programmatic bootstrap configuration fields { #config-fields-programmatic-bootstrap }

The following configuration fields enable the control of bootstrap OAuth token provisioning for automated Project Quay deployments. 

Programmatic bootstrapping remains disabled until you enable it. Standalone deployments store the token in a local file. Project Quay on OpenShift Container Platform Operator deployments store the token in a Kubernetes Secret that the Operator creates and mounts.

**Programmatic bootstrap fields**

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
  <td><strong>FEATURE_PROGRAMMATIC_BOOTSTRAP</strong></td>
  <td>Boolean</td>
  <td>Enables programmatic bootstrap token provisioning. When <code>true</code>, Project Quay creates a bootstrap OAuth token on startup and writes it to a local file or Kubernetes Secret. When <code>false</code>, Project Quay revokes any existing bootstrap token on restart.<br><br><strong>Default:</strong> <code>false</code></td>
</tr>
<tr>
  <td><strong>BOOTSTRAP_TOKEN_OWNER</strong></td>
  <td>String</td>
  <td>Username that owns the bootstrap OAuth application and token. Required when <code>FEATURE_PROGRAMMATIC_BOOTSTRAP</code> is <code>true</code>. The user must exist in the database and be listed in <code>SUPER_USERS</code>.</td>
</tr>
<tr>
  <td><strong>BOOTSTRAP_TOKEN_PATH</strong></td>
  <td>String</td>
  <td>Filesystem path where the bootstrap token JSON is written on standalone and virtual machine deployments. In containerized deployments, use a mounted path that the Project Quay process can write, for example <code>/datastorage/bootstrap-token.json</code>.<br><br><strong>Default:</strong> <code>/var/lib/quay/quay-machine-token.json</code></td>
</tr>
<tr>
  <td><strong>BOOTSTRAP_TOKEN_EXPIRATION</strong></td>
  <td>Integer</td>
  <td>Bootstrap token lifetime in seconds.<br><br><strong>Default:</strong> <code>3600</code> (60 minutes)</td>
</tr>
<tr>
  <td><strong>BOOTSTRAP_TOKEN_SCOPE</strong></td>
  <td>String</td>
  <td>Space-separated OAuth scopes assigned to the bootstrap token.<br><br><strong>Default:</strong> <code>org:admin repo:admin repo:create repo:read repo:write super:user user:admin user:read</code></td>
</tr>
<tr>
  <td><strong>PROGRAMMATIC_TOKEN_K8S_SECRET</strong></td>
  <td>String</td>
  <td>Kubernetes Secret name used to store the bootstrap token when Project Quay runs in Kubernetes. When set, Project Quay writes the token to this Secret instead of <code>BOOTSTRAP_TOKEN_PATH</code>. On Project Quay on OpenShift Container Platform, the Operator sets this field to <code>&lt;quayregistry_name&gt;-bootstrap-token</code> when programmatic bootstrap is enabled. Do not set this field manually in Operator-managed deployments.</td>
</tr>
<tr>
  <td><strong>PROGRAMMATIC_TOKEN_K8S_KEY</strong></td>
  <td>String</td>
  <td>Secret data key that stores the bootstrap token JSON. On Project Quay on OpenShift Container Platform, the Operator sets this field to <code>token.json</code>.<br><br><strong>Default:</strong> <code>token.json</code></td>
</tr>
<tr>
  <td><strong>PROGRAMMATIC_TOKEN_K8S_NAMESPACE</strong></td>
  <td>String</td>
  <td>Kubernetes namespace that contains the bootstrap token Secret. When unset, Project Quay uses the pod service account namespace. On Project Quay on OpenShift Container Platform, the Operator uses the <code>QuayRegistry</code> namespace.</td>
</tr>
<tr>
  <td><strong>PROGRAMMATIC_TOKEN_PATH</strong></td>
  <td>String</td>
  <td>Operator-rendered mount path for configuration compatibility. On Project Quay on OpenShift Container Platform, the Operator sets this field to <code>/var/lib/quay/bootstrap-token/token.json</code>. Standalone deployments use <code>BOOTSTRAP_TOKEN_PATH</code> for local file storage.</td>
</tr>
</tbody>
</table>


```yaml title="Programmatic bootstrap example YAML (standalone)"
FEATURE_PROGRAMMATIC_BOOTSTRAP: true
SUPER_USERS:
  - quayadmin
BOOTSTRAP_TOKEN_OWNER: quayadmin
BOOTSTRAP_TOKEN_PATH: /var/lib/quay/quay-machine-token.json
BOOTSTRAP_TOKEN_EXPIRATION: 7776000
BOOTSTRAP_TOKEN_SCOPE: "org:admin repo:admin repo:create repo:read repo:write super:user user:admin user:read"
```

```yaml title="Programmatic bootstrap example YAML (Project Quay on OpenShift Container Platform configBundleSecret)"
FEATURE_PROGRAMMATIC_BOOTSTRAP: true
SUPER_USERS:
  - quayadmin
BOOTSTRAP_TOKEN_OWNER: quayadmin
BOOTSTRAP_TOKEN_EXPIRATION: 7776000
BOOTSTRAP_TOKEN_SCOPE: "org:admin repo:admin repo:create repo:read repo:write super:user user:admin user:read"
```

!!! note

    For Operator deployments, omit `BOOTSTRAP_TOKEN_PATH` and the `PROGRAMMATIC_TOKEN_K8S_*` fields from the `configBundleSecret`. The Operator injects `PROGRAMMATIC_TOKEN_K8S_SECRET`, `PROGRAMMATIC_TOKEN_K8S_KEY`, and `PROGRAMMATIC_TOKEN_PATH`, and creates the `<quayregistry_name>-bootstrap-token` Secret, Role, and RoleBinding automatically.

    Always quote `BOOTSTRAP_TOKEN_SCOPE`. Unquoted values that contain `:` can be misparsed by YAML.

!!! warning

    The bootstrap token is a high-privilege credential. Use it only to provision organizations, applications, and narrower-scoped OAuth tokens for automation. Do not use the bootstrap token for routine API operations.

    For regulated environments, set `BOOTSTRAP_TOKEN_EXPIRATION` according to your token rotation policy and renew the token by using `POST /api/v1/bootstrap/renew`.

### Security and Permissions { #config-fields-security }

The following configuration fields govern core security behaviors and access policies in Project Quay.

#### Namespace and repository management configuration fields { #config-fields-namespace-repository-management }

The following configuration fields govern how Project Quay manages namespaces and repositories, including behavior during automated image pushes, visibility defaults, and rate limiting exceptions.

**Namespace and repository management configuration fields**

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
  <td><strong>DEFAULT_NAMESPACE_MAXIMUM_BUILD_COUNT</strong></td>
  <td>Number</td>
  <td>The default maximum number of builds that can be queued in a namespace.<br><br><strong>Default:</strong> None</td>
</tr>
<tr>
  <td><strong>CREATE_PRIVATE_REPO_ON_PUSH</strong></td>
  <td>Boolean</td>
  <td>Whether new repositories created by push are set to private visibility<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>CREATE_NAMESPACE_ON_PUSH</strong></td>
  <td>Boolean</td>
  <td>Whether new push to a non-existent organization creates it<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>PUBLIC_NAMESPACES</strong></td>
  <td>Array of String</td>
  <td>If a namespace is defined in the public namespace list, then it will appear on <strong>all</strong> users' repository list pages, regardless of whether the user is a member of the namespace. Typically, this is used by an enterprise customer in configuring a set of "well-known" namespaces.</td>
</tr>
<tr>
  <td><strong>NON_RATE_LIMITED_NAMESPACES</strong></td>
  <td>Array of String</td>
  <td>If rate limiting has been enabled using <code>FEATURE_RATE_LIMITS</code>,  you can override it for specific namespace that require unlimited access.</td>
</tr>
<tr>
  <td><strong>DISABLE_PUSHES</strong></td>
  <td>Boolean</td>
  <td>Disables pushes of new content to the registry while retaining all other functionality. Differs from <code>read-only</code> mode because database is not set as <code>read-only</code>. When <code>DISABLE_PUSHES</code> is set to <code>True</code>, the Project Quay garbage collector is disabled. As a result, when <code>PERMANENTLY_DELETE_TAGS</code> is enabled, using the Project Quay UI to permanently delete a tag does not result in the immediate deletion of a tag. Instead, the image stays in the backend storage until <code>DISABLE_PUSHES</code> is set to <code>False</code>, which re-enables the garbage collector. Project Quay administrators should be aware of this caveat when using <code>DISABLE_PUSHES</code> and <code>PERMANENTLY_DELETE_TAGS</code> together.<br><br><strong>Default:</strong> False</td>
</tr>
</tbody>
</table>


```yaml title="Namespace and repository management example YAML"
# ...
DEFAULT_NAMESPACE_MAXIMUM_BUILD_COUNT: 10
CREATE_PRIVATE_REPO_ON_PUSH: true
CREATE_NAMESPACE_ON_PUSH: false
PUBLIC_NAMESPACES:
  - redhat
  - opensource
  - infra-tools
NON_RATE_LIMITED_NAMESPACES:
  - ci-pipeline
  - trusted-partners
DISABLE_PUSHES: false
# ...
```

#### Nested repositories configuration fields { #config-fields-nested-repositories }

Support for nested repository path names has been added by the `FEATURE_EXTENDED_REPOSITORY_NAMES` property. This optional configuration is added to the `config.yaml` by default. Enablement allows the use of `/` in repository names.

**Nested repositories configuration fields**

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
  <td><strong>FEATURE_EXTENDED_REPOSITORY_NAMES</strong></td>
  <td>Boolean</td>
  <td>Enable support for nested repositories <strong>Default:</strong> True</td>
</tr>
</tbody>
</table>


```yaml title="Nested repositories example YAML"
# ...
FEATURE_EXTENDED_REPOSITORY_NAMES: true
# ...
```

### Additional security configuration fields { #config-fields-additional-security }

The following configuration fields allow administrators to enforce authentication practices, control anonymous access to content, require team invitations, and enable FIPS-compliant cryptographic functions for environments with enhanced security requirements.

**Additional security configuration fields**

<table>
<thead>
<tr>
  <th>Feature</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>FEATURE_REQUIRE_TEAM_INVITE</strong></td>
  <td>Boolean</td>
  <td>Whether to require invitations when adding a user to a team<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_REQUIRE_ENCRYPTED_BASIC_AUTH</strong></td>
  <td>Boolean</td>
  <td>Whether non-encrypted passwords (as opposed to encrypted tokens) can be used for basic auth<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>FEATURE_ANONYMOUS_ACCESS</strong></td>
  <td>Boolean</td>
  <td>Whether to allow anonymous users to browse and pull public repositories<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_FIPS</strong></td>
  <td>Boolean</td>
  <td>If set to true, Project Quay will run using FIPS-compliant hash functions<br><br><strong>Default:</strong> False</td>
</tr>
</tbody>
</table>


```yaml title="Additional security example YAML"
# ...
FEATURE_REQUIRE_TEAM_INVITE: true
FEATURE_REQUIRE_ENCRYPTED_BASIC_AUTH: false
FEATURE_ANONYMOUS_ACCESS: true
FEATURE_FIPS: false
# ...
```

### Rate limiting and performance configuration fields { #config-fields-rate-limit-performance }

The following configuration fields control rate limiting and performance-related behavior for your Project Quay deployment. 

**Rate limiting and performance configuration fields**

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
  <td><strong>FEATURE_RATE_LIMITS</strong></td>
  <td>Boolean</td>
  <td>Whether to enable rate limits on API and registry endpoints. Setting  FEATURE_RATE_LIMITS to <code>True</code> causes <code>nginx</code> to limit certain API calls to 30 per second. If that feature is not set, API calls are limited to 300 per second (effectively unlimited).<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>PROMETHEUS_NAMESPACE</strong></td>
  <td>String</td>
  <td>The prefix applied to all exposed Prometheus metrics<br><br><strong>Default:</strong> <code>quay</code></td>
</tr>
<tr>
  <td><strong>GUNICORN_REGISTRY_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>The worker timeout, in seconds, for the <code>gunicorn-registry</code> process. Increase this value if workers are terminated during large image pushes or proxy cache blob downloads. The minimum accepted value is <code>30</code>. The maximum accepted value is <code>300</code>.<br><br><strong>Default:</strong> <code>300</code></td>
</tr>
<tr>
  <td><strong>GUNICORN_WEB_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>The worker timeout, in seconds, for the <code>gunicorn-web</code> process. Increase this value if workers are terminated during long-running API operations, such as quota queries on large organizations. The minimum accepted value is <code>30</code>. The maximum accepted value is <code>300</code>.<br><br><strong>Default:</strong> <code>60</code></td>
</tr>
</tbody>
</table>


!!! warning

    Increasing the gunicorn worker timeout allows requests to run longer before the worker is forcibly terminated. However, each in-flight request holds CPU and memory resources for the entire duration. Setting very high timeout values can exhaust worker pool resources under concurrent load, potentially degrading performance for all users. Use the minimum value necessary to accommodate your longest expected operations.

```yaml title="Rate limiting and performance example YAML"
# ...
FEATURE_RATE_LIMITS: false
PROMETHEUS_NAMESPACE: quay
GUNICORN_REGISTRY_TIMEOUT: 300
GUNICORN_WEB_TIMEOUT: 60
# ...
```

### Search configuration fields { #config-fields-search }

The following configuration fields define how search results are paginated in the Project Quay user interface. 

**Search configuration fields**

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
  <td><strong>SEARCH_MAX_RESULT_PAGE_COUNT</strong></td>
  <td>Number</td>
  <td>Maximum number of pages the user can paginate in search before they are limited<br><br><strong>Default:</strong> 10</td>
</tr>
<tr>
  <td><strong>SEARCH_RESULTS_PER_PAGE</strong></td>
  <td>Number</td>
  <td>Number of results returned per page by search page<br><br><strong>Default:</strong> 10</td>
</tr>
</tbody>
</table>


```yaml title="Search example YAML"
# ...
SEARCH_MAX_RESULT_PAGE_COUNT: 10
SEARCH_RESULTS_PER_PAGE: 10
# ...
```

### Storage and Data Management { #config-fields-storage-overview }

This section describes the configuration fields that govern how Project Quay stores, manages, and audits data.

#### Image storage features { #config-fields-storage-features }

The following configuration fields enable repository mirroring, storage proxying, and automatic storage replication features. These features allow you to enhance scalability, resilience, and flexibility when managing container image data. 

**Storage configuration features**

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
  <td><strong>FEATURE_REPO_MIRROR</strong></td>
  <td>Boolean</td>
  <td>If set to true, enables repository mirroring.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_PROXY_STORAGE</strong></td>
  <td>Boolean</td>
  <td>Whether to proxy all direct download URLs in storage through NGINX.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_STORAGE_REPLICATION</strong></td>
  <td>Boolean</td>
  <td>Whether to automatically replicate between storage engines.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="Image storage example YAML"
# ...
FEATURE_REPO_MIRROR: true
FEATURE_PROXY_STORAGE: false
FEATURE_STORAGE_REPLICATION: true
# ...
```

#### Action log storage configuration fields { #config-fields-actionlog }

The following configuration fields control how Project Quay stores, exports, rotates, and audits action logs for registry activity. You can use these fields to export or forward logs to external systems like Elasticsearch or Splunk for advanced analysis, auditing, or compliance.

**Action log storage configuration fields**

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
  <td><strong>FEATURE_LOG_EXPORT</strong></td>
  <td>Boolean</td>
  <td>Whether to allow exporting of action logs.<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>LOGS_MODEL</strong></td>
  <td>String</td>
  <td>Specifies the preferred method for handling log data. <strong>Values:</strong> One of <code>database</code>, <code>transition_reads_both_writes_es</code>, <code>elasticsearch</code>, <code>splunk</code><br><br><strong>Default:</strong> <code>database</code></td>
</tr>
<tr>
  <td><strong>LOGS_MODEL_CONFIG</strong></td>
  <td>Object</td>
  <td>Logs model config for action logs.</td>
</tr>
<tr>
  <td><strong>ALLOW_WITHOUT_STRICT_LOGGING</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, if the external log system like Splunk or ElasticSearch is intermittently unavailable, allows users to push images normally. Events are logged to the stdout instead. Overrides <code>ALLOW_PULLS_WITHOUT_STRICT_LOGGING</code> if set.<br><br><strong>Default:</strong> False</td>
</tr>
</tbody>
</table>


```yaml title="Action log storage example YAML"
# ...
FEATURE_LOG_EXPORT: true
LOGS_MODEL: elasticsearch
LOGS_MODEL_CONFIG:
  elasticsearch:
    endpoint: http://elasticsearch.example.com:9200
    index_prefix: quay-logs
    username: elastic
    password: changeme
ALLOW_WITHOUT_STRICT_LOGGING: true
# ...
```

##### Action log rotation and archiving configuration { #action-log-rotation-archiving-configuration-fields }

This section describes configuration fields related to action log rotation and archiving in Project Quay. When enabled, older logs can be automatically rotated and archived to designated storage locations, helping to manage log retention and storage utilization efficiently.

**Action log rotation and archiving configuration**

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
  <td><strong>FEATURE_ACTION_LOG_ROTATION</strong></td>
  <td>Boolean</td>
  <td>Enabling log rotation and archival will move all logs older than 30 days to storage.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_ARCHIVE_LOCATION</strong></td>
  <td>String</td>
  <td>If action log archiving is enabled, the storage engine in which to place the archived data.<br><br><strong>Example:</strong>: <code>s3_us_east</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_ARCHIVE_PATH</strong></td>
  <td>String</td>
  <td>If action log archiving is enabled, the path in storage in which to place the archived data.<br><br><strong>Example:</strong> <code>archives/actionlogs</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_ROTATION_THRESHOLD</strong></td>
  <td>String</td>
  <td>The time interval after which to rotate logs.<br><br><strong>Example:</strong> <code>30d</code></td>
</tr>
</tbody>
</table>


```yaml title="Action log rotation and archiving example YAML"
# ...
FEATURE_ACTION_LOG_ROTATION: true
ACTION_LOG_ARCHIVE_LOCATION: s3_us_east
ACTION_LOG_ARCHIVE_PATH: archives/actionlogs
ACTION_LOG_ROTATION_THRESHOLD: 30d
# ...
```

##### Action log audit configuration { #action-log-audit-configuration-fields }

This section covers the configuration fields for audit logging within Project Quay. When enabled, audit logging tracks detailed user activity such as UI logins, logouts, and Docker logins for regular users, robot accounts, and token-based accounts.

**Audit logs configuration field**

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
  <td><strong>ACTION_LOG_AUDIT_LOGINS</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, tracks advanced events such as logging into, and out of, the UI, and logging in using Docker for regular users, robot accounts, and for application-specific token accounts.<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_AUDIT_LOGIN_FAILURES</strong></td>
  <td>Boolean</td>
  <td>Whether logging of failed logins attempts is enabled.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_AUDIT_PULL_FAILURES</strong></td>
  <td>Boolean</td>
  <td>Whether logging of failed image pull attempts is enabled.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_AUDIT_PUSH_FAILURES</strong></td>
  <td>Boolean</td>
  <td>Whether logging of failed image push attempts is enabled.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>ACTION_LOG_AUDIT_DELETE_FAILURES</strong></td>
  <td>Boolean</td>
  <td>Whether logging of failed image delete attempts is enabled.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="Audit logs configuration example YAML"
# ...
ACTION_LOG_AUDIT_LOGINS: true
ACTION_LOG_AUDIT_LOGIN_FAILURES: false
ACTION_LOG_AUDIT_PULL_FAILURES: false
ACTION_LOG_AUDIT_PUSH_FAILURES: false
ACTION_LOG_AUDIT_DELETE_FAILURES: false
# ...
```

**Additional resources**

- [Configuring action log storage for Elasticsearch and Splunk](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#proc_manage-log-storage)

#### Elasticsearch configuration fields  { #elasticsearch-log-configuration-fields }

The following configuration fields integrate Project Quay with an external Elasticsearch service. This enables storing and querying structured data such as action logs, repository events, and other operational records outside of the internal database.

**Logs model configuration (LOGS_MODEL_CONFIG) fields**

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
  <td><strong>LOGS_MODEL_CONFIG.elasticsearch_config.access_key</strong></td>
  <td>String</td>
  <td>Elasticsearch user (or IAM key for AWS ES).<br><br><strong>Example</strong>: <code>some_string</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.host</strong></td>
  <td>String</td>
  <td>Elasticsearch cluster endpoint.<br><br><strong>Example</strong>: <code>host.elasticsearch.example</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.index_prefix</strong></td>
  <td>String</td>
  <td>Prefix for Elasticsearch indexes.<br><br><strong>Example</strong>: <code>logentry_</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.index_settings</strong></td>
  <td>Object</td>
  <td>Index settings for Elasticsearch.</td>
</tr>
<tr>
  <td><strong>LOGS_MODEL_CONFIG.elasticsearch_config.use_ssl</strong></td>
  <td>Boolean</td>
  <td>Whether to use SSL for Elasticsearch.<br><br><strong>Default</strong>: <code>True</code><br><br><strong>Example</strong>: <code>True</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.secret_key</strong></td>
  <td>String</td>
  <td>Elasticsearch password (or IAM secret for AWS ES).<br><br><strong>Example</strong>: <code>some_secret_string</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.aws_region</strong></td>
  <td>String</td>
  <td>AWS region. <strong>Example</strong>: <code>us-east-1</code></td>
</tr>
<tr>
  <td><strong>.elasticsearch_config.port</strong></td>
  <td>Number</td>
  <td>Port of the Elasticsearch cluster. <strong>Example</strong>: <code>1234</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.aws_secret_key</strong></td>
  <td>String</td>
  <td>AWS secret key. <strong>Example</strong>: <code>some_secret_key</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.stream_name</strong></td>
  <td>String</td>
  <td>AWS Kinesis stream to send action logs to. <strong>Example</strong>: <code>logentry-kinesis-stream</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.aws_access_key</strong></td>
  <td>String</td>
  <td>AWS access key. <strong>Example</strong>: <code>some_access_key</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.retries</strong></td>
  <td>Number</td>
  <td>Max number of retry attempts for a single request. <strong>Example</strong>: <code>5</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.read_timeout</strong></td>
  <td>Number</td>
  <td>Read timeout in seconds. <strong>Example</strong>: <code>5</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.max_pool_connections</strong></td>
  <td>Number</td>
  <td>Max number of connections in the pool. <strong>Example</strong>: <code>10</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.aws_region</strong></td>
  <td>String</td>
  <td>AWS region. <strong>Example</strong>: <code>us-east-1</code></td>
</tr>
<tr>
  <td><strong>.kinesis_stream_config.connect_timeout</strong></td>
  <td>Number</td>
  <td>Connection timeout in seconds. <strong>Example</strong>: <code>5</code></td>
</tr>
<tr>
  <td><strong>.producer</strong></td>
  <td>String</td>
  <td>Logs producer type. <strong>Accepted values</strong>: <code>kafka</code>, <code>elasticsearch</code>, <code>kinesis_stream</code> <strong>Example</strong>: <code>kafka</code></td>
</tr>
<tr>
  <td><strong>.kafka_config.topic</strong></td>
  <td>String</td>
  <td>Kafka topic used to publish log entries. <strong>Example</strong>: <code>logentry</code></td>
</tr>
<tr>
  <td><strong>.kafka_config.bootstrap_servers</strong></td>
  <td>Array</td>
  <td>List of Kafka brokers used to bootstrap the client.</td>
</tr>
<tr>
  <td><strong>.kafka_config.max_block_seconds</strong></td>
  <td>Number</td>
  <td>Max seconds to block during a <code>send()</code> operation. <strong>Example</strong>: <code>10</code></td>
</tr>
</tbody>
</table>


```yaml title="Elasticsearch example YAML"
# ...
FEATURE_LOG_EXPORT: true
LOGS_MODEL: elasticsearch
LOGS_MODEL_CONFIG:
  producer: elasticsearch
  elasticsearch_config:
    access_key: elastic_user
    secret_key: elastic_password
    host: es.example.com
    port: 9200
    use_ssl: true
    aws_region: us-east-1
    index_prefix: logentry_
    index_settings:
      number_of_shards: 3
      number_of_replicas: 1
ALLOW_WITHOUT_STRICT_LOGGING: true
# ...
```

##### Splunk configuration fields { #splunk-configuration-fields }

The following configuration fields export Project Quay action logs to a Splunk endpoint. This configuration allows audit and event logs to be sent to an external Splunk server for centralized analysis, search, and long-term storage.

**Splunk configuration fields**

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
  <td><strong>producer</strong></td>
  <td>String</td>
  <td>Must be set to <code>splunk</code> when configuring Splunk as the log exporter.</td>
</tr>
<tr>
  <td><strong>splunk_config</strong></td>
  <td>Object</td>
  <td>Logs model configuration for Splunk action logs or Splunk cluster configuration.</td>
</tr>
<tr>
  <td><strong>.host</strong></td>
  <td>String</td>
  <td>The Splunk cluster endpoint.</td>
</tr>
<tr>
  <td><strong>.port</strong></td>
  <td>Integer</td>
  <td>The port number for the Splunk management cluster endpoint.</td>
</tr>
<tr>
  <td><strong>.bearer_token</strong></td>
  <td>String</td>
  <td>The bearer token used for authentication with Splunk.</td>
</tr>
<tr>
  <td><strong>.verify_ssl</strong></td>
  <td>Boolean</td>
  <td>Enable (<code>True</code>) or disable (<code>False</code>) TLS/SSL verification for HTTPS connections.</td>
</tr>
<tr>
  <td><strong>.index_prefix</strong></td>
  <td>String</td>
  <td>The index prefix used by Splunk.</td>
</tr>
<tr>
  <td><strong>.ssl_ca_path</strong></td>
  <td>String</td>
  <td>The relative container path to a <code>.pem</code> file containing the certificate authority (CA) for SSL validation.</td>
</tr>
<tr>
  <td><strong>.search_timeout</strong></td>
  <td>Integer</td>
  <td>The timeout for Splunk search queries in seconds. Increase for slow Splunk clusters or complex queries.</td>
</tr>
<tr>
  <td><strong>.max_results</strong></td>
  <td>Integer</td>
  <td>The maximum number of results to return per search query. Larger values require more memory.</td>
</tr>
<tr>
  <td><strong>.export_batch_size</strong></td>
  <td>Integer</td>
  <td>The batch size for log export operations.</td>
</tr>
</tbody>
</table>


```yaml title="Splunk configuration example YAML"
# ...
LOGS_MODEL: splunk
LOGS_MODEL_CONFIG:
    producer: splunk
    splunk_config:
        host: http://<user_name>.remote.csb
        port: 8089
        bearer_token: <bearer_token>
        url_scheme: <http/https>
        verify_ssl: False
        index_prefix: <splunk_log_index_name>
        ssl_ca_path: <location_to_ssl-ca-cert.pem>
        search_timeout: 60
        max_results: 10000
        export_batch_size: 5000
# ...
```

###### Splunk HEC configuration fields { #splunk-hec-configuration-fields }

The following fields are available when configuring Splunk HTTP Event Collector (HEC) for Project Quay.

**Splunk HEC configuration fields**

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
  <td><strong>producer</strong></td>
  <td>String</td>
  <td>Must be set to <code>splunk_hec</code> when configuring Splunk HTTP Event Collector (HEC).</td>
</tr>
<tr>
  <td><strong>splunk_hec_config</strong></td>
  <td>Object</td>
  <td>Logs model configuration for Splunk HTTP Event Collector action logs.</td>
</tr>
<tr>
  <td><strong>.host</strong></td>
  <td>String</td>
  <td>Splunk cluster endpoint.</td>
</tr>
<tr>
  <td><strong>.port</strong></td>
  <td>Integer</td>
  <td>Splunk management cluster endpoint port.</td>
</tr>
<tr>
  <td><strong>.hec_token</strong></td>
  <td>String</td>
  <td>HEC token used for authenticating with Splunk.</td>
</tr>
<tr>
  <td><strong>.url_scheme</strong></td>
  <td>String</td>
  <td>URL scheme to access the Splunk service. Use <code>https</code> if Splunk is behind SSL/TLS.</td>
</tr>
<tr>
  <td><strong>.verify_ssl</strong></td>
  <td>Boolean</td>
  <td>Enable (<code>True</code>) or disable (<code>False</code>) SSL/TLS verification for HTTPS connections.</td>
</tr>
<tr>
  <td><strong>.index</strong></td>
  <td>String</td>
  <td>The Splunk index to use for log storage.</td>
</tr>
<tr>
  <td><strong>.splunk_host</strong></td>
  <td>String</td>
  <td>The hostname to assign to the logged event.</td>
</tr>
<tr>
  <td><strong>.splunk_sourcetype</strong></td>
  <td>String</td>
  <td>The Splunk <code>sourcetype</code> to associate with the event.</td>
</tr>
<tr>
  <td><strong>.timeout</strong></td>
  <td>Integer</td>
  <td>Timeout in seconds for HTTP requests to Splunk HEC endpoint. Prevents requests from hanging indefinitely when Splunk is unresponsive.</td>
</tr>
<tr>
  <td><strong>.search_timeout</strong></td>
  <td>Integer</td>
  <td>The timeout for Splunk search queries in seconds. Increase for slow Splunk clusters or complex queries.</td>
</tr>
<tr>
  <td><strong>.max_results</strong></td>
  <td>Integer</td>
  <td>The maximum number of results to return per search query. Larger values require more memory.</td>
</tr>
<tr>
  <td><strong>.export_batch_size</strong></td>
  <td>Integer</td>
  <td>The batch size for log export operations.</td>
</tr>
<tr>
  <td><strong>.search_host</strong></td>
  <td>String</td>
  <td>The Splunk management host for search API. Defaults to HEC host if not specified.</td>
</tr>
<tr>
  <td><strong>.search_port</strong></td>
  <td>Integer</td>
  <td>The Splunk management port for search API. Defaults to 8089 if not specified.</td>
</tr>
<tr>
  <td><strong>.search_token</strong> (Optional)</td>
  <td>String</td>
  <td>The bearer token for Splunk search API. Required because HEC tokens are ingest-only and cannot search.</td>
</tr>
</tbody>
</table>


```yaml title="Splunk HEC example YAML"
# ...
LOGS_MODEL: splunk
LOGS_MODEL_CONFIG:
  producer: splunk_hec
  splunk_hec_config:
    host: prd-p-aaaaaq.splunkcloud.com
    port: 8088
    hec_token: 12345678-1234-1234-1234-1234567890ab
    url_scheme: https
    verify_ssl: False
    index: quay
    splunk_host: quay-dev
    splunk_sourcetype: quay_logs
    timeout: 10
    search_token: <bearer_token>
    search_host: <splunk.example.com>
    search_port: 8089
    search_timeout: 60
    max_results: 10000
    export_batch_size: 5000
# ...
```

### Builds and Automation { #config-fields-builds-automation }

The following configuration fields manage automated builds within Project Quay. These settings control how Dockerfile builds are triggered, processed, and stored, and how build logs are managed and accessed.

You can use these fields to:

- Enable or disable automated builds from source repositories.
- Configure the behavior and resource management of the build manager.
- Control access to and retention of build logs for auditing or debugging purposes.

These options help you streamline your CI/CD pipeline, enforce build policies, and retain visibility into your build history across the registry.

**Additional resources**

- [Builders and automation](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/builders_and_image_automation/index)

#### Dockerfile build triggers fields { #config-fields-dockerfile-build }

The following configuration fields are used to enable and manage automated builds in Project Quay from Dockerfiles and source code repositories. 

Use these fields to define build behavior, enable or disable support for GitHub, GitLab, and Bitbucket triggers, and provide OAuth credentials and endpoints.

**Dockerfile build support**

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
  <td><strong>FEATURE_BUILD_SUPPORT</strong></td>
  <td>Boolean</td>
  <td>Whether to support Dockerfile build.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>SUCCESSIVE_TRIGGER_FAILURE_DISABLE_THRESHOLD</strong></td>
  <td>Number</td>
  <td>If not set to <code>None</code>, the number of successive failures that can occur before a build trigger is automatically disabled.<br><br><strong>Default:</strong>  <code>100</code></td>
</tr>
<tr>
  <td><strong>SUCCESSIVE_TRIGGER_INTERNAL_ERROR_DISABLE_THRESHOLD</strong></td>
  <td>Number</td>
  <td>If not set to <code>None</code>, the number of successive internal errors that can occur before a build trigger is automatically disabled<br><br><strong>Default:</strong>  <code>5</code></td>
</tr>
</tbody>
</table>


```yaml title="Dockerfile build support example YAML"
# ...
FEATURE_BUILD_SUPPORT: true
SUCCESSIVE_TRIGGER_FAILURE_DISABLE_THRESHOLD: 100
SUCCESSIVE_TRIGGER_INTERNAL_ERROR_DISABLE_THRESHOLD: 5
# ...
```

**GitHub build triggers**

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
  <td><strong>FEATURE_GITHUB_BUILD</strong></td>
  <td>Boolean</td>
  <td>Whether to support GitHub build triggers.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>GITHUB_TRIGGER_CONFIG</strong></td>
  <td>Object</td>
  <td>Configuration for using GitHub Enterprise for build triggers.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.GITHUB_ENDPOINT</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The endpoint for GitHub Enterprise. <strong>Example:</strong> <code>https://github.com/</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.API_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint of the GitHub Enterprise API to use. Must be overridden for <code>github.com</code>. <strong>Example</strong>: <code>https://api.github.com/</code></td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_ID</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client ID for this Project Quay instance; this cannot be shared with <code>GITHUB_LOGIN_CONFIG</code>.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_SECRET</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client secret for this Project Quay instance.</td>
</tr>
</tbody>
</table>


```yaml title="Github build triggers example YAML"
# ...
FEATURE_GITHUB_BUILD: true
GITHUB_TRIGGER_CONFIG:
  GITHUB_ENDPOINT: https://github.com/
  API_ENDPOINT: https://api.github.com/
  CLIENT_ID: your-client-id
  CLIENT_SECRET: your-client-secret
# ...
```

**BitBucket build triggers**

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
  <td><strong>FEATURE_BITBUCKET_BUILD</strong></td>
  <td>Boolean</td>
  <td>Whether to support Bitbucket build triggers.<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>BITBUCKET_TRIGGER_CONFIG</strong></td>
  <td>Object</td>
  <td>Configuration for using BitBucket for build triggers.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CONSUMER_KEY</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered consumer key (client ID) for this Project Quay instance.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CONSUMER_SECRET</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered consumer secret (client secret) for this  Project Quay instance.</td>
</tr>
</tbody>
</table>


```yaml title="Bitbucket build triggers example YAML"
# ...
FEATURE_BITBUCKET_BUILD: true
BITBUCKET_TRIGGER_CONFIG:
  CONSUMER_KEY: <your_consumer_key>
  CONSUMER_SECRET: <your-consumer-secret>
# ...
```

**GitLab build triggers**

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
  <td><strong>FEATURE_GITLAB_BUILD</strong></td>
  <td>Boolean</td>
  <td>Whether to support GitLab build triggers.<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>GITLAB_TRIGGER_CONFIG</strong></td>
  <td>Object</td>
  <td>Configuration for using Gitlab for build triggers.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.GITLAB_ENDPOINT</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The endpoint at which Gitlab Enterprise is running.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_ID</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client ID for this Project Quay instance.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160;<strong>.CLIENT_SECRET</strong> &#160;&#160;&#160;(Required)</td>
  <td>String</td>
  <td>The registered client secret for this Project Quay instance.</td>
</tr>
</tbody>
</table>


```yaml title="GitLab build triggers example YAML"
# ...
FEATURE_GITLAB_BUILD: true
GITLAB_TRIGGER_CONFIG:
  GITLAB_ENDPOINT: https://gitlab.example.com/
  CLIENT_ID: <your_gitlab_client_id>
  CLIENT_SECRET: <your_gitlab_client_secret>
# ...
```

#### Build manager configuration fields { #config-fields-build-manager }

The following configuration fields control how the build manager component of Project Quay orchestrates and manages container image builds. 

Use these fields for Redis coordination, executor backends such as Kubernetes or EC2, builder image configuration, and advanced scheduling and retry policies. You must configure to align with your infrastructure environment and workload requirements.

**Build manager configuration fields**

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
  <td><strong>ALLOWED_WORKER_COUNT</strong></td>
  <td>String</td>
  <td>Defines how many Build Workers are instantiated per Project Quay pod. Typically set to <code>1</code>.</td>
</tr>
<tr>
  <td><strong>ORCHESTRATOR_PREFIX</strong></td>
  <td>String</td>
  <td>Defines a unique prefix to be added to all Redis keys. This is useful to isolate Orchestrator values from other Redis keys.</td>
</tr>
<tr>
  <td><strong>REDIS_HOST</strong></td>
  <td>Object</td>
  <td>The hostname for your Redis service.</td>
</tr>
<tr>
  <td><strong>REDIS_PASSWORD</strong></td>
  <td>String</td>
  <td>The password to authenticate into your Redis service.</td>
</tr>
<tr>
  <td><strong>REDIS_SSL</strong></td>
  <td>Boolean</td>
  <td>Defines whether or not your Redis connection uses SSL/TLS.</td>
</tr>
<tr>
  <td><strong>REDIS_SKIP_KEYSPACE_EVENT_SETUP</strong></td>
  <td>Boolean</td>
  <td>By default, Project Quay does not set up the keyspace events required for key events at runtime. To do so, set <code>REDIS_SKIP_KEYSPACE_EVENT_SETUP</code> to <code>False</code>.</td>
</tr>
<tr>
  <td><strong>EXECUTOR</strong></td>
  <td>String</td>
  <td>Starts a definition of an Executor of this type.  Valid values are <code>kubernetes</code> and <code>ec2</code>.</td>
</tr>
<tr>
  <td><strong>BUILDER_NAMESPACE</strong></td>
  <td>String</td>
  <td>Kubernetes namespace where Project Quay Builds will take place.</td>
</tr>
<tr>
  <td><strong>K8S_API_SERVER</strong></td>
  <td>Object</td>
  <td>Hostname for API Server of the OpenShift Container Platform cluster where Builds will take place.</td>
</tr>
<tr>
  <td><strong>K8S_API_TLS_CA</strong></td>
  <td>Object</td>
  <td>The filepath in the <code>Quay</code> container of the Build cluster's CA certificate for the <code>Quay</code> application to trust when making API calls.</td>
</tr>
<tr>
  <td><strong>KUBERNETES_DISTRIBUTION</strong></td>
  <td>String</td>
  <td>Indicates which type of Kubernetes is being used. Valid values are <code>openshift</code> and <code>k8s</code>.</td>
</tr>
<tr>
  <td>*CONTAINER_**</td>
  <td>Object</td>
  <td>Define the resource requests and limits for each <code>build</code> pod.</td>
</tr>
<tr>
  <td>*NODE_SELECTOR_**</td>
  <td>Object</td>
  <td>Defines the node selector label name-value pair where <code>build</code> Pods should be scheduled.</td>
</tr>
<tr>
  <td><strong>CONTAINER_RUNTIME</strong></td>
  <td>Object</td>
  <td>Specifies whether the Builder should run <code>docker</code> or <code>podman</code>.  Customers using Red Hat's <code>quay-builder</code> image should set this to <code>podman</code>.</td>
</tr>
<tr>
  <td><strong>SERVICE_ACCOUNT_NAME/SERVICE_ACCOUNT_TOKEN</strong></td>
  <td>Object</td>
  <td>Defines the Service Account name or token that will be used by <code>build</code> pods.</td>
</tr>
<tr>
  <td><strong>QUAY_USERNAME/QUAY_PASSWORD</strong></td>
  <td>Object</td>
  <td>Defines the registry credentials needed to pull the Project Quay build worker image that is specified in the <code>WORKER_IMAGE</code> field. Customers should provide a Red Hat Service Account credential as defined in the section "Creating Registry Service Accounts" against registry.redhat.io in the article at https://access.redhat.com/RegistryAuthentication.</td>
</tr>
<tr>
  <td><strong>WORKER_IMAGE</strong></td>
  <td>Object</td>
  <td>Image reference for the Project Quay Builder image. registry.redhat.io/quay/quay-builder</td>
</tr>
<tr>
  <td><strong>WORKER_TAG</strong></td>
  <td>Object</td>
  <td>Tag for the Builder image desired. The latest version is 5.</td>
</tr>
<tr>
  <td><strong>BUILDER_VM_CONTAINER_IMAGE</strong></td>
  <td>Object</td>
  <td>The full reference to the container image holding the internal VM needed to run each Project Quay Build. (<code>registry.redhat.io/quay/quay-builder-qemu-rhcos:5</code>).</td>
</tr>
<tr>
  <td><strong>SETUP_TIME</strong></td>
  <td>String</td>
  <td>Specifies the number of seconds at which a Build times out if it has not yet registered itself with the Build Manager. Defaults at <code>500</code> seconds. Builds that time out are attempted to be restarted three times. If the Build does not register itself after three attempts it is considered failed.</td>
</tr>
<tr>
  <td><strong>MINIMUM_RETRY_THRESHOLD</strong></td>
  <td>String</td>
  <td>This setting is used with multiple Executors. It indicates how many retries are attempted to start a Build before a different Executor is chosen. Setting to <code>0</code> means there are no restrictions on how many tries the build job needs to have. This value should be kept intentionally small (three or less) to ensure failovers happen quickly during infrastructure failures. You must specify a value for this setting. For example, <code>Kubernetes</code> is set as the first executor and <code>EC2</code> as the second executor. If you want the last attempt to run a job to always be executed on EC2 and not Kubernetes, you can set the Kubernetes executor's <code>MINIMUM_RETRY_THRESHOLD</code> to <code>1</code> and EC2's <code>MINIMUM_RETRY_THRESHOLD</code> to <code>0</code> (defaults to <code>0</code> if not set). In this case, the Kubernetes' <code>MINIMUM_RETRY_THRESHOLD</code> <strong>retries_remaining(1)</strong> would evaluate to <code>False</code>, therefore falling back to the second executor configured.</td>
</tr>
<tr>
  <td><strong>SSH_AUTHORIZED_KEYS</strong></td>
  <td>Object</td>
  <td>List of SSH keys to bootstrap in the <code>ignition</code> config. This allows other keys to be used to SSH into the EC2 instance or QEMU virtual machine (VM).</td>
</tr>
</tbody>
</table>


```yaml title="Build manager configuration fields"
# ...
ALLOWED_WORKER_COUNT: "1"
ORCHESTRATOR_PREFIX: "quaybuild:"
REDIS_HOST: redis.example.com
REDIS_PASSWORD: examplepassword
REDIS_SSL: true
REDIS_SKIP_KEYSPACE_EVENT_SETUP: false
EXECUTOR: kubernetes
BUILDER_NAMESPACE: quay-builder
K8S_API_SERVER: https://api.openshift.example.com:6443
K8S_API_TLS_CA: /etc/ssl/certs/ca.crt
KUBERNETES_DISTRIBUTION: openshift
CONTAINER_RUNTIME: podman
CONTAINER_MEMORY_LIMITS: 2Gi
NODE_SELECTOR_ROLE: quay-build-node
SERVICE_ACCOUNT_NAME: quay-builder-sa
QUAY_USERNAME: quayuser
QUAY_PASSWORD: quaypassword
WORKER_IMAGE: quay.io/quay/quay-builder
WORKER_TAG: latest
BUILDER_VM_CONTAINER_IMAGE: quay.io/quay/vm-builder:latest
SETUP_TIME: "500"
MINIMUM_RETRY_THRESHOLD: "1"
SSH_AUTHORIZED_KEYS:
  - ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEAsomekey user@example.com
  - ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEAnotherkey user2@example.com
# ...
```

#### Build logs configuration fields { #config-fields-build-logs }

The following configuration fields are used for managing build logs in Project Quay. These settings determine where build logs are archived, who can access them, and how they are stored.

**Build logs configuration fields**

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
  <td><strong>FEATURE_READER_BUILD_LOGS</strong></td>
  <td>Boolean</td>
  <td>If set to true, build logs can be read by those with <code>read</code> access to the repository, rather than only <code>write</code> access or <code>admin</code> access.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>LOG_ARCHIVE_LOCATION</strong></td>
  <td>String</td>
  <td>The storage location, defined in <code>DISTRIBUTED_STORAGE_CONFIG</code>, in which to place the archived build logs. <strong>Example:</strong> <code>s3_us_east</code></td>
</tr>
<tr>
  <td><strong>LOG_ARCHIVE_PATH</strong></td>
  <td>String</td>
  <td>The path under the configured storage engine in which to place the archived build logs in <code>.JSON</code> format. <strong>Example:</strong> <code>archives/buildlogs</code></td>
</tr>
</tbody>
</table>


```yaml title="Build logs example YAML"
# ...
FEATURE_READER_BUILD_LOGS: true
LOG_ARCHIVE_LOCATION: s3_us_east
LOG_ARCHIVE_PATH: archives/buildlogs
# ...
```

### Tag and image management { #config-fields-tag-image-mgmt }

The following configuration fields control how tags and images are managed within Project Quay. These settings help track image activity, automate image cleanup, and enforce tag policies.

You can use these fields to:

- Track image pull activity and display statistics in the web UI.
- Define expiration policies for untagged or outdated images.
- Enable immutable tag policies to prevent tag overwrites.

These options help maintain an up-to-date image registry environment.

#### Image activity tracking configuration fields { #config-fields-image-activity-tracking }

The following configuration fields are available to track image activities. When enabled, clear visibility into how often and when image tags are pulled are provided in the UI. 

**Image activity configuration fields**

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
  <td><strong>FEATURE_IMAGE_PULL_STATS</strong></td>
  <td>Boolean</td>
  <td>Whether to track and display image pull statistics.<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>REDIS_FLUSH_INTERVAL_SECONDS</strong></td>
  <td>Integer</td>
  <td>Interval, in seconds, at which the Redis flush worker clears old data. Shorter intervals keep data fresher and help prevent Redis from bloating, while longer intervals reduce flush frequency.<br><br><strong>Default:</strong> 300 (5 minutes)</td>
</tr>
<tr>
  <td><strong>PULL_METRICS_REDIS</strong></td>
  <td>Object</td>
  <td>Connection settings for the Redis database used to store image pull metrics. The <code>host</code> field specifies the Redis server hostname, and the optional <code>db</code> field identifies the Redis database index to use.<br><br><strong>Default:</strong> {"host": "<redis_host>", "password": "<redis_password>", "port": "<port>", "db": 1}</td>
</tr>
</tbody>
</table>


```yaml title="Image activity tracking example YAML"
# ...
FEATURE_IMAGE_PULL_STATS: true
REDIS_FLUSH_INTERVAL_SECONDS: 30
PULL_METRICS_REDIS:
    host: <redis_host>
    password: <redis_password>
    port: 6379
    db: 1
# ...
```

#### Tag expiration configuration fields { #config-fields-tag-expiration }

The following configuration fields are available to automate tag expiration and garbage collection. These features help manage storage usage by enabling cleanup of unused or expired tags based on defined policies.

**Tag expiration configuration fields**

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
  <td><strong>FEATURE_GARBAGE_COLLECTION</strong></td>
  <td>Boolean</td>
  <td>Whether garbage collection of repositories is enabled.<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>TAG_EXPIRATION_OPTIONS</strong> (Required)</td>
  <td>Array of string</td>
  <td>If enabled, the options that users can select for expiration of tags in their namespace. <strong>Pattern:</strong> <code>^[0-9]+(y|w|m|d|h|s)$</code></td>
</tr>
<tr>
  <td><strong>DEFAULT_TAG_EXPIRATION</strong> (Required)</td>
  <td>String</td>
  <td>The default, configurable tag expiration time for time machine. <strong>Pattern:</strong> <code>^[0-9]+(y\w|m|d|h|s)$</code><br><br><strong>Default:</strong>  <code>2w</code></td>
</tr>
<tr>
  <td><strong>FEATURE_CHANGE_TAG_EXPIRATION</strong></td>
  <td>Boolean</td>
  <td>Whether users and organizations are allowed to change the tag expiration for tags in their namespace.<br><br><strong>Default:</strong> True</td>
</tr>
<tr>
  <td><strong>FEATURE_AUTO_PRUNE</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, enables functionality related to the auto-pruning of tags.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>NOTIFICATION_TASK_RUN_MINIMUM_INTERVAL_MINUTES</strong></td>
  <td>Integer</td>
  <td>The interval, in minutes, that defines the frequency to re-run notifications for expiring images.<br><br><strong>Default:</strong> <code>300</code></td>
</tr>
<tr>
  <td><strong>DEFAULT_NAMESPACE_AUTOPRUNE_POLICY</strong></td>
  <td>Object</td>
  <td>The default organization-wide auto-prune policy.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160; <strong>.method: number_of_tags</strong></td>
  <td>Object</td>
  <td>The option specifying the number of tags to keep.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160; <strong>.value: <integer></strong></td>
  <td>Integer</td>
  <td>When used with <strong>method: number_of_tags</strong>, denotes the number of tags to keep. For example, to keep two tags, specify <code>2</code>.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160; <strong>.creation_date</strong></td>
  <td>Object</td>
  <td>The option specifying the duration of which to keep tags.</td>
</tr>
<tr>
  <td>&#160;&#160;&#160; <strong>.value: <integer></strong></td>
  <td>Integer</td>
  <td>When used with <strong>creation_date</strong>, denotes how long to keep tags. Can be set to seconds (<code>s</code>), days (<code>d</code>), months (<code>m</code>), weeks (<code>w</code>), or years (<code>y</code>). Must include a valid integer. For example, to keep tags for one year, specify <code>1y</code>.</td>
</tr>
<tr>
  <td><strong>AUTO_PRUNING_DEFAULT_POLICY_POLL_PERIOD</strong></td>
  <td>Integer</td>
  <td>The period in which the auto-pruner worker runs at the registry level. By default, it is set to run one time per day (one time per 24 hours). Value must be in seconds.</td>
</tr>
<tr>
  <td><strong>FEATURE_IMAGE_EXPIRY_TRIGGER</strong></td>
  <td>Boolean</td>
  <td>Allows users to set up notifications on image expiration. Notifications are only returned on the v2 UI.<br><br><strong>Default:</strong> False</td>
</tr>
</tbody>
</table>


```yaml title="Example tag expiration example YAML"
# ...
FEATURE_GARBAGE_COLLECTION: true
TAG_EXPIRATION_OPTIONS:
  - 1w
  - 2w
  - 1m
  - 90d
DEFAULT_TAG_EXPIRATION: 2w
FEATURE_CHANGE_TAG_EXPIRATION: true
FEATURE_AUTO_PRUNE: true
NOTIFICATION_TASK_RUN_MINIMUM_INTERVAL_MINUTES: 300
DEFAULT_NAMESPACE_AUTOPRUNE_POLICY:
  method: number_of_tags
  value: 10
AUTO_PRUNING_DEFAULT_POLICY_POLL_PERIOD: 86400
FEATURE_IMAGE_EXPIRY_TRIGGER: false
# ...
```

`DEFAULT_NAMESPACE_AUTOPRUNE_POLICY.value`
:   Specifies ten tags to remain.

```yaml title="Registry auto-prune policy by creation date example YAML"
# ...
DEFAULT_NAMESPACE_AUTOPRUNE_POLICY:
  method: creation_date
  value: 1y
# ...
```

`DEFAULT_NAMESPACE_AUTOPRUNE_POLICY.value`
:   Specifies tags to be pruned one year after their creation date.

#### Immutable tags configuration fields { #config-fields-immutable-tags }

The following configuration field is available to enable immutable tags. Immutable tag policies prevent tags from being overwritten in Project Quay.

**Immutable tags configuration field**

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
  <td><strong>FEATURE_IMMUTABLE_TAGS</strong></td>
  <td>Boolean</td>
  <td>Whether to enable immutability policies. Immutability can be set at the individual setting level and via a policy in the repository configuration by an administrator.<br><br><strong>Default:</strong> False</td>
</tr>
</tbody>
</table>


```yaml title="Immutable tags example YAML"
# ...
FEATURE_IMMUTABLE_TAGS: true
# ...
```

### Mirroring configuration fields for repositories { #config-fields-mirroring-repository }

Mirroring in Project Quay enables automatic synchronization of repositories with upstream sources. This feature is useful for maintaining local mirrors of remote container images, ensuring availability in disconnected environments or improving performance through caching.

**Additional resources**

- [Repository mirroring](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_architecture/index#arch-mirroring-intro)

**Mirroring configuration**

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
  <td><strong>FEATURE_REPO_MIRROR</strong></td>
  <td>Boolean</td>
  <td>Enable or disable repository mirroring.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_INTERVAL</strong></td>
  <td>Number</td>
  <td>The number of seconds between checking for repository mirror candidates.<br><br><strong>Default:</strong> 30</td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_SERVER_HOSTNAME</strong></td>
  <td>String</td>
  <td>Replaces the <code>SERVER_HOSTNAME</code> as the destination for mirroring.<br><br><strong>Default:</strong> None<br><br><strong>Example</strong>: <code>openshift-quay-service</code></td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_TLS_VERIFY</strong></td>
  <td>Boolean</td>
  <td>Require HTTPS and verify certificates of Quay registry during mirror.<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_ROLLBACK</strong></td>
  <td>Boolean</td>
  <td>When set to <code>True</code>, the repository rolls back after a failed mirror attempt.<br><br><strong>Default</strong>: <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_SPARSE_INDEX</strong></td>
  <td>Boolean</td>
  <td>Whether to allow sparse manifest indexes where not all architectures are required to be present.<br><br><strong>Default:</strong> False</td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_MAX_MANIFEST_LIST_SIZE</strong></td>
  <td>Integer</td>
  <td>Maximum size in bytes of manifest list JSON to parse during mirroring. Prevents DoS via oversized manifests.<br><br><strong>Default:</strong> <code>10485760</code> (10MB)</td>
</tr>
<tr>
  <td><strong>REPO_MIRROR_MAX_MANIFEST_ENTRIES</strong></td>
  <td>Integer</td>
  <td>Maximum number of manifest entries to process during architecture-filtered mirroring. Prevents DoS via manifest lists with excessive entries. <strong>Default:</strong> <code>1000</code></td>
</tr>
</tbody>
</table>


```yaml title="Mirroring configuration example YAML"
# ...
FEATURE_REPO_MIRROR: true
REPO_MIRROR_INTERVAL: 30
REPO_MIRROR_SERVER_HOSTNAME: "openshift-quay-service"
REPO_MIRROR_TLS_VERIFY: true
REPO_MIRROR_ROLLBACK: false
FEATURE_SPARSE_INDEX: true
REPO_MIRROR_MAX_MANIFEST_LIST_SIZE: 10485760
REPO_MIRROR_MAX_MANIFEST_ENTRIES: 1000
# ...
```

### Organization mirroring configuration fields { #config-fields-mirroring-organization }

The following configuration fields are used for organization-level mirroring intervals, batch sizes, and related proxy cache settings.

**Organization mirroring configuration fields**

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
  <td><strong>FEATURE_ORG_MIRROR</strong></td>
  <td>Boolean</td>
  <td>Enable or disable organization-level mirroring.<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_INTERVAL</strong></td>
  <td>Integer</td>
  <td>Worker processing interval in seconds.<br><br><strong>Default:</strong> 30</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_BATCH_SIZE</strong></td>
  <td>Integer</td>
  <td>Number of organization mirrors to process for each iteration. <strong>Default:</strong> 100</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_MAX_SYNC_DURATION</strong></td>
  <td>Integer</td>
  <td>Maximum sync duration in seconds.<br><br><strong>Default:</strong> 3600</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_DEFAULT_SKOPEO_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>Default skopeo timeout in seconds.<br><br><strong>Default</strong>: 300</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_DISCOVERY_TIMEOUT</strong></td>
  <td>Integer</td>
  <td>Discovery timeout in seconds.<br><br><strong>Default:</strong> 600</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_MAX_REPOS_PER_ORG</strong></td>
  <td>Integer</td>
  <td>Maximum repositories to discover for each organization.<br><br><strong>Default:</strong> 10000</td>
</tr>
<tr>
  <td><strong>ORG_MIRROR_MAX_RETRIES</strong></td>
  <td>Integer</td>
  <td>Maximum sync retries for a failure operation.<br><br><strong>Default:</strong> 3</td>
</tr>
<tr>
  <td><strong>SSRF_ALLOWED_HOSTS</strong></td>
  <td>List</td>
  <td>Allowed hosts for the Server Side Request Forgery (SSRF) protection. Use optional field to allow specific hosts to be accessed by the registry.</td>
</tr>
<tr>
  <td><strong>FEATURE_PROXY_CACHE</strong></td>
  <td>Boolean</td>
  <td>Enables Project Quay to act as a pull through cache for upstream registries.</td>
</tr>
<tr>
  <td><strong>FEATURE_REPO_MIRROR</strong></td>
  <td>Boolean</td>
  <td>Enable or disable repository mirroring.</td>
</tr>
</tbody>
</table>


```yaml title="Organization mirroring configuration example YAML"
# ...
FEATURE_ORG_MIRROR: true
ORG_MIRROR_INTERVAL: 60
ORG_MIRROR_BATCH_SIZE: 100
ORG_MIRROR_MAX_SYNC_DURATION: 3600
ORG_MIRROR_DEFAULT_SKOPEO_TIMEOUT: 600
ORG_MIRROR_DISCOVERY_TIMEOUT: 600
ORG_MIRROR_MAX_REPOS_PER_ORG: 5000
ORG_MIRROR_MAX_RETRIES: 3
SSRF_ALLOWED_HOSTS:
    - harbor.example.lab
FEATURE_PROXY_CACHE: true
FEATURE_REPO_MIRROR: true
# ...
```

### ModelCache configuration fields { #config-fields-modelcache }

ModelCache is a caching mechanism used by Project Quay to store accessed data and reduce database load. Quay supports multiple backends for caching, including the default Memcache, as well as Redis and Redis Cluster.

- **Memcache** (default): requires no additional configuration.
- **Redis**: can be configured as a single instance or with a read-only replica.
- **Redis Cluster**: provides high availability and sharding for larger deployments.

!!! note

    On Project Quay on OpenShift Container Platform 5 and later, the Operator can manage Redis-backed data model caching through the `cache` component of the `QuayRegistry` custom resource. If you provide a customized `DATA_MODEL_CACHE_CONFIG` while Redis is managed, set `cache` to `managed: false`. During an upgrade from 3.18, that change requires the 5 Operator and CRD; the 3.18 CRD does not accept the `cache` component. For upgrade requirements, see [Preparing a custom data model cache configuration before upgrading to Project Quay 5](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/upgrade_red_hat_quay/index#upgrading-cache-component-custom-config).

**ModelCache configuration fields**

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
  <td><strong>DATA_MODEL_CACHE_CONFIG.engine</strong></td>
  <td>String</td>
  <td>The cache backend engine. <strong>Values:</strong> <code>memcache</code>, <code>redis</code>, <code>rediscluster</code> <strong>Default:</strong> <code>memcache</code></td>
</tr>
<tr>
  <td><strong>.redis_config.primary.host</strong></td>
  <td>String</td>
  <td>The hostname of the primary Redis instance when using the <code>redis</code> engine.</td>
</tr>
<tr>
  <td><strong>.redis_config.primary.port</strong></td>
  <td>Number</td>
  <td>The port used by the primary Redis instance.</td>
</tr>
<tr>
  <td><strong>.redis_config.primary.password</strong></td>
  <td>String</td>
  <td>The password for authenticating with the primary Redis instance. Only required if <code>ssl</code> is set to <code>True</code>.</td>
</tr>
<tr>
  <td><strong>.redis_config.primary.ssl</strong></td>
  <td>Boolean</td>
  <td>Whether to use SSL/TLS for the primary Redis connection.</td>
</tr>
<tr>
  <td><strong>.redis_config.startup_nodes</strong></td>
  <td>Array of Map</td>
  <td>For <code>rediscluster</code> engine. The list of initial Redis cluster nodes with <code>host</code> and <code>port</code>.</td>
</tr>
<tr>
  <td><strong>redis_config.password</strong></td>
  <td>String</td>
  <td>Password used for authentication with the Redis cluster. Required if <code>ssl</code> is <code>True</code>.</td>
</tr>
<tr>
  <td><strong>.redis_config.read_from_replicas</strong></td>
  <td>Boolean</td>
  <td>Whether to allow read operations from Redis cluster replicas.</td>
</tr>
<tr>
  <td><strong>.redis_config.skip_full_coverage_check</strong></td>
  <td>Boolean</td>
  <td>If set to true, skips the Redis cluster full coverage check.</td>
</tr>
<tr>
  <td><strong>.redis_config.ssl</strong></td>
  <td>Boolean</td>
  <td>Whether to use SSL/TLS for Redis cluster communication.</td>
</tr>
<tr>
  <td><strong>.replica.host</strong></td>
  <td>String</td>
  <td>The hostname of the Redis replica instance. Optional.</td>
</tr>
<tr>
  <td><strong>.replica.port</strong></td>
  <td>Number</td>
  <td>The port used by the Redis replica instance.</td>
</tr>
<tr>
  <td><strong>.replica.password</strong></td>
  <td>String</td>
  <td>The password for the Redis replica. Required if <code>ssl</code> is <code>True</code>.</td>
</tr>
<tr>
  <td><strong>.replica.ssl</strong></td>
  <td>Boolean</td>
  <td>Whether to use SSL/TLS for the Redis replica connection.</td>
</tr>
</tbody>
</table>


```yaml title="Single Redis with optional replica example YAML"
# ...
DATA_MODEL_CACHE_CONFIG:
  engine: redis
  redis_config:
    primary:
      host: <redis-primary.example.com>
      port: 6379
      password: <redis_password>>
      ssl: true
    replica:
      host: <redis-replica.example.com>
      port: 6379
      password: <redis_password>
      ssl: true
# ...
```

```yaml title="Clustered Redis example YAML"
# ...
DATA_MODEL_CACHE_CONFIG:
  engine: <rediscluster>
  redis_config:
    startup_nodes:
      - host: <redis-node-1.example.com>
        port: 6379
      - host: <redis-node-2.example.com>
        port: 6379
    password: <cluster_password>
    read_from_replicas: true
    skip_full_coverage_check: true
    ssl: true
# ...
```

### Scanner and Metadata { #config-fields-scanner-metadata }

The following configuration fields connect vulnerability scanning, model card metadata, and OCI artifact referrers in Project Quay.

These settings enable enhanced visibility and security by providing Project Quay with the following options:

- Integrating with a vulnerability scanner to assess container images for known CVEs.
- Rendering AI/ML model metadata through model cards stored in the registry.
- Exposing relationships between container artifacts using the Referrers API, aligning with the OCI artifact specification.

Collectively, these features help improve software supply chain transparency, enforce security policies, and support emerging metadata-driven workflows.

#### Clair security scanner configuration fields { #config-fields-scanner }

The following configuration fields control how the Clair security scanner is enabled, how frequently it indexes new content, which endpoints are used, and how notifications are handled.

**Security scanner configuration**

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
  <td><strong>FEATURE_SECURITY_SCANNER</strong></td>
  <td>Boolean</td>
  <td>Enable or disable the security scanner <strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>FEATURE_SECURITY_NOTIFICATIONS</strong></td>
  <td>Boolean</td>
  <td>If the security scanner is enabled, turn on or turn off security notifications <strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_V4_REINDEX_THRESHOLD</strong></td>
  <td>String</td>
  <td>This parameter is used to determine the minimum time, in seconds, to wait before re-indexing a manifest that has either previously failed or has changed states since the last indexing. The data is calculated from the <code>last_indexed datetime</code> in the <strong>manifestsecuritystatus</strong> table. This parameter is used to avoid trying to re-index every failed manifest on every indexing run. The default time to re-index is 300 seconds.</td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_V4_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint for the V4 security scanner <strong>Pattern:</strong> <code>^http(s)?://(.)+$</code> <strong>Example:</strong> <code>http://192.168.99.101:6060</code></td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_V4_PSK</strong></td>
  <td>String</td>
  <td>The generated pre-shared key (PSK) for Clair // TODO 36 Check that SECURITY_SCANNER_NOTIFICATIONS can be dropped //</td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_NOTIFICATIONS</strong></td>
  <td>String</td>
  <td></td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_ENDPOINT</strong></td>
  <td>String</td>
  <td>The endpoint for the V2 security scanner <strong>Pattern:</strong> <code>^http(s)?://(.)+$</code> <strong>Example:</strong> <code>http://192.168.99.100:6060</code></td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_INDEXING_INTERVAL</strong></td>
  <td>Integer</td>
  <td>This parameter is used to determine the number of seconds between indexing intervals in the security scanner. When indexing is triggered, Project Quay will query its database for manifests that must be indexed by Clair. These include manifests that have not yet been indexed and manifests that previously failed indexing. <strong>Default:</strong> 30</td>
</tr>
<tr>
  <td><strong>FEATURE_SECURITY_SCANNER_NOTIFY_ON_NEW_INDEX</strong></td>
  <td>Boolean</td>
  <td>Whether to allow sending notifications about vulnerabilities for new pushes.<br><br><strong>Default</strong>: <code>True</code></td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_V4_MANIFEST_CLEANUP</strong></td>
  <td>Boolean</td>
  <td>Whether the Project Quay garbage collector removes manifests that are not referenced by other tags or manifests.<br><br><strong>Default</strong>: <code>True</code></td>
</tr>
<tr>
  <td><strong>NOTIFICATION_MIN_SEVERITY_ON_NEW_INDEX</strong></td>
  <td>String</td>
  <td>Set minimal security level for new notifications on detected vulnerabilities. Avoids creation of large number of notifications after first index. If not defined, defaults to <code>High</code>. Available options include <code>Critical</code>, <code>High</code>, <code>Medium</code>, <code>Low</code>, <code>Negligible</code>, and <code>Unknown</code>.</td>
</tr>
<tr>
  <td><strong>SECURITY_SCANNER_V4_INDEX_MAX_LAYER_SIZE</strong></td>
  <td>String</td>
  <td>The maximum layer size allowed for indexing. If the layer size exceeds the configured size, the Project Quay UI returns the following message: <code>The manifest for this tag has layer(s) that are too large to index by the Quay Security Scanner</code>. The default is <code>8G</code>, and the maximum recommended is <code>10G</code>. Accepted values are <code>B</code>, <code>K</code>, <code>M</code>, <code>T</code>, and <code>G</code>.<br><br><strong>Default</strong>: <code>8G</code></td>
</tr>
</tbody>
</table>


```yaml title="Security scanner YAML configuration"
# ...
FEATURE_SECURITY_NOTIFICATIONS: true
FEATURE_SECURITY_SCANNER: true
FEATURE_SECURITY_SCANNER_NOTIFY_ON_NEW_INDEX: true
...
SECURITY_SCANNER_INDEXING_INTERVAL: 30
SECURITY_SCANNER_V4_MANIFEST_CLEANUP: true
SECURITY_SCANNER_V4_ENDPOINT: http://quay-server.example.com:8081
SECURITY_SCANNER_V4_PSK: MTU5YzA4Y2ZkNzJoMQ==
SERVER_HOSTNAME: quay-server.example.com
SECURITY_SCANNER_V4_INDEX_MAX_LAYER_SIZE: 8G
# ...
```

Recommended maximum is `10G`.

##### Re-indexing with Clair v4 { #reindexing-clair-v4 }

When Clair v4 indexes a manifest, the result should be deterministic. For example, the same manifest should produce the same index report. This is true until the scanners are changed, as using different scanners will produce different information relating to a specific manifest to be returned in the report. Because of this, Clair v4 exposes a state representation of the indexing engine (`/indexer/api/v1/index_state`) to determine whether the scanner configuration has been changed.

Project Quay leverages this index state by saving it to the index report when parsing to Quay’s database. If this state has changed since the manifest was previously scanned, Project Quay will attempt to re-index that manifest during the periodic indexing process.

By default this parameter is set to 30 seconds. Users might decrease the time if they want the indexing process to run more frequently, for example, if they did not want to wait 30 seconds to see security scan results in the UI after pushing a new tag. Users can also change the parameter if they want more control over the request pattern to Clair and the pattern of database operations being performed on the Project Quay database.

#### Model card rendering configuration fields { #config-fields-model-card-rendering }

The following configuration fields enable Project Quay to display Model Card metadata in the UI for OCI-compliant machine learning images. 

Model Cards are a form of metadata documentation commonly used in machine learning workflows to improve the visibility and management of model-related content within OCI-compliant images.

**Model card rendering configuration fields**

| Field                             | Type    | Description                                                                                 |
| --------------------------------- | ------- | ------------------------------------------------------------------------------------------- |
| **FEATURE_UI_MODELCARD**          | Boolean | Enables **Model Card** image tab in UI. Defaults to `True`.                                 |
| **UI_MODELCARD_ARTIFACT_TYPE**    | String  | Defines the model card artifact type.                                                       |
| **UI_MODELCARD_ANNOTATION**       | Object  | This optional field  defines the layer annotation of the model card stored in an OCI image. |
| **UI_MODELCARD_LAYER_ANNOTATION** | Object  | This optional field defines the layer annotation of the model card stored in an OCI image.  |

```yaml title="Model card example YAML"
FEATURE_UI_MODELCARD: true
UI_MODELCARD_ARTIFACT_TYPE: application/x-mlmodel
UI_MODELCARD_ANNOTATION:
  org.opencontainers.image.description: "Model card metadata"
UI_MODELCARD_LAYER_ANNOTATION:
  org.opencontainers.image.title: README.md
```

where:

`FEATURE_UI_MODELCARD`
:   Specifies enabling the **Model Card** image tab in the UI.

`UI_MODELCARD_ARTIFACT_TYPE`
:   Specifies the model card artifact type. In this example, the artifact type is `application/x-mlmodel`.

`UI_MODELCARD_ANNOTATION`
:   Specifies manifest-level annotation lookup when an image does not have an `artifactType` defined. If a matching annotation is found, the system then searches for a layer with an annotation matching `UI_MODELCARD_LAYER_ANNOTATION`. This field is optional.

`UI_MODELCARD_LAYER_ANNOTATION`
:   Specifies the layer annotation used to locate the specific layer containing the model card when an image has an `artifactType` defined and multiple layers. This field is optional.

**Additional resources**

- [View model card information by using the UI](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/use_red_hat_quay/index#viewing-model-card-information)
- [Create a repository by using Skopeo](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/use_red_hat_quay/index#creating-an-image-repository-via-skopeo-copy)

#### Open Container Initiative referrers API configuration field { #other-oci-artifacts-with-quay }

The following configuration field enables the OCI referrers API to retrieve and manage artifact referrers attached to container images. This configuration field can help improve container image management.

**Additional resources**

- [Attaching referrers to an image](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/use_red_hat_quay/index#oci-intro)

**Referrers API configuration field**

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
  <td><strong>FEATURE_REFERRERS_API</strong></td>
  <td>Boolean</td>
  <td>Enables OCI 1.1's referrers API.</td>
</tr>
</tbody>
</table>


```yaml title="OCI referrers enablement example YAML"
# ...
FEATURE_REFERRERS_API: True
# ...
```

### Quota management and proxy cache features { #config-fields-quota-proxy }

The following configuration fields enforce storage quotas and enable proxy caching of upstream registry images in Project Quay.

These features help registry administrators with the following:

- Controlling how much storage organizations and users consume with configurable quotas.
- Improving access to upstream images by caching remote content locally via proxy cache.
- Monitoring and managing resource consumption and availability across distributed environments.

Collectively, these capabilities ensure better performance, governance, and resiliency in managing container image workflows.

**Additional resources**

- [Quota management and enforcement](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/use_red_hat_quay/index#red-hat-quay-quota-management-and-enforcement)
- [Proxy cache for upstream registries](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_architecture/index#quay-as-cache-proxy)

#### Quota management configuration fields { #config-fields-quota-management }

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

#### Proxy cache configuration fields { #config-fields-proxy-cache }

The following configuration field enables Project Quay to act as a pull-through cache for upstream container registries. 

When `FEATURE_PROXY_CACHE` is enabled, Project Quay can cache images that are pulled from external registries, reducing bandwidth consumption and improving image retrieval speed on subsequent requests.

**Proxy cache configuration fields**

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
  <td><strong>FEATURE_PROXY_CACHE</strong></td>
  <td>Boolean</td>
  <td>Enables Project Quay to act as a pull through cache for upstream registries.<br><br><strong>Default</strong>: <code>False</code></td>
</tr>
</tbody>
</table>


```yaml title="Proxy cache example YAML"
# ...
FEATURE_PROXY_CACHE: true
# ...
```

!!! note

    Proxy cache pulls of large images (500 MB or greater) can exceed the default gunicorn worker timeout. If proxy cache pulls fail with HTTP 500 errors, consider increasing `GUNICORN_REGISTRY_TIMEOUT` in your `config.yaml`. For more information, see "Rate limiting and performance configuration fields".

### QuayIntegration configuration fields { #quay-integration-config-fields }

The `QuayIntegration` custom resource enables integration between your OpenShift Container Platform cluster and a Project Quay registry instance.

**Additional resources**

- [Integrating Project Quay into OpenShift Container Platform with the Quay Bridge Operator](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/managing_access_and_permissions/index#quay-bridge-operator-features)

**QuayIntegration configuration fields**

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>allowlistNamespaces</strong> (Optional)</td>
  <td>A list of namespaces to include.</td>
  <td>Array</td>
</tr>
<tr>
  <td><strong>clusterID</strong> (Required)</td>
  <td>The ID associated with this cluster.</td>
  <td>String</td>
</tr>
<tr>
  <td><strong>credentialsSecret</strong>.key (Required)</td>
  <td>The secret containing credentials to communicate with the Quay registry.</td>
  <td>Object</td>
</tr>
<tr>
  <td><strong>denylistNamespaces</strong> (Optional)</td>
  <td>A list of namespaces to exclude.</td>
  <td>Array</td>
</tr>
<tr>
  <td><strong>insecureRegistry</strong> (Optional)</td>
  <td>Whether to skip TLS verification to the Quay registry</td>
  <td>Boolean</td>
</tr>
<tr>
  <td><strong>quayHostname</strong> (Required)</td>
  <td>The hostname of the Quay registry.</td>
  <td>String</td>
</tr>
<tr>
  <td><strong>scheduledImageStreamImport</strong> (Optional)</td>
  <td>Whether to enable image stream importing.</td>
  <td>Boolean</td>
</tr>
</tbody>
</table>


```yaml title="QuayIntegration example CR"
apiVersion: quay.redhat.com/v1
kind: QuayIntegration
metadata:
  name: example-quayintegration
spec:
  clusterID: 1df512fc-bf70-11ee-bb31-001a4a160100
  quayHostname: quay.example.com
  credentialsSecret:
    name: quay-creds-secret
    key: token
  allowlistNamespaces:
    - dev-team
    - prod-team
  denylistNamespaces:
    - test
  insecureRegistry: false
  scheduledImageStreamImport: true
```

### Mail configuration fields  { #config-fields-mail }

The following configuration fields allow Project Quay to connect to your SMTP server. With these fields, you can send account confirmation, password reset, and security alerts.

**Mail configuration fields**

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
  <td><strong>FEATURE_MAILING</strong></td>
  <td>Boolean</td>
  <td>Whether emails are enabled<br><br><strong>Default:</strong> <code>False</code></td>
</tr>
<tr>
  <td><strong>MAIL_DEFAULT_SENDER</strong></td>
  <td>String</td>
  <td>If specified, the e-mail address used as the <code>from</code> when Project Quay sends e-mails. If none, defaults to <code>support@quay.io</code><br><br><strong>Example:</strong> <code>support@example.com</code></td>
</tr>
<tr>
  <td><strong>MAIL_PASSWORD</strong></td>
  <td>String</td>
  <td>The SMTP password to use when sending e-mails</td>
</tr>
<tr>
  <td><strong>MAIL_PORT</strong></td>
  <td>Number</td>
  <td>The SMTP port to use. If not specified, defaults to 587.</td>
</tr>
<tr>
  <td><strong>MAIL_SERVER</strong></td>
  <td>String</td>
  <td>The SMTP server to use for sending e-mails. Only required if FEATURE_MAILING is set to true.<br><br><strong>Example:</strong> <code>smtp.example.com</code></td>
</tr>
<tr>
  <td><strong>MAIL_USERNAME</strong></td>
  <td>String</td>
  <td>The SMTP username to use when sending e-mails</td>
</tr>
<tr>
  <td><strong>MAIL_USE_TLS</strong></td>
  <td>Boolean</td>
  <td>If specified, whether to use TLS for sending e-mails<br><br><strong>Default:</strong> <code>True</code></td>
</tr>
</tbody>
</table>


```yaml title="Mail example YAML"
# ...
FEATURE_MAILING: true
MAIL_DEFAULT_SENDER: "support@example.com"
MAIL_SERVER: "smtp.example.com"
MAIL_PORT: 587
MAIL_USERNAME: "smtp-user@example.com"
MAIL_PASSWORD: "your-smtp-password"
MAIL_USE_TLS: true
# ...
```

## Environment variable configuration { #config-envar-intro }

The following environment variables tune Project Quay runtime behavior for geo-replication, database pooling, HTTP concurrency, and worker scaling.

Use environment variables cautiously. These options typically override or augment existing configuration mechanisms.

This section documents environment variables related to the following components:

- Geo-replication preferences
- Database connection pooling
- HTTP connection concurrency
- Worker process scaling

### Geo-replication storage preference environment variable { #config-envvar-georepl }

Use the `QUAY_DISTRIBUTED_STORAGE_PREFERENCE` environment variable to set the preferred storage engine for a geo-replicated Project Quay deployment in each region.

Project Quay supports multi-region deployments where multiple instances operate across geographically distributed sites. In these scenarios, each site shares the same configuration and metadata, but storage backends might vary between regions.

To accommodate this, Project Quay allows specifying a preferred storage engine for each deployment using an environment variable. This ensures that while metadata remains synchronized across all regions, each region can use its own optimized storage backend without requiring separate configuration files.

**Geo-replication configuration**

<table>
<thead>
<tr>
  <th>Variable</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>QUAY_DISTRIBUTED_STORAGE_PREFERENCE</strong></td>
  <td>String</td>
  <td>The preferred storage engine  (by ID in DISTRIBUTED_STORAGE_CONFIG) to use.</td>
</tr>
</tbody>
</table>


### Database connection pooling { #config-envvar-dbpool }

Use the `DB_CONNECTION_POOLING` environment variable and `DB_CONNECTION_ARGS` settings to control whether Project Quay pools database connections and the maximum pool size per process.

Database connection pooling is enabled by default, and each process that interacts with the database contains a connection pool. These per-process connection pools are configured to maintain a maximum of 20 connections. Under heavy load, it is possible to fill the connection pool for every process within a Project Quay container. Under certain deployments and loads, this might require analysis to ensure that Project Quay does not exceed the configured database’s maximum connection count.

Overtime, the connection pools release idle connections. To release all connections immediately, Project Quay requires a restart.

**Database connection pooling configuration**

<table>
<thead>
<tr>
  <th>Variable</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>DB_CONNECTION_POOLING</strong></td>
  <td>String</td>
  <td>Whether to enable or disable database connection pooling. Defaults to true. Accepted values are <code>"true"</code> or <code>"false"</code></td>
</tr>
</tbody>
</table>


If database connection pooling is enabled, it is possible to change the maximum size of the connection pool. This can be done through the following `config.yaml` option:

```yaml title="Database connection pooling example YAML"
# ...
DB_CONNECTION_ARGS:
  max_connections: 10
# ...
```

#### Disabling database pooling in standalone deployments { #disabling-database-pooling-standalone }

For standalone Project Quay deployments, database connection pooling can be toggled off when starting your deployment. For example:

```terminal
$ sudo podman run -d --rm -p 80:8080 -p 443:8443  \
   --name=quay \
   -v $QUAY/config:/conf/stack:Z \
   -v $QUAY/storage:/datastorage:Z \
   -e DB_CONNECTION_POOLING=false
   registry.redhat.io/quay/quay-rhel8:v3.12.1
```

#### Disabling database pooling for Project Quay on OpenShift Container Platform { #disabling-database-pooling-quay-ocp }

For Project Quay on OpenShift Container Platform, database connection pooling can be configured by modifying the `QuayRegistry` custom resource definition (CRD). For example:

```yaml title="Example QuayRegistry CRD"
spec:
  components:
  - kind: quay
    managed: true
    overrides:
      env:
      - name: DB_CONNECTION_POOLING
        value: "false"
```

### HTTP connection counts { #config-envvar-worker-connection }

Use worker connection count environment variables to limit simultaneous HTTP connections per Project Quay worker process globally or per component. These limits apply either globally or can be scoped to individual components (registry, web UI, or security scanning). 

By default, each worker process allows up to `50` parallel connections. This setting is distinct from the number of *worker processes*. Connection-related environment variables can be configured differently depending on your deployment type:

- In **standalone deployments**, configure connection counts in the `config.yaml` file.
- In **Project Quay on OpenShift Container Platform deployments**, define the values in the `env` block of the `QuayRegistry` CR.

**HTTP connection count configuration variables**

<table>
<thead>
<tr>
  <th>Variable</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>WORKER_CONNECTION_COUNT</strong></td>
  <td>Number</td>
  <td>Global default for the maximum number of HTTP connections per worker process.<br><br><strong>Default:</strong> 50</td>
</tr>
<tr>
  <td><strong>WORKER_CONNECTION_COUNT_REGISTRY</strong></td>
  <td>Number</td>
  <td>HTTP connections per registry worker.<br><br><strong>Default:</strong> <code>WORKER_CONNECTION_COUNT</code></td>
</tr>
<tr>
  <td><strong>WORKER_CONNECTION_COUNT_WEB</strong></td>
  <td>Number</td>
  <td>HTTP connections per web UI worker.<br><br><strong>Default:</strong> <code>WORKER_CONNECTION_COUNT</code></td>
</tr>
<tr>
  <td><strong>WORKER_CONNECTION_COUNT_SECSCAN</strong></td>
  <td>Number</td>
  <td>HTTP connections per Clair security scanner worker.<br><br><strong>Default:</strong> <code>WORKER_CONNECTION_COUNT</code></td>
</tr>
</tbody>
</table>


```yaml title="HTTP connection configuration for standalone Project Quay deployments"
WORKER_CONNECTION_COUNT: 10
WORKER_CONNECTION_COUNT_REGISTRY: 10
WORKER_CONNECTION_COUNT_WEB: 10
WORKER_CONNECTION_COUNT_SECSCAN: 10
```

```yaml title="HTTP connection configuration for Project Quay on OpenShift Container Platform"
env:
  - name: WORKER_CONNECTION_COUNT
    value: "10"
  - name: WORKER_CONNECTION_COUNT_REGISTRY
    value: "10"
  - name: WORKER_CONNECTION_COUNT_WEB
    value: "10"
  - name: WORKER_CONNECTION_COUNT_SECSCAN
    value: "10"
```

### Worker process counts { #config-envvar-worker-count }

Use worker count environment variables to set how many parallel processes handle registry, web UI, and security scanning requests in Project Quay.

If not explicitly set, Project Quay calculates the number of worker processes automatically based on the number of available CPU cores. While this dynamic scaling can optimize performance on larger machines, it might also lead to unnecessary resource usage in smaller environments.

In Project Quay on OpenShift Container Platform deployments, the Operator sets the following default values:

- `WORKER_COUNT_REGISTRY`: 8
- `WORKER_COUNT_WEB`: 4
- `WORKER_COUNT_SECSCAN`: 2

**Worker count variables**

<table>
<thead>
<tr>
  <th>Variable</th>
  <th>Type</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>WORKER_COUNT</strong></td>
  <td>Number</td>
  <td>Generic override for number of processes</td>
</tr>
<tr>
  <td><strong>WORKER_COUNT_REGISTRY</strong></td>
  <td>Number</td>
  <td>Specifies the number of processes to handle Registry requests within the <code>Quay</code> container. <strong>Values:</strong> Integer between <code>8</code> and <code>64</code></td>
</tr>
<tr>
  <td><strong>WORKER_COUNT_WEB</strong></td>
  <td>Number</td>
  <td>Specifies the number of processes to handle UI/Web requests within the container. <strong>Values:</strong> Integer between <code>2</code> and <code>32</code></td>
</tr>
<tr>
  <td><strong>WORKER_COUNT_SECSCAN</strong></td>
  <td>Number</td>
  <td>Specifies the number of processes to handle Security Scanning (e.g. Clair) integration within the container. <strong>Values:</strong> Integer. Because the Operator specifies 2 vCPUs for resource requests and limits, setting this value between <code>2</code> and <code>4</code> is safe. However, users can run more, for example, <code>16</code>, if warranted.</td>
</tr>
</tbody>
</table>


```yaml title="Worker count configuration for standalone Project Quay deployments"
WORKER_COUNT: 10
WORKER_COUNT_REGISTRY: 16
WORKER_COUNT_WEB: 8
WORKER_COUNT_SECSCAN: 4
```

```yaml title="Worker count configuration for Project Quay on OpenShift Container Platform"
env:
  - name: WORKER_COUNT
    value: "10"
  - name: WORKER_COUNT_REGISTRY
    value: "16"
  - name: WORKER_COUNT_WEB
    value: "8"
  - name: WORKER_COUNT_SECSCAN
    value: "4"
```

## Clair security scanner { #clair-vulnerability-scanner }

Clair is a vulnerability scanner that analyzes container image layers and reports security issues from upstream CVE databases in Project Quay. You can use these reports to identify vulnerabilities that affect image content.

Clair v4 (Clair) leverages static code analyses for parsing image content and reporting vulnerabilities affecting the content. Quay.io includes Clair, enables it automatically, and the Project Quay development team manages it.

For Quay.io users, images are automatically indexed after they are pushed to your repository. Reports are then fetched from Clair, which matches images against its CVE database to report security information. This process happens automatically on Quay.io, and manual rescans are not required.

For standalone or Operator-based deployments of Project Quay, Clair can be deployed and scaled separately. Configuration fields for Clair are documented in the Clair configuration overview. Red Hat removes this chapter in a future version of Project Quay.

**Additional resources**

- [Vulnerability reporting with Clair on Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index)
- [Clair configuration overview](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index#config-fields-overview)
