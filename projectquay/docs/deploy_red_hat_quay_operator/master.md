---
title: Deploying the Project Quay Operator on OpenShift Container Platform
---


# Deploying the Project Quay Operator on OpenShift Container Platform { #deploy-quay-on-openshift-op-tng }

To deploy and configure Project Quay in your OpenShift Container Platform environment, you can use the Project Quay Operator. The Operator provides automated installation, configuration, and maintenance for your container image registry.

## What the Project Quay Operator manages { #operator-concepts }

The Project Quay Operator simplifies installation, deployment, and management of the Project Quay container registry on OpenShift Container Platform. You can use the Operator to treat Quay as a native OpenShift Container Platform application and manage its full lifecycle.

The Operator can manage Quay components for you, or you can provide external dependencies such as the database and object storage when you need more control. Planning an Operator deployment means deciding which components stay managed and which you supply yourself.

### How Operator configuration works { #operator-components-intro }

When deploying Project Quay on OpenShift Container Platform, the registry configuration is managed declaratively through two primary mechanisms: the `QuayRegistry` custom resource (CR) and the `configBundleSecret` resource. You use these mechanisms to configure and manage your registry deployment.

#### Understanding the QuayRegistry CR { #understanding-quayregistry-cr }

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

##### Managed components { #operator-components-managed }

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

##### Using unmanaged components for dependencies { #operator-components-unmanaged }

Unmanaged components are Project Quay dependencies such as PostgreSQL, Redis, or object storage that you deploy and maintain outside of the Operator’s control. You use unmanaged components to integrate existing infrastructure or meet specific configuration requirements.

!!! note

    If you are using an unmanaged PostgreSQL database, and the version is PostgreSQL 10, it is highly recommended that you upgrade to PostgreSQL 13. PostgreSQL 10 had its final release on November 10, 2022 and is no longer supported. For more information, see the [PostgreSQL Versioning Policy](https://www.postgresql.org/support/versioning/).

For more information about configuring unmanaged components, see "Configure Red Hat Quay database and Redis backends", "Object storage backend configuration fields", "Configure networking for Red Hat Quay", and "Tune Operator autoscaling and component resources".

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

### Cluster requirements for an Operator deployment { #operator-prereq }

The prerequisites for Project Quay on OpenShift Container Platform include minimum cluster version, administrative access, resource capacity, and storage configuration. Ensure your environment meets these requirements before deployment.

#### OpenShift Container Platform cluster { #openshift-cluster }

To deploy and manage the Project Quay Operator, you need an OpenShift Container Platform cluster and an administrative account with sufficient permissions to perform cluster-scoped actions. Supported OpenShift Container Platform versions for each Operator release are listed in the [OpenShift Operator Life Cycles](https://access.redhat.com/support/policy/updates/openshift_operators) policy.

Project Quay Operator 5.0 is platform aligned. That policy lists OpenShift Container Platform 4.22 and 5.0 as its supported versions, so use the `stable-5` update channel on those clusters. The OpenShift Container Platform 4.20 operator index does not include `stable-5`.

A **Tested** cell in the [Project Quay tested integrations matrix](https://access.redhat.com/articles/4067991) records a configuration that was exercised at general availability. It does not add an OpenShift Container Platform version to the supported set. For Project Quay Operator 5.0, the matrix marks OpenShift Container Platform 4.20 as **Tested**, while the Operator Life Cycles policy supports OpenShift Container Platform 4.22 and 5.0.

#### Cluster resource requirements { #resource-requirements }

The Project Quay Operator requires dedicated compute resources for each application pod. Ensure that your OpenShift Container Platform cluster meets the following minimum requirements for sufficient capacity.

<table>
<thead>
<tr>
  <th>Resource type</th>
  <th>Requirement</th>
</tr>
</thead>
<tbody>
<tr>
  <td>Memory</td>
  <td>8 Gi</td>
</tr>
<tr>
  <td>CPU</td>
  <td>2000 millicores (2 vCPUs)</td>
</tr>
</tbody>
</table>


The Operator creates at least one main application pod per Project Quay deployment that it manages. Plan your cluster capacity accordingly.

#### Object Storage { #object-storage }

Project Quay requires object storage to store all container image layer blobs. You can provide this storage through managed storage that the Operator configures automatically, or through unmanaged storage using an existing external service.

##### Choosing managed object storage { #operator-managed-storage-overview }

Managed storage is object storage that the Project Quay Operator automatically provisions through the `ObjectBucketClaim` Kubernetes API. You can use managed storage to deploy a registry without configuring an external object storage provider.

If you are using managed object storage, the Project Quay Operator can provision it for you using this `ObjectBucketClaim` mechanism. The NooBaa component of Red Hat OpenShift Data Foundation is a common provider that implements the `ObjectBucketClaim` API.

There are two supported managed options available through Red Hat OpenShift Data Foundation: using the Multicloud Object Gateway, or a production-grade deployment of Red Hat OpenShift Data Foundation. The differences between the two are summarized in the following tables.

<table>
<thead>
<tr>
  <th>Aspect</th>
  <th>Description</th>
  <th>Benefit</th>
</tr>
</thead>
<tbody>
<tr>
  <td>Component</td>
  <td>A standalone instance of the Multicloud Object Gateway backed by a local Kubernetes <code>PersistentVolume</code> storage.</td>
  <td>Allows you to quickly deploy a Project Quay registry without procuring an external service.</td>
</tr>
<tr>
  <td>High availability</td>
  <td>The Multicloud Object Gateway is not highly available. If the node fails, storage is temporarily inaccessible.</td>
  <td>Depending on your use case, it should not be substituted for high availability needs.</td>
</tr>
<tr>
  <td>Subscription</td>
  <td>Included in the Project Quay subscription.</td>
  <td>Reduces complexity and avoids purchasing separate products.</td>
</tr>
</tbody>
</table>


<table>
<thead>
<tr>
  <th>Aspect</th>
  <th>Description</th>
  <th>Benefit</th>
</tr>
</thead>
<tbody>
<tr>
  <td>Component</td>
  <td>A production deployment of Red Hat OpenShift Data Foundation with scale-out Object Service and Ceph.</td>
  <td>Provides reliability and data redundancy.</td>
</tr>
<tr>
  <td>High availability</td>
  <td>Highly available, meaning that object storage layer can withstand node failures.</td>
  <td>Beneficial for production environments where uptime is essential.</td>
</tr>
<tr>
  <td>Subscription</td>
  <td>Requires a separate subscription for Red Hat OpenShift Data Foundation.</td>
  <td>Ensures enterprise-level support and stability for your storage layer.</td>
</tr>
</tbody>
</table>


###### About the Multicloud Object Gateway component { #operator-standalone-object-gateway }

As part of a Project Quay subscription, users are entitled to use the *Multicloud Object Gateway* component of the Red Hat OpenShift Data Foundation Operator (formerly known as OpenShift Container Storage Operator). The following table describes some of the benefits to using the Multicloud Object Gateway:

The Multicloud Object Gateway gateway component allows you to provide an S3-compatible object storage interface to Project Quay backed by Kubernetes `PersistentVolume`-based block storage. The usage is limited to a Project Quay deployment managed by the Operator and to the exact specifications of the Multicloud Object Gateway instance as documented below.

Since Project Quay does not support local filesystem storage, users can leverage the gateway in combination with Kubernetes `PersistentVolume` storage instead, to provide a supported deployment. A `PersistentVolume` is directly mounted on the gateway instance as a backing store for object storage and any block-based `StorageClass` is supported.

By the nature of `PersistentVolume`, this is not a scale-out, highly available solution and does not replace a scale-out storage system like Red Hat OpenShift Data Foundation. Only a single instance of the gateway is running. If the pod running the gateway becomes unavailable due to rescheduling, updates or unplanned downtime, this will cause temporary degradation of the connected Project Quay instances.

Deploying Project Quay on OpenShift Container Platform using Red Hat OpenShift Data Foundation requires you to download the Local Storage Operator, the Red Hat OpenShift Data Foundation Operator, and then Multicloud Object Gateway using the OpenShift Container Platform UI. See *Additional resources* for Red Hat OpenShift Data Foundation documentation for these steps.

###### About Red Hat OpenShift Data Foundation { #about-odf }

Red Hat OpenShift Data Foundation is a provider of agnostic persistent storage for OpenShift Container Platform supporting file, block, and object storage, either in-house or in hybrid clouds. As a Red Hat storage solution, Red Hat OpenShift Data Foundation is completely integrated with OpenShift Container Platform for deployment, management, and monitoring. For more information, see *Additional resources*.

If you want the Operator to manage object storage for Project Quay, your cluster needs to be capable of providing it through the `ObjectBucketClaim` API. There are multiple implementations of this API available, for instance, NooBaa in combination with Kubernetes `PersistentVolumes` or scalable storage backends like Ceph. Refer to *Additional resources* for more details on how to deploy this component.

**Additional resources**

- [Local Storage Operator](https://docs.redhat.com/en/documentation/red_hat_openshift_data_foundation/4.19/html/deploying_openshift_data_foundation_using_bare_metal_infrastructure/deploy-using-local-storage-devices-bm#installing-local-storage-operator_local-bare-metal)
- [Red Hat OpenShift Data Foundation Operator](https://docs.redhat.com/en/documentation/red_hat_openshift_data_foundation/4.19/html/deploying_openshift_data_foundation_using_bare_metal_infrastructure/deploy-using-local-storage-devices-bm#installing-openshift-data-foundation-operator-using-the-operator-hub_local-bare-metal)
- [Creating a standalone Multicloud Object Gateway](https://docs.redhat.com/en/documentation/red_hat_openshift_data_foundation/4.19/html/deploying_openshift_data_foundation_using_bare_metal_infrastructure/deploy-standalone-multicloud-object-gateway)
- [Red Hat OpenShift Data Foundation documentation](https://docs.redhat.com/en/documentation/red_hat_openshift_data_foundation/4.19)

##### Choosing unmanaged object storage { #unmanaged-storage-overview }

Unmanaged storage is Project Quay object storage that you provide and manage externally, such as AWS S3, Google Cloud Storage, or self-hosted S3-compatible services. You use unmanaged storage when you need to connect to a specific storage provider that you manage yourself.

Project Quay supports the following major cloud and on-premises object storage providers:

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

For a complete list of object storage providers, the [Quay Enterprise 3.x support matrix](https://access.redhat.com/articles/4067991).

For example configurations of external object storage, see [Storage object configuration fields](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-storage), which provides the required YAML configuration examples, credential formatting, and full field descriptions for all supported external storage providers.

#### StorageClass { #storage-class }

The Project Quay Operator uses the default `StorageClass` in your cluster to provision persistent storage for the Quay and Clair PostgreSQL databases. 

Ensure that your cluster has a default `StorageClass` configured before installation so that the Operator can create the required Persistent Volume Claims.

!!! warning

    Before proceeding with the installation, verify that a default `StorageClass` is configured in your cluster to ensure that the Quay and Clair components can successfully provision their required persistent volumes.

## Install the Project Quay Operator from the OperatorHub { #operator-install }

To install the Project Quay Operator from the OpenShift Container Platform OperatorHub, you can configure the installation mode and update approval strategy. Install the Operator cluster-wide to ensure the monitoring component is available.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **OperatorHub**.

2. In the search box, type **Project Quay** and select the official Project Quay Operator provided by Red Hat.

3. Select **Install**.

4. Select the update channel, for example, **stable-5** and the version. For Project Quay 5.0, select **stable-5** when the cluster runs OpenShift Container Platform 4.22 or 5.0. Supported versions are listed in the [OpenShift Operator Life Cycles](https://access.redhat.com/support/policy/updates/openshift_operators) policy. See [OpenShift Container Platform cluster](#openshift-cluster).

5. For the **Installation** mode, select one of the following:

    - **All namespaces on the cluster**. Select this option if you want the Project Quay Operator to be available cluster-wide. It is recommended that you install the Project Quay Operator cluster-wide. If you choose a single namespace, the monitoring component is not available.
    - **A specific namespace on the cluster**. Select this option if you want Project Quay deployed within a single namespace. Note that selecting this option renders the `monitoring` component unavailable.

6. Select an **Approval Strategy**. Choose to approve either automatic or manual updates. Automatic update strategy is recommended.

7. Select **Install**.

## Deploying the Project Quay registry { #deploying-quay-registry }

To deploy the Project Quay registry after installing the Operator, you can create a QuayRegistry custom resource using the OpenShift Container Platform web console or the oc CLI. Ensure you have an object storage provider configured before deployment. 

The following sections provide you with the information necessary to configure managed or unmanaged object storage, and then deploy the Project Quay registry.

!!! note

    The following procedures show you how to create a basic Project Quay registry in all namespaces of the OpenShift Container Platform deployment. Depending on your needs, advanced configuration might be necessary. For example, you might need to configure SSL/TLS for your deployment or disable certain components. Advanced configuration practices are covered in later chapters of this guide.

### Deploy the Project Quay registry by using the OpenShift Container Platform web console { #registry-deploy-console }

To deploy a basic Project Quay registry instance, you can use the OpenShift Container Platform web console to create a `QuayRegistry` custom resource. You configure managed or unmanaged object storage during the deployment process.

**Prerequisites**

- You have installed the Project Quay Operator.
- You have have administrative privileges to the cluster.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

2. On the **Red Hat Quay** dashboard, click **Create instance**.

3. On the **Create QuayRegistry** page, review the default settings of the `QuayRegistry` custom resource (CR). Here, you decide whether to to use managed or unmanaged object storage.

    1. If you are using the Multicloud Object Gateway or Red Hat OpenShift Data Foundation as your object storage, keep the following settings:

        ```yaml
            - kind: objectstorage
              managed: true
        ```

    2. If you are using a different storage provider, such as Google Cloud Platform, AWS S3, or Nutanix, set the `objectstorage` component as follows:

        ```yaml
            - kind: objectstorage
              managed: false
        ```

4. Click **Create**. You are redirected to the **Quay Registry** tab on the Operator page.

5. Click the name of the Project Quay registry that you created, then click **Events** to view the status of creation. If you used managed storage and leveraged the Multicloud Object Gateway, the registry completes creation. If you are using Red Hat OpenShift Data Foundation or an unmanaged storage backend provider, complete the following steps:

    1. Click the **Details** page of the Project Quay registry.

    2. Click the name of the **Config Bundle Secret** resource, for example, **&lt;example_registry_name_config-bundle-secret-12345>**.

    3. Click **Actions** → **Edit Secret**, and pass in the following information from your backend storage provider:

        ```yaml
        # ...
        DISTRIBUTED_STORAGE_CONFIG:
            <storage_provider>:
                - <storage_provider_name>
                - access_key: <access_key>
                  bucket_name: <bucket_name>
                  secret_key: <secret_key>
                  storage_path: /datastorage/registry
        # ...
        ```

        !!! note

            Depending on your storage provider, different information is required. For more information, see see [Storage object configuration fields](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-storage).

    4. Click **Save**, and then re-navigate to the **Events** page of the registry to ensure successful deployment.

### Deploy the Project Quay registry by using the CLI { #registry-deploy-cli }

To deploy a basic Project Quay registry instance, you can use the `oc` CLI to create a `QuayRegistry` custom resource. You configure managed or unmanaged object storage during the deployment process.

!!! note

    The following `config.yaml` file includes automation configuration options. Collectively, these options streamline using the CLI with your registry, helping reduce dependency on the UI. Adding these fields to your `config.yaml` file is optional if you plan to use the UI, but recommended if you plan to use the CLI.

    For more information, see [Automation configuration options](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-preconfigure-automation-intro).

**Prerequisites**

- You have logged into OpenShift Container Platform using the CLI.

**Procedure**

1. Create a namespace, for example, `quay-enterprise`, by entering the following command:

    ```terminal
    $ oc new-project quay-enterprise
    ```

2. Create the `QuayRegistry` custom resource (CR).

    1. If the `objectstorage` component is set to `managed: true`, complete the following steps:

        1. Create the `QuayRegistry` CR by entering the following command:

            ```terminal
            $ cat <<EOF | oc create -n quay-enterprise -f -
            apiVersion: quay.redhat.com/v1
            kind: QuayRegistry
            metadata:
              name: example-registry
              namespace: quay-enterprise
            EOF
            ```

    2. If the `objectstorage` component is set to `managed: false`, complete the following steps:

        1. Create the `config.yaml` file for Project Quay by entering the following command. You must include the information required for your backend storage provider. During this step, you can enable additional Project Quay features. The following example is for a minimal configuration that includes the configuration options for automating early setup tasks:

            ```yaml
            $ cat <<EOF > config.yaml
            ALLOW_PULLS_WITHOUT_STRICT_LOGGING: false
            AUTHENTICATION_TYPE: Database
            DEFAULT_TAG_EXPIRATION: 2w
            FEATURE_USER_INITIALIZE: true
            SUPER_USERS:
                 -  <username>
            BROWSER_API_CALLS_XHR_ONLY: false
            FEATURE_USER_CREATION: false
            DISTRIBUTED_STORAGE_CONFIG:
                <storage_provider>:
                    - <storage_provider_name>
                    - access_key: <access_key>
                      bucket_name: <bucket_name>
                      secret_key: <secret_key>
                      storage_path: /datastorage/registry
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
            EOF
            ```

            - `FEATURE_USER_INITIALIZE`: Set this field to `true` if you plan to create the first user by using API.
            - `SUPER_USERS`: Include this field and the username that you plan to leverage as a Project Quay administrator.
            - `BROWSER_API_CALLS_XHR_ONLY`: Set this field to `false` to allow general browser-based access to the API.
            - `FEATURE_USER_CREATION`: Set this field to `false` to relegate the creation of new users to only superusers.

    3. Create a secret for the configuration by entering the following command:

        ```terminal
        $ oc create secret generic <quay_config_bundle_name> \
          --from-file=config.yaml=</path/to/config.yaml> \
          -n quay-enterprise \
          --dry-run=client -o yaml | oc apply -f -
        ```

    4. Create the `QuayRegistry` CR by entering the following command:

        ```terminal
        $ cat <<EOF | oc create -n quay-enterprise -f -
        apiVersion: quay.redhat.com/v1
        kind: QuayRegistry
        metadata:
          name: example-registry
          namespace: quay-enterprise
        spec:
          configBundleSecret: <quay_config_bundle_name>
          components:
            - kind: clair
              managed: true
            - kind: objectstorage
              managed: false
            - kind: mirror
              managed: true
            - kind: monitoring
              managed: true
        EOF
        ```

        `objectstorage`: Set this field to `false` when providing your own storage backend.

**Verification**

1. Check the status of your registry by entering the following command:

    ```terminal
    $ oc describe quayregistry <registry_name> -n quay-enterprise
    ```

    ```terminal
    ...
    Events:
      Type    Reason                     Age                   From                     Message
      ----    ------                     ----                  ----                     -------
      Normal  ComponentsCreationSuccess  23s (x2458 over 42h)  quayregistry-controller  All objects created/updated successfully
    ```

2. Alternatively, you can check pod statuses for your registry deployment by entering the following command:

3. Enter the following command to view the deployed components:

    ```terminal
    $ oc get pods -n quay-enterprise
    ```

    ```terminal
    NAME                                                   READY   STATUS      RESTARTS   AGE
    example-registry-clair-app-5ffc9f77d6-jwr9s            1/1     Running     0          3m42s
    example-registry-clair-app-5ffc9f77d6-wgp7d            1/1     Running     0          3m41s
    example-registry-clair-postgres-54956d6d9c-rgs8l       1/1     Running     0          3m5s
    example-registry-quay-app-79c6b86c7b-8qnr2             1/1     Running     4          3m42s
    example-registry-quay-app-79c6b86c7b-xk85f             1/1     Running     4          3m41s
    example-registry-quay-app-upgrade-5kl5r                0/1     Completed   4          3m50s
    example-registry-quay-database-b466fc4d7-tfrnx         1/1     Running     2          3m42s
    example-registry-quay-mirror-6d9bd78756-6lj6p          1/1     Running     0          2m58s
    example-registry-quay-mirror-6d9bd78756-bv6gq          1/1     Running     0          2m58s
    example-registry-quay-postgres-init-dzbmx              0/1     Completed   0          3m43s
    example-registry-quay-redis-8bd67b647-skgqx            1/1     Running     0          3m42s
    ```

**Additional resources**

- [Install Project Quay on OpenShift Container Platform Container Platform](#operator-install)

## Creating the first user { #creating-first-user }

Creating the first user establishes the initial administrative account for your Project Quay registry. This step confirms that your deployment is operational and provides the credentials needed to use and manage your registry.

You can create the first user by using the Project Quay UI or the API.

### Create the first user by using the UI { #first-user-ui }

To create the first user for your Project Quay registry, you can use the UI for a visual workflow. The UI method is simpler because it does not require additional configuration in the `config.yaml` file.

**Prerequisites**

- You have deployed the Project Quay registry.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Project Quay**.
2. On the **Project Quay** Operators page, click **Quay Registry**, and then the name of your registry.
3. On the **QuayRegistry details** page, click the **Registry Endpoint** link, for example, **example-registry-quay.username-cluster-new.gcp.quaydev.org**. You are navigated to the registry’s main page.
4. Click **Create Account**.
5. Enter the details for **Username**, **Password**, **Email**, and then click **Create Account**. After creating the first user, you are automatically logged in to the Project Quay registry.

### Using the API to create the first user { #using-the-api-to-create-first-user }

To create the first user with administrative privileges for your Project Quay registry, you can use the API. This method requires configuring `FEATURE_USER_INITIALIZE` and `SUPER_USERS` in your `config.yaml` file before deployment. 

**Prerequisites**

- You have set `FEATURE_USER_INITIALIZE: true` and established a superuser in your `config.yaml` file. For example:

    ```yaml
    # ...
    FEATURE_USER_INITIALIZE: true
    SUPER_USERS:
         -  <username>
    # ..
    ```

    If you did not configure these settings upon registry creation, and need to re-configure your registry to enable these settings, see "Enabling features after deployment".

- You have not created a user by using the Project Quay UI.

**Procedure**

1. On the command-line interface, generate a new user with a username, password, email, and access token by entering the following `CURL` command:

    ```terminal
    $ curl -X POST -k  http:/</quay-server.example.com>/api/v1/user/initialize --header 'Content-Type: application/json' --data '{ "username": "<username>", "password":"<password>", "email": "<email>@example.com", "access_token": true}'
    ```

    If successful, the command returns an object with the username, email, and encrypted password. For example:

    ```yaml
    {"access_token":"123456789", "email":"quayadmin@example.com","encrypted_password":"<password>","username":"quayadmin"} # gitleaks:allow
    ```

    If a user already exists in the database, an error is returned. For example:

    ```terminal
    {"message":"Cannot initialize user in a non-empty database"}
    ```

    If your password is not at least eight characters or contains whitespace, an error is returned. For example:

    ```terminal
    {"message":"Failed to initialize user: Invalid password, password must be at least 8 characters and contain no whitespace."}
    ```

2. You can log in to your registry by navigating to the UI or by leveraging Podman on the CLI.

    1. Log in to the registry by running the following `podman` command:

        ```terminal
        $ podman login -u <username> -p <password> http://<quay-server.example.com>
        ```

## Modifying the QuayRegistry CR after deployment { #modifying-quayregistry-cr-after-deployment }

Modifying the `QuayRegistry` custom resource (CR) in Project Quay after deployment lets you customize or reconfigure aspects of your Project Quay environment.

Project Quay administrators might modify the `QuayRegistry` CR for the following reasons:

- **To change component management**: Switch components from `managed: true` to `managed: false` in order to bring your own infrastructure. For example, you might set `kind: objectstorage` to unmanaged to integrate external object storage platforms such as Google Cloud Storage or Nutanix.
- **To apply custom configuration**: Update or replace the `configBundleSecret` to apply new configuration settings, for example, authentication providers, external SSL/TLS settings, feature flags.
- **To enable or disable features**: Toggle features like repository mirroring, Clair scanning, or horizontal pod autoscaling by modifying the `spec.components` list.
- **To scale the deployment**: Adjust environment variables or replica counts for the Quay application.
- **To integrate with external services**: Provide configuration for external PostgreSQL, Redis, or Clair databases, and update endpoints or credentials.

### Modify the QuayRegistry CR by using the OpenShift Container Platform web console { #modifying-quayregistry-cr-ocp-console }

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

### Modify the QuayRegistry CR by using the CLI { #modifying-quayregistry-cr-cli }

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

## Enabling features after deployment on OpenShift Container Platform { #enabling-features-after-deployment }

To enable new features for your Project Quay registry after deployment, you can edit the `configBundleSecret` resource. You can use the OpenShift Container Platform web console or the CLI to make these changes.

!!! note

    Using the OpenShift Container Platform web console to enable features is generally considered a simpler method.

### Enable features by using the OpenShift Container Platform web console { #operator-config-cli }

To enable features for your Project Quay registry, you can edit the `configBundleSecret` resource using the OpenShift Container Platform web console. The Operator automatically reconciles changes by restarting Quay-related pods.

**Prerequisites**

- You have have administrative privileges to the cluster.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.
2. Click **Quay Registry** and then the name of your registry.
3. Under **Config Bundle Secret**, click the name of your secret, for example, `quay-config-bundle`.
4. On the **Secret details** page, click **Actions** → **Edit secret**.
5. In the **Value** text box, add the new configuration fields for the features that you want to enable. For a list of all configuration fields, see [Configure Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index).
6. Click **Save**. The Project Quay Operator automatically reconciles the changes by restarting all Quay-related pods. After all pods are restarted, the features are enabled.

### Modify the configuration file by using the CLI { #operator-config-cli-download }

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

### Configure programmatic bootstrap on OpenShift Container Platform { #configuring-programmatic-bootstrap-ocp }

To enable filesystem-independent bootstrap OAuth token provisioning for Project Quay on OpenShift Container Platform, you can add the programmatic bootstrap fields to the `configBundleSecret` resource.

!!! warning

    Programmatic bootstrap token provisioning is a Tech Preview feature in Project Quay 5. Tech Preview features are not supported with Red Hat production service-level agreements (SLAs) and might not be functionally complete. Red Hat does not recommend using Tech Preview features in production environments. These features provide early access to upcoming product features, enabling customers to test functionality and provide feedback during the development process.

**Prerequisites**

- You have deployed a Project Quay registry on OpenShift Container Platform by using the Project Quay Operator.
- You have created at least one superuser account. For more information, see [Creating the first user](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index#creating-first-user).
- You can edit the `configBundleSecret` resource that is referenced by your `QuayRegistry` custom resource (CR).

**Procedure**

1. Retrieve the name of the `configBundleSecret` resource:

    ```terminal
    $ oc get quayregistry <quayregistry_name> -n <quay_namespace> \
      -o jsonpath='{.spec.configBundleSecret}{"\n"}'
    ```

    ```terminal title="Example output"
    example-registry-config-bundle-abc12
    ```

2. Export the current `config.yaml` file from the secret:

    ```terminal
    $ oc get secret -n <quay_namespace> <config_bundle_secret_name> \
      -o jsonpath='{.data.config\.yaml}' | base64 -d > config.yaml
    ```

3. Edit `config.yaml` and add the programmatic bootstrap fields. For example:

    ```yaml
    FEATURE_PROGRAMMATIC_BOOTSTRAP: true
    SUPER_USERS:
      - quayadmin
    BOOTSTRAP_TOKEN_OWNER: quayadmin
    BOOTSTRAP_TOKEN_EXPIRATION: 7776000
    BOOTSTRAP_TOKEN_SCOPE: "org:admin repo:admin repo:create repo:read repo:write super:user user:admin user:read"
    ```

    !!! warning

        - `BOOTSTRAP_TOKEN_OWNER` must be an existing superuser that is also listed under `SUPER_USERS`.
        - Quote the `BOOTSTRAP_TOKEN_SCOPE` value. Unquoted scope strings that contain `:` can be misparsed by YAML.
        - Do not set `BOOTSTRAP_TOKEN_PATH` for Operator deployments. The Operator stores the token in a Kubernetes Secret.
        - You do not need to set `PROGRAMMATIC_TOKEN_K8S_SECRET`, `PROGRAMMATIC_TOKEN_K8S_KEY`, or `PROGRAMMATIC_TOKEN_K8S_NAMESPACE`. The Operator injects those values and creates the Secret named `<quayregistry_name>-bootstrap-token`.

4. Create a new config bundle secret that includes the updated `config.yaml` file:

    ```terminal
    $ oc create secret generic <new_config_bundle_secret_name> \
      --from-file=config.yaml=./config.yaml \
      -n <quay_namespace>
    ```

5. Update the `QuayRegistry` CR to reference the new secret:

    ```terminal
    $ oc patch quayregistry <quayregistry_name> -n <quay_namespace> \
      --type=merge -p '{"spec":{"configBundleSecret":"<new_config_bundle_secret_name>"}}'
    ```

    The Operator reconciles the change, creates the `<quayregistry_name>-bootstrap-token` Secret with accompanying Role and RoleBinding resources, mounts the Secret into the Quay application pods, and restarts Quay-related pods.

6. Wait for the Quay application pods to become ready:

    ```terminal
    $ oc get pods -n <quay_namespace> -l quay-component=quay-app
    ```

7. Verify that the Operator created the bootstrap token Secret:

    ```terminal
    $ oc get secret <quayregistry_name>-bootstrap-token -n <quay_namespace>
    ```

8. Read the bootstrap token from the Secret:

    ```terminal
    $ BOOTSTRAP_TOKEN=$(oc get secret <quayregistry_name>-bootstrap-token -n <quay_namespace> \
      -o jsonpath='{.data.token\.json}' | base64 -d | jq -r '.access_token')
    ```

    !!! note

        Secret propagation can take up to 60 seconds after the Quay pods start. If `token.json` is missing, wait and retry the command.

9. Optional. Confirm that Quay startup logs include a bootstrap provisioning message:

    ```terminal
    $ oc logs -n <quay_namespace> deploy/<quayregistry_name>-quay-app -c quay-app \
      | grep -i 'bootstrap token'
    ```

#### Read the bootstrap token { #reading-bootstrap-token }

To obtain the bootstrap OAuth token after Project Quay starts with programmatic bootstrap enabled, you can read the token from the configured local file or Kubernetes Secret.

**Procedure**

1. For standalone or virtual machine deployments, read the token from the `BOOTSTRAP_TOKEN_PATH` file:

    ```terminal
    $ BOOTSTRAP_TOKEN=$(jq -r '.access_token' /var/lib/quay/quay-machine-token.json)
    ```

    !!! note

        Project Quay writes the bootstrap token file with `0600` permissions owned by the Project Quay process user. If you cannot read the file from the host, read it from inside the Project Quay container instead. For example:

        ```terminal
        $ BOOTSTRAP_TOKEN=$(docker exec quay cat /datastorage/bootstrap-token.json | jq -r '.access_token')
        ```

2. For Project Quay on OpenShift Container Platform Operator deployments, read the token from the Operator-managed Secret. The Secret name is `<quayregistry_name>-bootstrap-token`:

    ```terminal
    $ BOOTSTRAP_TOKEN=$(oc get secret <quayregistry_name>-bootstrap-token -n <quay_namespace> \
      -o jsonpath='{.data.token\.json}' | base64 -d | jq -r '.access_token')
    ```

    ```terminal title="Example"
    $ BOOTSTRAP_TOKEN=$(oc get secret example-registry-bootstrap-token -n quay-operator \
      -o jsonpath='{.data.token\.json}' | base64 -d | jq -r '.access_token')
    ```

    !!! note

        Secret propagation can take up to 60 seconds after renewal or initial provisioning. If the `token.json` key is missing, wait for the Quay application pods to finish starting and retry the command.

#### Use the bootstrap token for zero-touch deployment { #zero-touch-bootstrap-workflow }

To provision Project Quay resources without using the UI, you can use the bootstrap OAuth token as Bearer authentication for organization, application, and token API calls.

**Procedure**

1. Export the bootstrap token. For example:

    ```terminal
    $ export BOOTSTRAP_TOKEN=<bootstrap_token_value>
    ```

2. Create an organization:

    ```terminal
    $ curl -H "Authorization: Bearer $BOOTSTRAP_TOKEN" -X POST \
      -H "Content-Type: application/json" \
      -d '{"name": "myorg", "email": "admin@example.com"}' \
      https://<quay-server.example.com>/api/v1/organization/
    ```

3. Create an OAuth application in the organization:

    ```terminal
    $ curl -H "Authorization: Bearer $BOOTSTRAP_TOKEN" -X POST \
      -H "Content-Type: application/json" \
      -d '{"name": "ci-automation", "description": "CI/CD token source"}' \
      https://<quay-server.example.com>/api/v1/organization/myorg/applications
    ```

4. Create a scoped OAuth API token for the application:

    ```terminal
    $ curl -H "Authorization: Bearer $BOOTSTRAP_TOKEN" -X POST \
      -H "Content-Type: application/json" \
      -d '{"name": "ci-job-token", "scope": "repo:read repo:write", "expiration": 2592000}' \
      https://<quay-server.example.com>/api/v1/organization/myorg/applications/<client_id>/tokens
    ```

5. Store the `token` value from the response for your automation workflow. The token secret is returned only in the create response.

## Deploying Project Quay on infrastructure nodes { #operator-deploy-infrastructure }

Deploying Project Quay on infrastructure nodes dedicates specific nodes for registry workloads to improve performance and isolate critical components. You can use infrastructure machine sets or label and taint worker nodes to control where `quay` pods are scheduled.

By default, all `quay`-related pods are scheduled on available worker nodes in your OpenShift Container Platform cluster. In some environments, you might want to dedicate certain nodes specifically for infrastructure workloads—such as registry, database, and monitoring pods—to improve performance, isolate critical components, or simplify maintenance.

OpenShift Container Platform supports this approach using infrastructure machine sets, which automatically create and manage nodes reserved for infrastructure.

As an OpenShift Container Platform administrator, you can achieve the same result by labeling and tainting worker nodes. This ensures that only infrastructure workloads, like `quay` pods, are scheduled on these nodes. After your infrastructure nodes are configured, you can control where `quay` pods run using node selectors and tolerations.

The following procedures is intended for new deployments that install the Project Quay Operator in a single namespace and provide their own backend storage. The procedure shows you how to prepare nodes and deploy Project Quay on dedicated infrastructure nodes. In this procedure, all `quay`-related pods are placed on dedicated infrastructure nodes.

### Labeling and tainting nodes for infrastructure use { #labeling-taint-nodes-for-infrastructure-use }

To dedicate nodes for infrastructure workloads like `quay` pods, you can label and taint worker nodes with the infra role. This prevents user workloads from being scheduled on infrastructure nodes and ensures only infrastructure pods run on these dedicated nodes. 

!!! note

    The following procedure labels three worker nodes with the `infra` label. Depending on the resources relevant to your environment, you might have to label more than three worker nodes with the `infra` label.

1. Obtain a list of *worker* nodes in your deployment by entering the following command:

    ```terminal
    $ oc get nodes | grep worker
    ```

    ```terminal
    NAME                                                              STATUS   ROLES                  AGE    VERSION
    ---
    example-cluster-new-c5qqp-worker-b-4zxx5.c.quay-devel.internal   Ready    worker                 401d   v1.31.11
    example-cluster-new-c5qqp-worker-b-kz6jn.c.quay-devel.internal   Ready    worker                 402d   v1.31.11
    example-cluster-new-c5qqp-worker-b-wrhw4.c.quay-devel.internal   Ready    worker                 401d   v1.31.11
    ---
    ```

2. Add the `node-role.kubernetes.io/infra=` label to the worker nodes by entering the following command. The number of infrastructure nodes required depends on your environment. Production environments should provision enough infra nodes to ensure high availability and sufficient resources for all `quay`-related components. Monitor CPU, memory, and storage utilization to determine if additional infra nodes are required.

    ```terminal
    $ oc label node --overwrite <infra_node_one> <infra_node_two> <infra_node_three> node-role.kubernetes.io/infra=
    ```

3. Confirm that the `node-role.kubernetes.io/infra=` label has been added to the proper nodes by entering the following command:

    ```terminal
    $ oc get node | grep infra
    ```

    ```terminal
    ---
    example-cluster-new-c5qqp-worker-b-4zxx5.c.quay-devel.internal   Ready    infra,worker           405d   v1.32.8
    example-cluster-new-c5qqp-worker-b-kz6jn.c.quay-devel.internal   Ready    infra,worker           406d   v1.32.8
    example-cluster-new-c5qqp-worker-b-wrhw4.c.quay-devel.internal   Ready    infra,worker           405d   v1.32.8
    ---
    ```

4. When a worker node is assigned the `infra` role, there is a chance that user workloads could get inadvertently assigned to an infra node. To avoid this, you can apply a taint to the infra node, and then add tolerations for the pods that you want to control. Taint the worker nodes with the `infra` label by entering the following command:

    ```terminal
    $ oc adm taint nodes -l node-role.kubernetes.io/infra \
      node-role.kubernetes.io/infra=reserved:NoSchedule --overwrite
    ```

    ```terminal
    node/example-cluster-new-c5qqp-worker-b-4zxx5.c.quay-devel.internal modified
    node/example-cluster-new-c5qqp-worker-b-kz6jn.c.quay-devel.internal modified
    node/example-cluster-new-c5qqp-worker-b-wrhw4.c.quay-devel.internal modified
    ```

### Create a project with node selector and tolerations { #creating-project-node-selector-toleration }

To ensure that Project Quay pods run on infrastructure nodes, you can create a project with node selector and tolerations annotations. These annotations direct pods to infrastructure nodes and allow them to tolerate the node taints. 

**Procedure**

1. Add the `node-selector` annotation to the namespace by entering the following command:

    ```terminal
    $ oc annotate namespace <namespace> openshift.io/node-selector='node-role.kubernetes.io/infra='
    ```

2. Add the `tolerations` annotation to the namespace by entering the following command:

    ```terminal
    $ oc annotate namespace <namespace> scheduler.alpha.kubernetes.io/defaultTolerations='[{"operator":"Equal","value":"reserved","effect":"NoSchedule","key":"node-role.kubernetes.io/infra"},{"operator":"Equal","value":"reserved","effect":"NoExecute","key":"node-role.kubernetes.io/infra"}]' --overwrite
    ```

    ```yaml
    namespace/<namespace> annotated
    ```

    !!! warning

        The tolerations in this example are specific to two taints commonly applied to infra nodes. The taints configured in your environment might differ. You must set the tolerations accordingly to match the taints applied to your infra nodes.

### Install the Project Quay Operator on the annotated namespace { #installing-quay-operator-namespace }

To install the Project Quay Operator on infrastructure nodes, you can install it in the namespace that has `node-selector` and `tolerations` annotations. This ensures the Operator and its pods run on the dedicated infrastructure nodes.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **OperatorHub**.

2. In the search box, type **Project Quay**.

3. Click **Project Quay** → **Install**.

4. Select the update channel, for example, **stable-5** and the version. For Project Quay 5.0, select **stable-5** when the cluster runs OpenShift Container Platform 4.22 or 5.0. Supported versions are listed in the [OpenShift Operator Life Cycles](https://access.redhat.com/support/policy/updates/openshift_operators) policy. See [OpenShift Container Platform cluster](#openshift-cluster).

5. Click **A specific namespace on the cluster** for the installation mode, and then select the namespace that you applied the `node-selector` and `tolerations` annotations to.

6. Click **Install**.

7. Confirm that the Operator is installed by entering the following command:

    ```terminal
    $ oc get pods -n <annotated_namespace> -o wide | grep quay-operator
    ```

    ```terminal
    quay-operator.v3.15.1-858b5c5fdc-lf5kj   1/1     Running   0          29m   10.130.6.18   example-cluster-new-c5qqp-worker-f-mhngl.c.quay-devel.internal   <none>           <none>
    ```

### Create the Project Quay registry on infrastructure nodes { #creating-registry-infra-node }

To create a Project Quay registry that runs on infrastructure nodes, you can create a QuayRegistry custom resource in the annotated namespace. You must patch the registry components (`clair`, `postgres`, `redis`, and so on) with toleration annotations so they can schedule onto the infra worker nodes.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

2. On the **Project Quay Operator details** page, click **Quay Registry** → **Create QuayRegistry**.

3. On the **Create QuayRegistry** page, set the `monitoring` and `objectstorage` fields to `false`. The monitoring component cannot be enabled when Project Quay is installed in a single namespace. For example:

    ```yaml
    # ...
        - kind: monitoring
          managed: false
        - kind: objectstorage
          managed: false
    # ...
    ```

4. Click **Create**.

5. Optional: Confirm that the pods are running on infra nodes.

    1. List all `Quay`-related pods along with the nodes that they are scheduled on by entering the following command:

        ```terminal
        $ oc get pods -n <annotated_namespace> -o wide | grep example-registry
        ```

        ```terminal
        ...
        NAME                                               READY   STATUS      RESTARTS   AGE   IP             NODE                                                              NOMINATED NODE   READINESS GATES
        example-registry-clair-app-5f95d685bd-dgjf6        1/1     Running     0          52m   10.128.4.12    example-cluster-new-c5qqp-worker-b-wrhw4.c.quay-devel.internal   <none>           <none>
        ...
        ```

    2. Confirm that the nodes listed include only nodes labeled `infra` by running the following command:

        ```terminal
        $ oc get nodes -l node-role.kubernetes.io/infra -o name
        ```

        ```text title="Example output"
        node/example-cluster-new-c5qqp-worker-b-4zxx5.c.quay-devel.internal modified
        node/example-cluster-new-c5qqp-worker-b-kz6jn.c.quay-devel.internal modified
        node/example-cluster-new-c5qqp-worker-b-wrhw4.c.quay-devel.internal modified
        ```

        !!! note

            If any pod appears on a non-infra node, revisit your namespace annotations and deployment patching.

6. Restart all pods for the Project Quay registry by entering the following command:

    ```terminal
    $ oc delete pod -n <annotated_namespace> --all
    ```

7. Check the status of the pods by entering the following command:

    ```terminal
    $ oc get pods -n <annotated_namespace>
    ```

    ```terminal
    ...
    NAME                                               READY   STATUS      RESTARTS   AGE
    example-registry-clair-app-5f95d685bd-dgjf6        1/1     Running     0          5m4s
    ...
    ```

## Advanced configuration { #advanced-configuration }

Advanced configuration options let you customize your Project Quay deployment when default settings do not meet your needs. You can configure external databases, custom ingress, monitoring, and other components to integrate with existing infrastructure.

### Using an external PostgreSQL database { #operator-unmanaged-postgres }

Using an external PostgreSQL database with Project Quay lets you manage your own database infrastructure instead of using the Operator-managed database. You must ensure that required configuration and extensions, such as `pg_trgm`, are in place before deployment.

If you use the Operator-managed PostgreSQL database and require encryption in transit, you can enable TLS on the `postgres` component without switching to an external database. For more information, see "TLS encryption for Operator-managed PostgreSQL".

!!! warning

    Do not share the same PostgreSQL database between Project Quay and Clair deployments. Each service must use its own database instance. Sharing databases with other workloads is also not supported, because connection-intensive components such as Project Quay and Clair can quickly exceed PostgreSQL’s connection limits.

    Connection poolers such as **pgBouncer** are not supported with Project Quay or Clair.

When managing your own PostgreSQL database for use with Project Quay, the following best practices are recommended:

- **`pg_trgm` extension:** The `pg_trgm` extension must be enabled on the database for a successful deployment.
- **Backups:** Perform regular database backups using PostgreSQL-native tools or your existing backup infrastructure. The Project Quay Operator does not manage database backups.
- **Restores:** When restoring a backup, ensure that all Project Quay pods are stopped before beginning the restore process.
- **Storage sizing:** When using the Operator-managed PostgreSQL database, the default storage allocation is 50 GiB. For external databases, you must ensure sufficient storage capacity for your environment, as the Operator does not handle volume resizing.
- **Monitoring:** Monitor disk usage, connection limits, and query performance to prevent outages caused by resource exhaustion.

#### Configure an external PostgreSQL connection { #integrating-external-postgresql-db }

To integrate an existing PostgreSQL database with your Project Quay registry, you can set the `postgres` component to unmanaged and configure the DB_URI in the `configBundleSecret`. This lets you leverage your current database infrastructure instead of using the Operator-managed database.

!!! note

    The following procedure uses the OpenShift Container Platform web console to configure the Project Quay registry to use an external PostgreSQL database. For most users, use the web console is simpler.

    This procedure can also be done by using the `oc` CLI and following the instructions in "Modifying the QuayRegistry CR by using the CLI" and " Modifying the configuration file by using the CLI".

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators**.

2. Click **Red Hat Quay**.

3. Click **Quay Registry**.

4. Click the name of your Project Quay registry, for example, **example-registry**.

5. Click **YAML**.

6. Set the `postgres` field of the `QuayRegistry` CR to `managed: false`. For example:

    ```yaml
        - kind: postgres
          managed: false
    ```

7. Click **Save**.

8. Click **Details** → the name of your `Config Bundle Secret` resource.

9. On the **Secret Details** page, click **Actions** → **Edit Secret**.

10. Add the `DB_URI` field to your `config.yaml` file. For example:

    ```yaml
    DB_URI: postgresql://test-quay-database:postgres@test-quay-database:5432/test-quay-database
    ```

11. Optional: Add additional database configuration fields, such as `DB_CONNECTION_ARGS` or SSL/TLS connection arguments. For more information, see [Database connection arguments](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-db).

12. Click **Save**.

**Additional resources**

- [TLS encryption for Operator-managed PostgreSQL](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/red_hat_quay_operator_features/index#operator-managed-postgres-tls)

### Using an external Redis database { #operator-unmanaged-redis }

Using an external Redis database with Project Quay lets you manage your own Redis infrastructure instead of using the Operator-managed Redis. You must ensure that Redis is properly configured and available before deployment, and use a dedicated instance separate from Clair. 

!!! warning

    Do not share the same Redis instance between Project Quay and Clair deployments. Each service must use its own dedicated Redis instance.<br>Sharing Redis with other workloads is not supported, because connection-intensive components such as Project Quay and Clair can quickly exhaust available Redis connections and degrade performance.

#### Configure an external Redis connection { #integrating-external-redis-db }

Manage your own Redis infrastructure by using an external Redis database with Project Quay. 

To integrate an existing Redis database with your Project Quay registry, you can set the `redis` component to unmanaged and configure `BUILDLOGS_REDIS` and `USER_EVENTS_REDIS` in the `configBundleSecret` resource.

!!! warning

    Do not share the same Redis instance between Project Quay and Clair deployments. Each service must use its own dedicated Redis instance.<br>Sharing Redis with other workloads is not supported, because connection-intensive components such as Project Quay and Clair can quickly exhaust available Redis connections and degrade performance.

**Procedure**

1. In the OpenShift Container Platform web console, navigate to **Operators** → **Installed Operators**.

2. Click **Red Hat Quay**.

3. Click **QuayRegistry**.

4. Click the name of your Project Quay registry, for example, **example-registry**.

5. Click **YAML**.

6. Set the `redis` component to unmanaged by adding the following entry under `spec.components`:

    ```yaml
        - kind: redis
          managed: false
    ```

7. Click **Save**.

8. Click **Details** → the name of your `Config Bundle Secret` resource.

9. On the **Secret details** page, click **Actions** → **Edit Secret**.

10. In the `config.yaml` section, add entries for your external Redis instance. For example:

    ```yaml
    BUILDLOGS_REDIS:
      host: redis.example.com
      port: 6379
      ssl: false

    USER_EVENTS_REDIS:
      host: redis.example.com
      port: 6379
      ssl: false
    ```

    !!! warning

        If both the `BUILDLOGS_REDIS` and `USER_EVENTS_REDIS` fields reference the same Redis deployment, ensure that your Redis service can handle the combined connection load.<br>For large or high-throughput registries, use separate Redis databases or clusters for these components.

11. Optional: Add additional database configuration fields, such as `DB_CONNECTION_ARGS` or SSL/TLS connection arguments. For more information, see [Redis configuration fields](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-redis).

12. Click **Save**.

### About Horizontal Pod Autoscaling (HPA) { #about-hpa }

Horizontal Pod Autoscalers (HPAs) automatically adjust the number of running pods based on CPU and memory utilization. Project Quay deployments include managed HPAs for key components to ensure availability and performance during load spikes or maintenance events.

A typical Project Quay deployment includes the following pods:

- Two pods for the Project Quay application (`example-registry-quay-app-*`)
- One Redis pod for Project Quay logging (`example-registry-quay-redis-*`)
- One PostgreSQL pod for metadata storage (`example-registry-quay-database-*`)
- Two `Quay` mirroring pods (`example-registry-quay-mirror-*`)
- Two pods for Clair (`example-registry-clair-app-*`)
- One PostgreSQL pod for Clair (`example-registry-clair-postgres-*`)

HPAs are managed by default for the `Quay`, `Clair`, and `Mirror` components, each starting with two replicas to prevent downtime during upgrades, reconfigurations, or pod rescheduling ev

#### Manage Horizontal Pod Autoscaling { #operator-hpa-overview }

To customize scaling thresholds or replica limits for your Project Quay registry, you can set the `horizontalpodautoscaler` component to unmanaged in the `QuayRegistry` custom resource. You can then explicitly set replica counts for the `quay`, `clair`, and `mirror` components.

!!! note

    The following procedure uses the OpenShift Container Platform web console to configure the Project Quay registry to use an external PostgreSQL database. For most users, use the web console is simpler.

    This procedure can also be done by using the `oc` CLI and following the instructions in "Modifying the QuayRegistry CR by using the CLI" and " Modifying the configuration file by using the CLI".

**Procedure**

1. Edit your `QuayRegistry` CR:

    ```terminal
    $ oc edit quayregistry <quay_registry_name> -n <quay_namespace>
    ```

    ```yaml
    apiVersion: quay.redhat.com/v1
    kind: QuayRegistry
    metadata:
      name: quay-registry
      namespace: quay-enterprise
    spec:
      components:
        - kind: horizontalpodautoscaler
          managed: false
        - kind: quay
          managed: true
          overrides:
            replicas: null
        - kind: clair
          managed: true
          overrides:
            replicas: null
        - kind: mirror
          managed: true
          overrides:
            replicas: null
    # ...
    ```

2. Create a custom `HorizontalPodAutoscaler` resource with your desired configuration, for example:

    ```yaml
    kind: HorizontalPodAutoscaler
    apiVersion: autoscaling/v2
    metadata:
      name: quay-registry-quay-app
      namespace: quay-enterprise
    spec:
      scaleTargetRef:
        kind: Deployment
        name: quay-registry-quay-app
        apiVersion: apps/v1
      minReplicas: 3
      maxReplicas: 20
      metrics:
        - type: Resource
          resource:
            name: memory
            target:
              type: Utilization
              averageUtilization: 90
        - type: Resource
          resource:
            name: cpu
            target:
              type: Utilization
              averageUtilization: 90
    ```

3. Apply the new HPA configuration to your cluster:

    ```terminal
    $ oc apply -f <custom_hpa>.yaml
    ```

    ```terminal
    horizontalpodautoscaler.autoscaling/quay-registry-quay-app created
    ```

**Verification**

1. Verify that your Project Quay application pods are running:

    ```terminal
    $ oc get pod | grep quay-app
    ```

    ```terminal
    quay-registry-quay-app-5b8fd49d6b-7wvbk         1/1     Running     0          34m
    quay-registry-quay-app-5b8fd49d6b-jslq9         1/1     Running     0          3m42s
    quay-registry-quay-app-5b8fd49d6b-pskpz         1/1     Running     0          43m
    ```

2. Verify that your custom HPA is active:

    ```terminal
    $ oc get hpa
    ```

    ```terminal
    NAME                     REFERENCE                           TARGETS            MINPODS   MAXPODS   REPLICAS   AGE
    quay-registry-quay-app   Deployment/quay-registry-quay-app   67%/90%, 54%/90%   3         20        3          51m
    ```

### Configure custom ingress { #operator-custom-ingress }

You can configure custom ingress for Project Quay by disabling the Operator-managed `route` component and managing your own routes or ingress controllers. 

Managing your own routes or ingress controllers is useful when your environment requires a custom SSL/TLS setup, specific DNS naming conventions, or when Project Quay is deployed behind a load balancer or proxy that handles TLS termination.

The Project Quay Operator separates route management from SSL/TLS configuration by introducing a distinct `tls` component. You can therefore manage each independently, depending on whether Project Quay or the cluster should handle TLS termination. For more information about using SSL/TLS certificates with your deployment, see "Securing Project Quay".

!!! note

    If you disable the managed `route`, you are responsible for creating and managing a `Route`, `Ingress`, or `Service` to expose Project Quay. Ensure that your DNS entry matches the `SERVER_HOSTNAME` configured in `config.yaml`.

#### Disable the Route component { #disabling-route-component }

To prevent the Project Quay Operator from creating a route, you can set the `route` component to unmanaged in the `QuayRegistry` custom resource. You must then configure SSL/TLS handling in your `config.yaml` file.

**Procedure**

1. In your `quayregistry.yaml` file, set the `route` component as `managed: false`:

    ```yaml
    apiVersion: quay.redhat.com/v1
    kind: QuayRegistry
    metadata:
      name: example-registry
      namespace: quay-enterprise
    spec:
      components:
        - kind: route
          managed: false
    ```

2. In your `config.yaml` file, configure Project Quay to handle SSL/TLS. For example:

    ```yaml
    # ...
    EXTERNAL_TLS_TERMINATION: false
    SERVER_HOSTNAME: example-registry-quay-quay-enterprise.apps.user1.example.com
    PREFERRED_URL_SCHEME: https
    # ...
    ```

    If the configuration is incomplete, the following error might appear:

    ```json
    {
      "reason":"ConfigInvalid",
      "message":"required component `route` marked as unmanaged, but `configBundleSecret` is missing necessary fields"
    }
    ```

#### Configure SSL/TLS and routes { #configuring-ssl-tls-routes }

Configuring SSL/TLS and routes for Project Quay lets you control how TLS termination and route management work together. The `tls` component provides support for OpenShift Container Platform edge termination routes and enables independent control of route management and TLS certificate handling.

`EXTERNAL_TLS_TERMINATION: true` is the default, opinionated setting, which assumes the cluster manages TLS termination.

!!! note

    - When `tls` is **managed**, the cluster’s default wildcard certificate is used.
    - When `tls` is **unmanaged**, you must supply your own SSL/TLS certificate and key pair.

Multiple valid configurations are possible, as shown in the following table:

**Valid configuration options for TLS and routes**

| Option                           | Route     | TLS       | Certs provided | Result                                                                          |
| -------------------------------- | --------- | --------- | -------------- | ------------------------------------------------------------------------------- |
| My own load balancer handles TLS | Managed   | Managed   | No             | Edge route using default cluster wildcard certificate                           |
| Project Quay handles TLS         | Managed   | Unmanaged | Yes            | Passthrough route with certificates mounted in the Project Quay pod             |
| Project Quay handles TLS         | Unmanaged | Unmanaged | Yes            | Certificates set inside the Project Quay pod; user must manually create a route |

### Disabling the monitoring component { #operator-unmanaged-monitoring }

Disabling the monitoring component sets the monitoring component to unmanaged in the `QuayRegistry` custom resource. You must disable monitoring when you install the Project Quay Operator in a single namespace, or you can disable it in multi-namespace installations to use your own monitoring stack.

!!! note

    Monitoring cannot be enabled when the Project Quay Operator is installed in a single namespace.

    You might also disable monitoring in multi-namespace deployments if you use an external Prometheus or Grafana instance, want to reduce resource overhead, or require custom observability integration.

```yaml
apiVersion: quay.redhat.com/v1
kind: QuayRegistry
metadata:
  name: example-registry
  namespace: quay-enterprise
spec:
  components:
    - kind: monitoring
      managed: false
```

### Disabling the mirroring component { #operator-unmanaged-mirroring }

Repository mirroring in Project Quay allows you to automatically synchronize container images from remote registries into your local Project Quay instance. The Project Quay Operator deploys a separate **mirroring worker** component that handles these synchronization tasks.

You can disable the managed mirroring component by setting it to `managed: false` in the `QuayRegistry` custom resource.

!!! note

    Disabling managed mirroring means that the Operator does not deploy or reconcile any mirroring pods. You are responsible for creating, scheduling, and maintaining mirroring jobs manually. For most production deployments, leaving mirroring as `managed: true` is recommended.

```yaml
apiVersion: quay.redhat.com/v1
kind: QuayRegistry
metadata:
  name: example-registry
  namespace: quay-enterprise
spec:
  components:
    - kind: mirroring
      managed: false
```

### Configuring QuayRegistry CR resources { #configuring-resources-managed-components }

Configuring resources for managed components lets you adjust CPU and memory requests and limits for `quay`, `clair`, `mirror`, `redis`, and database pods. You can configure resources to run smaller test clusters or request more resources upfront to avoid performance issues. 

The following components should not be set lower than their minimum requirements. Setting resources too low can cause issues with your deployment and, in some cases, result in failure of the pod’s deployment.

- `quay`: Minimum of 6 GB, 2vCPUs
- `clair`: Recommended of 2 GB memory, 2 vCPUs
- `clairpostgres`: Minimum of 200 MB

You can configure resource requests on the OpenShift Container Platform UI or directly by updating the `QuayRegistry` CR via the CLI.

!!! warning

    The default values set for these components are the suggested values. Setting resource requests too high or too low might lead to inefficient resource utilization, or performance degradation, respectively.

#### Configure resource requests by using the OpenShift Container Platform web console { #configuring-resources-ocp-ui }

To configure resource requests for your Project Quay registry components, you can use the OpenShift Container Platform web console to edit the `QuayRegistry` custom resource. You can set CPU and memory limits and requests for `quay`, `clair`, `mirror`, `redis`, and database pods.

**Procedure**

1. On the OpenShift Container Platform developer console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

2. Click **QuayRegistry**.

3. Click the name of your registry, for example, **example-registry**.

4. Click **YAML**.

5. In the `spec.components` field, you can override the resources of all components by setting values for the `.overrides.resources.limits` and the `overrides.resources.requests` fields. You can also specify a `storageClassName` for `postgres`, `clairpostgres`, and `clair` resources. For `postgres` and `clairpostgres`, these fields must be defined during initial installation of the component. For `clair`, `storageClassName` applies to the ephemeral scratch volume used for image layer extraction. For example:

    ```yaml
    spec:
      components:
        - kind: clair
          managed: true
          overrides:
            resources:
              limits:
                cpu: "5"     # Limiting to 5 CPU (equivalent to 5000m or 5000 millicpu)
                memory: "18Gi"  # Limiting to 18 Gibibytes of memory
              requests: 
                cpu: "4"     # Requesting 4 CPU
                memory: "4Gi"   # Requesting 4 Gibibytes of memory
        - kind: postgres
          managed: true
          overrides:
            storageClassName: "local-path"
            resources:
              limits: {}
              requests:
                cpu: "700m"   # Requesting 700 millicpu or 0.7 CPU
                memory: "4Gi"   # Requesting 4 Gibibytes of memory
        - kind: mirror
          managed: true
          overrides:
            resources:
              limits:
              requests:
                cpu: "800m"   # Requesting 800 millicpu or 0.8 CPU
                memory: "1Gi"   # Requesting 1 Gibibyte of memory
        - kind: quay
          managed: true
          overrides:
            resources:
              limits:
                cpu: "4"    # Limiting to 4 CPU
                memory: "10Gi"   # Limiting to 10 Gibibytes of memory
              requests:
                cpu: "4"   # Requesting 4 CPU
                memory: "10Gi"   # Requesting 10 Gibi of memory
        - kind: redis
          managed: true
          overrides:
            resources:
              limits:
                cpu: "400m"   # Limiting to 400 millicpu or 0.4 CPU
                memory: "400Mi"   # Limiting to 400 Mebibytes of memory
              requests:
                cpu: "400m"   # Requesting 400 millicpu or 0.4 CPU
                memory: "400Mi"   # Requesting 400 Mebibytes of memory
        - kind: clairpostgres
          managed: true
          overrides:
            storageClassName: "local-path"
            resources:
              limits:
                cpu: "800m"   # Limiting to 800 millicpu or 0.8 CPU
                memory: "3Gi"   # Limiting to 3 Gibibytes of memory
              requests: {}
    ```

    - `limits`: Setting the `limits` or `requests` fields to `{}` uses the default values for these resources.
    - `limits`: Leaving the `limits` or `requests` field empty puts no limitations on these resources.

#### Configure resource requests by using the CLI { #configuring-resources-ocp-yaml }

To configure resource requests for your Project Quay registry components after deployment, you can edit the `QuayRegistry` custom resource using the CLI. You can set CPU and memory limits and requests for `quay`, `clair`, `mirror`, `redis`, and database pods. 

**Procedure**

1. Edit the `QuayRegistry` CR by entering the following command:

    ```terminal
    $ oc edit quayregistry <registry_name> -n <namespace>
    ```

2. Make any desired changes. For example:

    ```yaml
        - kind: quay
          managed: true
          overrides:
            resources:
              limits: {}
              requests:
                cpu: "0.7"   # Requesting 0.7 CPU (equivalent to 500m or 500 millicpu)
                memory: "512Mi"   # Requesting 512 Mebibytes of memory
    ```

3. Save the changes.

## Monitoring and debugging the QuayRegistry CR { #operator-quayregistry-troubleshooting }

To monitor and debug issues during Project Quay registry deployment, you can check the `QuayRegistry` custom resource status using the OpenShift Container Platform web console **Events** page or the `oc` CLI. These methods help you identify and resolve deployment problems.

### Monitoring and debugging the QuayRegistry CR by using the OpenShift Container Platform web console { #operator-quayregistry-status }

To monitor and debug your Project Quay registry deployment, you can check the **Events** page on the OpenShift Container Platform web console. The **Events** page shows lifecycle observability and helps you identify problems related to registry deployment.

**Prerequisites**

- You have deployed a Project Quay registry.

**Procedure**

1. On the OpenShift Container Platform web console, click **Operators** → **Installed Operators** → **Red Hat Quay**.

2. On the **Project Quay Operator** details page, click **Quay Registry**.

3. Click the name of the registry → **Events**. On this page, events a streamed in real-time.

4. Optional: To reveal more information about deployment issues, you can click the name of the registry on the **Events** page to navigate to the **QuayRegistry details** page. On the **QuayRegistry details page**, you can view the condition of all `QuayRegistry` CR components.

    If the registry status shows `RolloutBlocked`, check the condition message and Events for details. Invalid PostgreSQL TLS configuration, such as a missing or expired certificate Secret, also sets `RolloutBlocked`.

### Monitoring and debugging the QuayRegistry CR by using the CLI { #operator-monitor-deploy-cli }

To monitor and debug your Project Quay registry deployment, you can use the `oc` CLI to check the `QuayRegistry` custom resource status. The `Status` field shows component health and helps you troubleshoot deployment issues.

With the `oc` CLI, you can obtain the following information about the `QuayRegistry` CR:

- The `conditions` field, which field shows the status of all `QuayRegistry` components.
- The `currentVersion` field, which shows the version of Project Quay.
- The `registryEndpoint` field, which shows the publicly available hostname of the registry.

**Prerequisites**

- You have deployed a Project Quay registry by using the web console or the CLI.

**Procedure**

1. View the state of deployed components by entering the following command:

    ```terminal
    $ oc get pods -n quay-enterprise
    ```

    ```terminal
    NAME                                                   READY   STATUS              RESTARTS   AGE
    example-registry-clair-app-86554c6b49-ds7bl            0/1     ContainerCreating   0          2s
    example-registry-clair-app-86554c6b49-hxp5s            0/1     Running             1          17s
    example-registry-clair-postgres-68d8857899-lbc5n       0/1     ContainerCreating   0          17s
    example-registry-quay-app-upgrade-h2v7h                0/1     ContainerCreating   0          9s
    example-registry-quay-database-66f495c9bc-wqsjf        0/1     ContainerCreating   0          17s
    example-registry-quay-mirror-854c88457b-d845g          0/1     Init:0/1            0          2s
    example-registry-quay-mirror-854c88457b-fghxv          0/1     Init:0/1            0          17s
    example-registry-quay-postgres-init-bktdt              0/1     Terminating         0          17s
    example-registry-quay-redis-f9b9d44bf-4htpz            0/1     ContainerCreating   0          17s
    ```

2. Return information about your deployment by entering the following command:

    ```terminal
    $ oc get quayregistry -n <namespace> -o yaml
    ```

    ```terminal
    apiVersion: v1
    items:
    - apiVersion: quay.redhat.com/v1
      kind: QuayRegistry
      metadata:
        annotations:
    ...
      spec:
        components:
        - kind: clair
          managed: true
        - kind: objectstorage
          managed: false
    ...
     status:
        conditions:
        - lastTransitionTime: "2025-10-01T18:46:13Z"
          lastUpdateTime: "2025-10-07T13:12:54Z"
          message: Horizontal pod autoscaler found
          reason: ComponentReady
          status: "True"
          type: ComponentHPAReady
    ...
        currentVersion: v3.15.2
        lastUpdated: 2025-10-07 13:12:54.48811705 +0000 UTC
        registryEndpoint: https://example-registry-quay-cluster-new.gcp.quaydev.org (3)
    ```

    - `conditions` shows information about the status of all `QuayRegistry` components.
    - `currentVersion` shows the current version that the registry is using.
    - `registryEndpoint` shows the publicly available hostname of the registry.

**Additional resources**

- [Project Quay features](https://access.redhat.com/documentation/en-us/red_hat_quay/3/html-single/red_hat_quay_operator_features/)
- [Securing Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/3/html/securing_red_hat_quay/index)
- [Builders and image automation](https://docs.redhat.com/en/documentation/red_hat_quay/3/html/builders_and_image_automation/index)
