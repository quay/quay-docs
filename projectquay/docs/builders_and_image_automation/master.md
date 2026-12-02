---
title: Builders and image automation
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Builders and image automation { #quay-builders-image-automation }

To automate container image builds from Dockerfiles in Project Quay, you can configure bare metal and virtual builders and configure build triggers. Build triggers start builds when code changes occur, or you can start builds manually when needed.

## Container image builds { #builds-overview }

Project Quay can build container images from Dockerfiles on worker nodes. You can start builds manually or automatically from source-control events so that registry images stay aligned with your code.

Builds are supported on Project Quay on OpenShift Container Platform and Kubernetes. A build manager coordinates build jobs. You can run builders on bare metal nodes or as virtual (unprivileged container) builders, depending on isolation needs and available infrastructure.

When you plan builds, decide whether Project Quay should own image builds in your pipeline or whether an external CI system should push finished images into the registry. If you use Project Quay builds, choose a builder strategy and confirm networking constraints for your cluster.

!!! note

    Running builds directly in a container on bare metal does not provide the same isolation as virtual machines, but it still provides meaningful process isolation.

**Additional resources**

- [Build automation architecture guide](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_architecture/index#arch-intro-build-automation)

### Building container images { #building-dockerfiles }

The Project Quay builds feature supports building Docker and Podman container images from Dockerfiles. You can create containerized applications by defining build contexts and using base images from public repositories.

!!! note

    Because blueprints rely on images from other public repositories, they might be subject to rate limiting. Consequently, your build *could* fail.

Quay supports the ability to build Docker and Podman container images. This functionality is valuable for developers and organizations who rely on container and container orchestration.

For Quay.io users, this feature works the same across both free, and paid, tier plans. However, Quay.io limits the number of simultaneous builds that a single user can submit at one time.

#### Build contexts { #build-contexts }

When building an image with Docker or Podman, a directory is specified to become the *build context*. This is true for both manual Builds and Build triggers, because the Build that is created by Quay is no different than running `docker build` or `podman build` on your local machine.

Quay Build contexts are always specified in the *subdirectory* from the Build setup, and fallback to the root of the Build source if a directory is not specified.

When a build is triggered, Quay Build workers clone the Git repository to the worker machine, and then enter the Build context before conducting a Build.

For Builds based on `.tar` archives, Build workers extract the archive and enter the Build context. For example:

```terminal title="Extracted Build archive "
example
├── .git
├── Dockerfile
├── file
└── subdir
    └── Dockerfile
```

Imagine that the *Extracted Build archive* is the directory structure got a Github repository called **example.** If no subdirectory is specified in the Build trigger setup, or when manually starting the Build, the Build operates in the example directory.

If a subdirectory is specified in the Build trigger setup, for example, `subdir`, only the Dockerfile within it is visible to the Build. This means that you cannot use the `ADD` command in the Dockerfile to add `file`, because it is outside of the Build context.

Unlike Docker Hub, the Dockerfile is part of the Build context on Quay. As a result, it must not appear in the `.dockerignore` file.

## Configure the OpenShift Container Platform TLS component for builds { #configuring-openshift-tls-component-builds }

To enable the builds feature with unmanaged TLS in Project Quay, you can add the builder route name to the Subject Alternative Name (SAN) field in your SSL/TLS certificate configuration.

The `tls` component of the `QuayRegistry` custom resource definition (CRD) allows you to control whether SSL/TLS are managed by the Project Quay Operator, or self managed. In its current state, Project Quay does not support the *builds* feature, or the *builder* workers, when the `tls` component is managed by the Project Quay Operator.

When setting the `tls` component to `unmanaged`, you must supply your own `ssl.cert` and `ssl.key` files. Additionally, if you want your cluster to support *builders*, or the worker nodes that are responsible for building images, you must add both the `Quay` route and the `builder` route name to the SAN list in the certificate. Alternatively, however, you could use a wildcard.

**Prerequisites**

- You have set the `tls` component to `unmanaged` and uploaded custom SSL/TLS certificates to the Project Quay Operator. For more information, see [SSL and TLS for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#ssl-tls-quay-overview).

**Procedure**

- In the configuration file that defines your SSL/TLS certificate parameters, for example, `openssl.cnf`, add the following information to the certificate’s Subject Alternative Name (SAN) field. For example:

    ```yaml
    # ...
    [alt_names]
    <quay_registry_name>-quay-builder-<namespace>.<domain-name>:443
    # ...
    ```

    For example:

    ```yaml
    # ...
    [alt_names]
    example-registry-quay-builder-quay-enterprise.apps.cluster-new.gcp.quaydev.org:443
    # ...
    ```

## Bare metal builds { #bare-metal-builds }

Bare metal builds run Project Quay build workers on physical Project Quay on OpenShift Container Platform or Kubernetes nodes so you can use existing hardware capacity for Dockerfile builds.

Use bare metal builds when you want builders on dedicated worker nodes and can accept container-level isolation rather than a full virtual machine per build. Plan for labeled worker nodes that can schedule build pods, a builder service account with the required permissions, and network access from builders to the build manager and to your Git sources.

Configure bare metal builder infrastructure when you are ready to implement builds; planning focuses on node capacity, isolation tradeoffs, and whether bare metal or virtual builders better match your security model.

### Configure bare metal builds for Project Quay on OpenShift Container Platform { #prepare-ocp-for-bare-metal-builds }

To configure bare metal builds for Project Quay on OpenShift Container Platform with Project Quay, you can create a build project, configure service accounts, and update your configuration file.

!!! note

    If you are using the Project Quay Operator on OpenShift Container Platform with a managed `route` component in your `QuayRegistry` CRD, see "Project Quay on OpenShift Container Platform *builds* limitations with self-managed *routes*".

**Prerequisites**

- You have an OpenShift Container Platform cluster provisioned with the Project Quay Operator running.
- You have set the `tls` component to `unmanaged` and uploaded custom SSL/TLS certificates to the Project Quay Operator. For more information, see [SSL and TLS for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#ssl-tls-quay-overview).
- You are logged into OpenShift Container Platform as a cluster administrator.

**Procedure**

1. Enter the following command to create a project where Builds will be run, for example, `bare-metal-builder`:

    ```terminal
    $ oc new-project bare-metal-builder
    ```

2. Create a new `ServiceAccount` in the `bare-metal-builder` namespace by entering the following command:

    ```terminal
    $ oc create sa -n bare-metal-builder quay-builder
    ```

3. Enter the following command to grant a user the `edit` role within the `bare-metal-builder` namespace:

    ```terminal
    $ oc policy add-role-to-user -n bare-metal-builder edit system:serviceaccount:bare-metal-builder:quay-builder
    ```

4. Enter the following command to retrieve a token associated with the `quay-builder` service account in the `bare-metal-builder` namespace. This token is used to authenticate and interact with the OpenShift Container Platform cluster’s API server.

    1. If your OpenShift Container Platform cluster is version 4.11+, enter the following command:

        ```terminal
        oc create token quay-builder  -n bare-metal-builder --duration 24h
        ```

    2. If your OpenShift Container Platform cluster is earlier than version 4.11, for example, version 4.10, enter the following command:

        ```terminal
        $ oc sa get-token -n bare-metal-builder quay-builder
        ```

5. Identify the URL for the OpenShift Container Platform cluster’s API server. This can be found in the OpenShift Container Platform web console.

6. Identify a worker node label to be used when scheduling *build jobs*. Because *build pods* must run on bare metal worker nodes, typically these are identified with specific labels.

    Check with your cluster administrator to determine exactly which node label should be used.

7. Obtain the Kube API Server’s certificate authority (CA) to add to Project Quay’s extra certificates.

    1. On OpenShift Container Platform versions 4.15+, enter the following commands to obtain the name of the secret containing the CA:

        ```terminal
        $ oc extract cm/kube-root-ca.crt -n openshift-apiserver
        ```

        ```terminal
        $ mv ca.crt build_cluster.crt
        ```

    2. On OpenShift Container Platform versions earlier than 4.15, for example, 4.14, enter the following command:

        ```terminal
        $ oc get sa openshift-apiserver-sa --namespace=openshift-apiserver -o json | jq '.secrets[] | select(.name | contains("openshift-apiserver-sa-token"))'.name
        ```

    3. Obtain the `ca.crt` key value from the secret in the OpenShift Container Platform Web Console. The value begins with **"-----BEGIN CERTIFICATE-----"\`**.

    4. Import the CA to Project Quay. Ensure that the name of this file matches the `K8S_API_TLS_CA` field used in Step 9.

8. Create the following `SecurityContextConstraints` resource for the `ServiceAccount`:

    ```yaml
    apiVersion: security.openshift.io/v1
    kind: SecurityContextConstraints
    metadata:
      name: quay-builder
    priority: null
    readOnlyRootFilesystem: false
    requiredDropCapabilities: null
    runAsUser:
      type: RunAsAny
    seLinuxContext:
      type: RunAsAny
    seccompProfiles:
    - '*'
    supplementalGroups:
      type: RunAsAny
    volumes:
    - '*'
    allowHostDirVolumePlugin: true
    allowHostIPC: true
    allowHostNetwork: true
    allowHostPID: true
    allowHostPorts: true
    allowPrivilegeEscalation: true
    allowPrivilegedContainer: true
    allowedCapabilities:
    - '*'
    allowedUnsafeSysctls:
    - '*'
    defaultAddCapabilities: null
    fsGroup:
      type: RunAsAny
    ---
    apiVersion: rbac.authorization.k8s.io/v1
    kind: Role
    metadata:
      name: quay-builder-scc
      namespace: bare-metal-builder
    rules:
    - apiGroups:
      - security.openshift.io
      resourceNames:
      - quay-builder
      resources:
      - securitycontextconstraints
      verbs:
      - use
    ---
    apiVersion: rbac.authorization.k8s.io/v1
    kind: RoleBinding
    metadata:
      name: quay-builder-scc
      namespace: bare-metal-builder
    subjects:
    - kind: ServiceAccount
      name: quay-builder
    roleRef:
      apiGroup: rbac.authorization.k8s.io
      kind: Role
      name: quay-builder-scc
    ```

9. Update the `config.yaml` file of your Project Quay on OpenShift Container Platform deployment to include an appropriate *bare metal builds* configuration by using the OpenShift Container Platform web console.

    1. Click **Operators** → **Installed Operators** → **Red Hat Quay** → **Quay Registry**.

    2. Click the name of your registry, for example, **example-registry**.

    3. Under **Config Bundle Secret**, click the name of your configuration bundle, for example, **extra-ca-certificate-config-bundle-secret**.

    4. Click **Actions** → **Edit Secret**.

    5. Add the following information to your Project Quay `config.yaml` file, replacing each value with information that is relevant to your specific installation:

        ```yaml
        FEATURE_USER_INITIALIZE: true
        BROWSER_API_CALLS_XHR_ONLY: false
        SUPER_USERS:
        - <superusername>
        FEATURE_USER_CREATION: false
        FEATURE_QUOTA_MANAGEMENT: true
        FEATURE_BUILD_SUPPORT: True
        BUILDMAN_HOSTNAME: ${BUILDMAN_HOSTNAME}:443
        BUILD_MANAGER:
        - ephemeral
        - ALLOWED_WORKER_COUNT: 10
          ORCHESTRATOR_PREFIX: buildman/production/
            ORCHESTRATOR:
              REDIS_HOST: <sample_redis_hostname>
              REDIS_PASSWORD: ""
              REDIS_SSL: false
              REDIS_SKIP_KEYSPACE_EVENT_SETUP: false
          EXECUTORS:
          - EXECUTOR: kubernetes
            BUILDER_NAMESPACE: <sample_builder_namespace>
            K8S_API_SERVER: <sample_k8s_api_server>
            K8S_API_TLS_CA: <sample_crt_file>
            VOLUME_SIZE: 8G
            KUBERNETES_DISTRIBUTION: openshift
            CONTAINER_MEMORY_LIMITS: 1G
            CONTAINER_CPU_LIMITS: 300m
            CONTAINER_MEMORY_REQUEST: 1G
            CONTAINER_CPU_REQUEST: 300m
            NODE_SELECTOR_LABEL_KEY: beta.kubernetes.io/instance-type
            NODE_SELECTOR_LABEL_VALUE: n1-standard-4
            CONTAINER_RUNTIME: podman
            SERVICE_ACCOUNT_NAME: <sample_service_account_name>
            SERVICE_ACCOUNT_TOKEN: <sample_account_token>
            QUAY_USERNAME: <quay_username>
            QUAY_PASSWORD: <quay_password>
            WORKER_IMAGE: <registry>/quay-quay-builder
            WORKER_TAG: <some_tag>
            BUILDER_VM_CONTAINER_IMAGE: registry.redhat.io/quay/quay-builder-qemu-rhcos-rhel8:v3.9.10-4
            SETUP_TIME: 180
            MINIMUM_RETRY_THRESHOLD: 0
            SSH_AUTHORIZED_KEYS:
            - <ssh-rsa 12345 someuser@email.com>
            - <ssh-rsa 67890 someuser2@email.com>
            HTTP_PROXY: <http://10.0.0.1:80>
            HTTPS_PROXY: <http://10.0.0.1:80>
            NO_PROXY: <hostname.example.com>
        ```

        where:

        `BUILDMAN_HOSTNAME`
        :   Specifies the hostname of the Project Quay registry. Obtain this by running the following command: `$ oc get route quayregistry-quay-builder -n ${QUAY_PROJECT} -o jsonpath='{.spec.host}'`.

`BUILD_MANAGER.ORCHESTRATOR.REDIS_HOST`
:   Specifies the hostname for your Redis service.

`BUILD_MANAGER.EXECUTORS.BUILDER_NAMESPACE`
:   Specifies the name of your *bare metal builds* namespace. This example used `bare-metal-builder`.

`BUILD_MANAGER.EXECUTORS.K8S_API_SERVER`
:   Specifies the `K8S_API_SERVER` is obtained by running `$ oc cluster-info`.

`BUILD_MANAGER.EXECUTORS.K8S_API_TLS_CA`
:   Specifies the name of your custom CA cert, for example, `K8S_API_TLS_CA: /conf/stack/extra_ca_certs/build-cluster.crt`.

`BUILD_MANAGER.EXECUTORS.CONTAINER_MEMORY_LIMITS`
:   Specifies the memory limit for your container. Defaults to `5120Mi` if left unspecified.

`BUILD_MANAGER.EXECUTORS.CONTAINER_CPU_LIMITS`
:   Specifies the CPU limit for your container. Defaults to `1000m` if left unspecified.

`BUILD_MANAGER.EXECUTORS.CONTAINER_MEMORY_REQUEST`
:   Specifies the memory request for your container. Defaults to `3968Mi` if left unspecified.

`BUILD_MANAGER.EXECUTORS.CONTAINER_CPU_REQUEST`
:   Specifies the CPU request for your container. Defaults to `500m` if left unspecified.

`BUILD_MANAGER.EXECUTORS.SERVICE_ACCOUNT_TOKEN`
:   Specifies the token for your service account. Obtain this by running `$ oc create sa`.

`BUILD_MANAGER.EXECUTORS.SSH_AUTHORIZED_KEYS`
:   Specifies the SSH authorized keys for your build environment. This key, or keys, should correspond to the private key that an admin or developer will use to SSH into the build worker for debugging purposes. This key can be obtained by establishing an SSH connection to the remote host using a specific SSH key and port. For example: `$ ssh -i /path/to/ssh/key/set/in/ssh_authorized_keys -p 9999 core@localhost`.

1. Restart your Project Quay registry to enable the *builds* feature.

#### Builder configuration with Amazon Elastic Compute Cloud { #setting-up-builds-aws }

To configure Amazon EC2 instances as build worker nodes in Project Quay, you can modify your configuration bundle to use EC2 executors. This provides a backup solution when your OpenShift build workers are overloaded or unavailable.

!!! note

    Amazon EC2 builds are not supported by Red Hat. This is currently provided as an upstream feature only.

```yaml title="Example configuration for bare metal builds with Amazon EC2"
  EXECUTORS:
    - EXECUTOR: ec2
      QUAY_USERNAME: <quay_username>
      QUAY_PASSWORD: <quay_pass>
      WORKER_IMAGE: quay.io/quay/quay-builder
      WORKER_TAG: latest
      EC2_REGION: us-east-1
      COREOS_AMI: ami-02545325b519192df # Fedora CoreOS (1)
      AWS_ACCESS_KEY: *****
      AWS_SECRET_KEY: *****
      EC2_INSTANCE_TYPE: t2.large
      EC2_VPC_SUBNET_ID: <some_subnet>
      EC2_SECURITY_GROUP_IDS:
      - <sg-somesg>
      EC2_KEY_NAME: <some_key>
      BLOCK_DEVICE_SIZE: 58
      SSH_AUTHORIZED_KEYS: (2)
      - <ssh-rsa 12345 user1@email.com>
      - <ssh-rsa 67890 user2@email.com>
      HTTP_PROXY: <http://10.0.0.1:80>
      HTTPS_PROXY: <http://10.0.0.1:80>
      NO_PROXY: <hostname.example.com>
```

where:

`COREOS_AMI::` Specifies an AMI name where *builds* will be run. Unlike bare metal *builds*, these container *builds* are done directly within an ephemeral EC2 instance. This AMI must utilize ignition and contain a docker. The AMI shown in this example is used by {quay.io} for its build system. `SSH_AUTHORIZED_KEYS::` Allows public SSH keys to be added to the build environment for remote troubleshooting access. This key, or keys, should correspond to the private key that an admin or developer will use to SSH into the build worker for debugging purposes. This key can be obtained by establishing an SSH connection to the remote host using a specific SSH key and port. For example: `$ ssh -i /path/to/ssh/key/set/in/ssh_authorized_keys -p 9999 core@localhost`.

#### Builds limitations with managed routes { #quay-build-limitations-ocp-routes_quay-builders-image-automation }

Project Quay builds have networking constraints when Project Quay on OpenShift Container Platform uses managed routes. Plan for these constraints so build workers can reach the build manager.

OpenShift Container Platform routes typically serve traffic on a single port. Because builds use gRPC, the Operator creates a dedicated `Route` that directs that traffic to the build manager.

When you plan builds on OpenShift Container Platform, account for the following:

- OpenShift ingress must support HTTP/2 for the gRPC protocol used by the build manager.
- The build manager needs the build cluster CA certificate in the Project Quay configuration so workers can establish a secure connection.
- Build jobs must resolve the build manager hostname. Custom subdomains require DNS that points to the OpenShift router.

See "Configuring Project Quay builds for managed routes" for implementation steps.

#### Configure Project Quay builds for managed routes { #configuring-quay-builds-custom-hostname_quay-builders-image-automation }

To use Project Quay builds with managed routes and custom hostnames, you can configure DNS records and update your registry configuration. This enables gRPC communication between build executors and the build manager.

**Prerequisites**

- The Project Quay Operator is installed and a `QuayRegistry` exists.
- Your `kubectl` or `oc` CLI tool is configured for the target cluster.

**Procedure**

1. Enable HTTP/2 ingress on your OpenShift Container Platform cluster to support gRPC.

2. Retrieve the host address of the generated build-manager route:

    ```terminal
    $ kubectl get -n <namespace> route <quayregistry-name>-quay-builder -o jsonpath={.status.ingress[0].host}
    ```

3. Create a CNAME record with your DNS provider that points your custom hostname (for example, `builder-registry.example.com`) to the route host retrieved in the previous step.

4. Update the `Secret` referenced by `spec.configBundleSecret` in your `QuayRegistry` to include the build cluster CA certificate. The key must be named `extra_ca_cert_build_cluster.cert`.

5. Add the `BUILDMAN_HOSTNAME` field to your `config.yaml` and include the port number:

    ```yaml
    BUILDMAN_HOSTNAME: builder-registry.example.com:443
    BUILD_MANAGER:
    - ephemeral
      ALLOWED_WORKER_COUNT: 1
      ...
    ```

## Virtual builds { #red-hat-quay-builders-enhancement }

Virtual builds in Project Quay run build workers in unprivileged containers on Project Quay on OpenShift Container Platform. This approach provides process isolation without requiring a dedicated virtual machine for each build.

With virtual builds, the build manager creates a Kubernetes `Job` that starts a pod from the builder image. That image includes the builder binary and Podman. The pod runs unprivileged; the builder builds the image and reports status to the build manager.

### Virtual builds limitations { #quay-builds-limitations }

The following limitations apply to virtual builds:

- Running virtual builds in an unprivileged context might cause some Dockerfile commands that worked under a previous build strategy to fail. Changing build strategy can also affect build performance and reliability.
- Running virtual builds directly in a container does not provide the same isolation as virtual machines. Changing the build environment might cause builds that previously succeeded to fail.

### Configure virtual builds for Project Quay on OpenShift Container Platform { #builders-virtual-environment }

To configure virtual builds for Project Quay on OpenShift Container Platform with Project Quay, you can create a build project, configure service accounts, and update your configuration file.

!!! note

    - If you are using Amazon Web Service (AWS) S3 storage, you must modify your storage bucket in the AWS console, prior to running builders. See "Modifying your AWS S3 storage bucket" in the following section for the required parameters.
    - If you are using a Google Cloud Platform (GCP) object bucket, you must configure cross-origin resource sharing (CORS) to enable *virtual builds*.

**Prerequisites**

- You have an OpenShift Container Platform cluster provisioned with the Project Quay Operator running.
- You have set the `tls` component to `unmanaged` and uploaded custom SSL/TLS certificates to the Project Quay Operator. For more information, see [SSL and TLS for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#ssl-tls-quay-overview).
- You have configured the OpenShift Container Platform TLS component for builds.
- You are logged into OpenShift Container Platform as a cluster administrator.

**Procedure**

1. Create a new project where your virtual builders will be run, for example, `virtual-builders`, by running the following command:

    ```terminal
    $ oc new-project virtual-builders
    ```

2. Create a `ServiceAccount` in the project that will be used to run *builds* by entering the following command:

    ```terminal
    $ oc create sa -n virtual-builders quay-builder
    ```

    ```terminal title="Example output"
    serviceaccount/quay-builder created
    ```

3. Provide the created service account with editing permissions so that it can run a *build*:

    ```terminal
    $ oc adm policy -n virtual-builders add-role-to-user edit system:serviceaccount:virtual-builders:quay-builder
    ```

    ```terminal title="Example output"
    clusterrole.rbac.authorization.k8s.io/edit added: "system:serviceaccount:virtual-builders:quay-builder"
    ```

4. Grant the *builder* worker `anyuid scc` permissions by entering the following command. This requires cluster administrator privileges, which is required because *builders* must run as the Podman user for unprivileged or rootless builds to work.

    ```terminal
    $ oc adm policy -n virtual-builders add-scc-to-user anyuid -z quay-builder
    ```

    ```terminal title="Example output"
    clusterrole.rbac.authorization.k8s.io/system:openshift:scc:anyuid added: "quay-builder"
    ```

5. Obtain the token for the *builder* service account by entering the following command:

    ```terminal
    $ oc create token quay-builder -n virtual-builders
    ```

    !!! note

        When the token expires you will need to request a new token. Optionally, you can also add a custom expiration. For example, specify `--duration 20160m` to retain the token for two weeks.

    ```terminal title="Example output"
    <sample_account_token>...
    ```

6. Determine the *builder* route by entering the following command:

    ```terminal
    $ oc get route -n quay-enterprise
    ```

    ```terminal title="Example output"
    NAME: example-registry-quay-builder 
    HOST/PORT: example-registry-quay-builder-quay-enterprise.apps.stevsmit-cluster-new.gcp.quaydev.org
    PATH:
    SERVICES: example-registry-quay-app   
    PORT: grpc    
    TERMINATION: passthrough/Redirect   
    WILDCARD: None
    ```

7. Generate a self-signed SSL/TLS certificate with the `.crt` extension by entering the following command:

    ```terminal
    $ oc extract cm/kube-root-ca.crt -n openshift-apiserver
    ```

    ```terminal title="Example output"
    ca.crt
    ```

8. Rename the `ca.crt` file to `build-cluster.crt` by entering the following command:

    ```terminal
    $ mv ca.crt build-cluster.crt
    ```

9. Update the `config.yaml` file of your Project Quay on OpenShift Container Platform deployment to include an appropriate *virtual builds* configuration by using the OpenShift Container Platform web console.

    1. Click **Operators** → **Installed Operators** → **Red Hat Quay** → **Quay Registry**.

    2. Click the name of your registry, for example, **example-registry**.

    3. Under **Config Bundle Secret**, click the name of your configuration bundle, for example, **extra-ca-certificate-config-bundle-secret**.

    4. Click **Actions** → **Edit Secret**.

    5. Add an appropriate *virtual builds* configuration using the following as a reference:

        ```yaml
        FEATURE_USER_INITIALIZE: true
        BROWSER_API_CALLS_XHR_ONLY: false
        SUPER_USERS:
        - <superusername>
        FEATURE_USER_CREATION: false
        FEATURE_QUOTA_MANAGEMENT: true
        FEATURE_BUILD_SUPPORT: True
        BUILDMAN_HOSTNAME: <sample_build_route>
        BUILD_MANAGER:
          - ephemeral
          - ALLOWED_WORKER_COUNT: 1
            ORCHESTRATOR_PREFIX: buildman/production/
            JOB_REGISTRATION_TIMEOUT: 3600
            ORCHESTRATOR:
              REDIS_HOST: <sample_redis_hostname>
              REDIS_PASSWORD: ""
              REDIS_SSL: false
              REDIS_SKIP_KEYSPACE_EVENT_SETUP: false
            EXECUTORS:
              - EXECUTOR: kubernetesPodman
                NAME: openshift
                BUILDER_NAMESPACE: <sample_builder_namespace>
                SETUP_TIME: 180
                MINIMUM_RETRY_THRESHOLD: 0
                BUILDER_CONTAINER_IMAGE: quay.io/projectquay/quay-builder:{producty}
                # Kubernetes resource options
                K8S_API_SERVER: <sample_k8s_api_server>
                K8S_API_TLS_CA: <sample_crt_file>
                VOLUME_SIZE: 8G
                KUBERNETES_DISTRIBUTION: openshift
                CONTAINER_MEMORY_LIMITS: 1G
                CONTAINER_CPU_LIMITS: 300m
                CONTAINER_MEMORY_REQUEST: 1G
                CONTAINER_CPU_REQUEST: 300m
                NODE_SELECTOR_LABEL_KEY: ""
                NODE_SELECTOR_LABEL_VALUE: ""
                SERVICE_ACCOUNT_NAME: <sample_service_account_name>
                SERVICE_ACCOUNT_TOKEN: <sample_account_token>
                HTTP_PROXY: <http://10.0.0.1:80>
                HTTPS_PROXY: <http://10.0.0.1:80>
                NO_PROXY: <hostname.example.com>
        ```

        where:

        `BUILDMAN_HOSTNAME`
        :   Specifies that the build route is obtained by running `$ oc get route -n` with the namespace of your Project Quay on OpenShift Container Platform deployment. A port must be provided at the end of the route, and it should use the following format: `[quayregistry-cr-name]-quay-builder-[ocp-namespace].[ocp-domain-name]:443`.

        `BUILD_MANAGER.JOB_REGISTRATION_TIMEOUT`
        :   Specifies that you might receive the following error when set too low: `failed to register job to build manager: rpc error: code = Unauthenticated desc = Invalid build token: Signature has expired`. This parameter should be set to at least `240`.

        `BUILD_MANAGER.ORCHESTRATOR.REDIS_HOST`
        :   Specifies that you must update this field accordingly if your Redis host has a password or SSL/TLS certificates.

        `BUILD_MANAGER.EXECUTORS.BUILDER_NAMESPACE`
        :   Specifies the name of your *virtual builds* namespace. This example used `virtual-builders`.

        `BUILD_MANAGER.EXECUTORS.K8S_API_SERVER`
        :   Specifies the value obtained by running `$ oc cluster-info`.

        `BUILD_MANAGER.EXECUTORS.K8S_API_TLS_CA`
        :   Specifies that you must manually create and add your custom CA cert, for example, `K8S_API_TLS_CA: /conf/stack/extra_ca_certs/build-cluster.crt`.

        `BUILD_MANAGER.EXECUTORS.CONTAINER_MEMORY_LIMITS`
        :   Specifies the memory limit. Defaults to `5120Mi` if left unspecified.

        `BUILD_MANAGER.EXECUTORS.CONTAINER_CPU_LIMITS`
        :   Specifies that for *virtual builds*, you must ensure that there are enough resources in your cluster. Defaults to `1000m` if left unspecified.

        `BUILD_MANAGER.EXECUTORS.CONTAINER_MEMORY_REQUEST`
        :   Specifies the memory request. Defaults to `3968Mi` if left unspecified.

        `BUILD_MANAGER.EXECUTORS.CONTAINER_CPU_REQUEST`
        :   Specifies the CPU request. Defaults to `500m` if left unspecified.

        `BUILD_MANAGER.EXECUTORS.SERVICE_ACCOUNT_TOKEN`
        :   Specifies the token obtained when running `$ oc create sa`.

        ```yaml title="Example _virtual builds_ configuration"
        FEATURE_USER_INITIALIZE: true
        BROWSER_API_CALLS_XHR_ONLY: false
        SUPER_USERS:
        - quayadmin
        FEATURE_USER_CREATION: false
        FEATURE_QUOTA_MANAGEMENT: true
        FEATURE_BUILD_SUPPORT: True
        BUILDMAN_HOSTNAME: example-registry-quay-builder-quay-enterprise.apps.docs.quayteam.org:443
        BUILD_MANAGER:
          - ephemeral
          - ALLOWED_WORKER_COUNT: 1
            ORCHESTRATOR_PREFIX: buildman/production/
            JOB_REGISTRATION_TIMEOUT: 3600
            ORCHESTRATOR:
              REDIS_HOST: example-registry-quay-redis
              REDIS_PASSWORD: ""
              REDIS_SSL: false
              REDIS_SKIP_KEYSPACE_EVENT_SETUP: false
            EXECUTORS:
              - EXECUTOR: kubernetesPodman
                NAME: openshift
                BUILDER_NAMESPACE: virtual-builders
                SETUP_TIME: 180
                MINIMUM_RETRY_THRESHOLD: 0
                BUILDER_CONTAINER_IMAGE: quay.io/projectquay/quay-builder:{producty}
                # Kubernetes resource options
                K8S_API_SERVER: api.docs.quayteam.org:6443
                K8S_API_TLS_CA: /conf/stack/extra_ca_certs/build-cluster.crt
                VOLUME_SIZE: 8G
                KUBERNETES_DISTRIBUTION: openshift
                CONTAINER_MEMORY_LIMITS: 1G
                CONTAINER_CPU_LIMITS: 300m
                CONTAINER_MEMORY_REQUEST: 1G
                CONTAINER_CPU_REQUEST: 300m
                NODE_SELECTOR_LABEL_KEY: ""
                NODE_SELECTOR_LABEL_VALUE: ""
                SERVICE_ACCOUNT_NAME: quay-builder
                SERVICE_ACCOUNT_TOKEN: "<sample_account_token>"
                HTTP_PROXY: <http://10.0.0.1:80>
                HTTPS_PROXY: <http://10.0.0.1:80>
                NO_PROXY: <hostname.example.com>
        ```

    6. Click **Save** on the **Edit Secret** page.

10. Restart your Project Quay on OpenShift Container Platform registry with the new configuration.

#### Modify your AWS S3 storage bucket { #red-hat-quay-s3-bucket-modify }

To enable builds with AWS S3 storage in Project Quay, you can configure cross-origin resource sharing (CORS) settings in your S3 bucket. This allows build workers to access and store build artifacts in your S3 bucket.

**Procedure**

1. Log in to your AWS console at [s3.console.aws.com](https://s3.console.aws.amazon.com).

2. In the search bar, search for `S3` and then click **S3**.

3. Click the name of your bucket, for example, `myawsbucket`.

4. Click the **Permissions** tab.

5. Under **Cross-origin resource sharing (CORS)**, include the following parameters:

    ```yaml
      [
          {
              "AllowedHeaders": [
                  "Authorization"
              ],
              "AllowedMethods": [
                  "GET"
              ],
              "AllowedOrigins": [
                  "*"
              ],
              "ExposeHeaders": [],
              "MaxAgeSeconds": 3000
          },
          {
              "AllowedHeaders": [
                  "Content-Type",
                  "x-amz-acl",
                  "origin"
              ],
              "AllowedMethods": [
                  "PUT"
              ],
              "AllowedOrigins": [
                  "*"
              ],
              "ExposeHeaders": [],
              "MaxAgeSeconds": 3000
          }
      ]
    ```

#### Modify your Google Cloud Platform object bucket { #red-hat-quay-gcp-bucket-modify }

To enable virtual builds with Google Cloud Platform storage in Project Quay, you can configure cross-origin resource sharing (CORS) settings in your GCP bucket. This allows build workers to upload Dockerfiles and access build artifacts.

!!! note

    Currently, modifying your Google Cloud Platform object bucket is not supported on IBM Power and IBM Z.

**Procedure**

1. Use the following reference to create a JSON file for your specific CORS needs. For example:

    ```terminal
    $ cat gcp_cors.json
    ```

    ```json title="Example output"
    [
        {
          "origin": ["*"],
          "method": ["GET"],
          "responseHeader": ["Authorization"],
          "maxAgeSeconds": 3600
        },
        {
          "origin": ["*"],
          "method": ["PUT"],
          "responseHeader": [              
                  "Content-Type",
                  "x-goog-acl",
                  "origin"],
          "maxAgeSeconds": 3600
        }
    ]
    ```

2. Enter the following command to update your GCP storage bucket:

    ```terminal
    $ gcloud storage buckets update gs://<bucket_name> --cors-file=./gcp_cors.json
    ```

    ```terminal title="Example output"
    Updating                                                                                                  
      Completed 1    
    ```

3. You can display the updated CORS configuration of your GCP bucket by running the following command:

    ```terminal
    $ gcloud storage buckets describe gs://<bucket_name>  --format="default(cors)"
    ```

    ```yaml title="Example output"
    cors:
    - maxAgeSeconds: 3600
      method:
      - GET
      origin:
      - '*'
      responseHeader:
      - Authorization
    - maxAgeSeconds: 3600
      method:
      - PUT
      origin:
      - '*'
      responseHeader:
      - Content-Type
      - x-goog-acl
      - origin
    ```

## Start a new build { #starting-a-build }

Starting a build creates a container image from a Dockerfile in Project Quay. You can start builds manually by uploading a Dockerfile or automatically by using build triggers.

**Prerequisites**

- You have navigated to the **Builds** page of your repository.

**Procedure**

1. On the **Builds** page, click **Start New Build**.

2. When prompted, click **Upload Dockerfile** to upload a Dockerfile or an archive that contains a Dockerfile at the root directory.

3. Click **Start Build**.

    !!! note

        - Currently, users cannot specify the Docker build context when manually starting a build.
        - Currently, BitBucket is unsupported on the Project Quay v2 UI.

4. You are redirected to the *build*, which can be viewed in real-time. Wait for the Dockerfile *build* to be completed and pushed.

5. Optional. you can click **Download Logs** to download the logs, or **Copy Logs** to copy the logs.

6. Click the back button to return to the **Repository Builds** page, where you can view the *build history*.

    ![Build history v2 UI](../images/build-history.png)

7. You can check the status of your *build* by clicking the commit in the **Build History** page, or by running the following command:

    ```
    $ oc get pods -n virtual-builders
    ```

    ```text title="Example output"
    NAME                                               READY   STATUS    RESTARTS   AGE
    f192fe4a-c802-4275-bcce-d2031e635126-9l2b5-25lg2   1/1     Running   0          7s
    ```

8. After the *build* has completed, the `oc get pods -n virtual-builders` command returns no resources:

    ```terminal
    $ oc get pods -n virtual-builders
    ```

    ```text title="Example output"
    No resources found in virtual-builders namespace.
    ```

## Build triggers { #build-trigger-overview }

Build triggers in Project Quay start container image builds automatically when you push changes to a connected Git repository. You can use GitHub, GitLab, or custom Git triggers to integrate source control events into your build workflow.

### Create a build trigger { #creating-a-build-trigger }

To automate container image builds from your Git repositories, you can create a custom Git build trigger in Project Quay. Build triggers automatically build and push images when you push code to your Git repository.

- Quay cannot automatically detect the proper Robot Account to use with the trigger. This must be done manually during the creation process.

The following steps can be replicated to create a *build trigger* using Github, Gitlab, or Bitbucket, however, you must configure the credentials for these services in your `config.yaml` file.

!!! note

    - If you want to use Github to create a *build trigger*, you must configure Github to be used with Project Quay by creating an OAuth application. For more information, see "Creating an OAuth application Github".

**Prerequisites**

- For Project Quay on OpenShift Container Platform deployments, you have configured your OpenShift Container Platform environment for either bare metal builds or virtual builds.

**Procedure**

1. Log in to your Project Quay registry.

2. In the navigation pane, click **Repositories**.

3. Click **Create Repository**.

4. Click the **Builds** tab.

5. On the **Builds** page, click **Create Build Trigger**.

6. Select the desired platform, for example, **Github**, **Bitbucket**, **Gitlab**, or use a custom Git repository. For this example, click **Custom Git Repository Push**.

7. Enter a custom Git repository name, for example, `\git@github.com:<username>/<repo>.git`. Then, click **Next**.

8. When prompted, configure the tagging options by selecting one of, or both of, the following options:

    - **Tag manifest with the branch or tag name**. When selecting this option, the built manifest the name of the branch or tag for the git commit are tagged.

    - **Add `latest` tag if on default branch**. When selecting this option, the built manifest with latest if the build occurred on the default branch for the repository are tagged.

        Optionally, you can add a custom tagging template. There are multiple tag templates that you can enter here, including using short SHA IDs, timestamps, author names, committer, and branch names from the commit as tags. For more information, see "Tag naming for build triggers".

        After you have configured tagging, click **Next**.

9. When prompted, select the location of the Dockerfile to be built when the trigger is invoked. If the Dockerfile is located at the root of the git repository and named Dockerfile, enter **/Dockerfile** as the Dockerfile path. Then, click **Next**.

10. When prompted, select the context for the Docker build. If the Dockerfile is located at the root of the Git repository, enter `/` as the build context directory. Then, click **Next**.

11. Optional. Choose an optional robot account. This allows you to pull a private base image during the build process. If you know that a private base image is not used, you can skip this step.

12. Click **Next**. Check for any verification warnings. If necessary, fix the issues before clicking **Finish**.

13. You are alerted that the trigger has been successfully activated. Note that using this trigger requires the following actions:

    - You must give the following public key read access to the git repository.

    - You must set your repository to `POST` to the following URL to trigger a build.

        Save the SSH Public Key, then click **Return to &lt;organization_name>/&lt;repository_name>**. You are redirected to the **Builds** page of your repository.

14. On the **Builds** page, you now have a *build trigger*. For example:

    ![Example Build trigger](../images/build-trigger-example.png)

    After you have created a custom Git trigger, additional steps are required. Continue on to "Setting up a custom Git trigger".

    If you are setting up a *build trigger* for Github, Gitlab, or Bitbucket, continue on to "Manually triggering a build".

#### Setting up a custom Git trigger { #setting-up-custom-git-trigger }

To complete the setup of your custom Git build trigger in Project Quay, you must provide read access to the SSH public key and configure a webhook endpoint. These steps enable your Git repository to automatically trigger builds when you push code.

These steps are only required if you are using a *custom Git trigger*.

##### Obtain build trigger credentials { #obtaining-build-trigger-credentials }

To configure your custom Git trigger, you can obtain the SSH public key and webhook endpoint URL from the Project Quay user interface. These credentials are available on the **Builds** page of your repository.

**Prerequisites**

- You have created a *custom Git trigger*.

**Procedure**

1. On the **Builds** page of your repository, click the menu kebab for your *custom Git trigger*.

2. Click **View Credentials**.

3. Save the SSH Public Key and Webhook Endpoint URL.

    The key and the URL are available by selecting **View Credentials** from the **Settings**, or *gear* icon.

##### SSH public key access { #ssh-public-key-access }

SSH public key access in Project Quay enables builder instances to clone Git repositories for custom build triggers. Install the SSH public key that Project Quay generates in your Git server configuration, either by adding it to the authorized_keys file or using Deploy Keys.

Depending on the Git server configuration, you can install the SSH public key that Project Quay generates for a custom Git trigger in several ways.

For example, the Getting Git on a Server documentation describes how to configure a Git server on a Linux-based machine with a focus on managing repositories and access control through SSH. In this procedure, a small server adds the keys to the `$HOME/.ssh/authorize_keys` folder, which provides access for *builders* to clone the repository.

For any Git repository management software that is not officially supported, the software usually provides a field to input the key, often labeled as **Deploy Keys**.

**Additional resources**

- [Getting Git on a Server](https://git-scm.com/book/en/v2/Git-on-the-Server-Getting-Git-on-a-Server)

##### Webhook reference { #webhook }

The webhook reference provides the JSON payload format required to trigger builds in Project Quay. You must `POST` a `JSON` payload with `commit`, `ref`, and `default_branch` fields to the webhook URL to automatically start a build.

!!! note

    This request requires a `Content-Type` header containing `application/json` in order to be valid.

```json title="Example webhook"
{
  "commit": "1c002dd",                                   // required
  "ref": "refs/heads/master",                            // required
  "default_branch": "master",                            // required
  "commit_info": {                                       // optional
    "url": "gitsoftware.com/repository/commits/1234567", // required
    "message": "initial commit",                         // required
    "date": "timestamp",                                 // required
    "author": {                                          // optional
      "username": "user",                                // required
      "avatar_url": "gravatar.com/user.png",             // required
      "url": "gitsoftware.com/users/user"                // required
    },
    "committer": {                                       // optional
      "username": "user",                                // required
      "avatar_url": "gravatar.com/user.png",             // required
      "url": "gitsoftware.com/users/user"                // required
    }
  }
}
```

This can typically be accomplished with a [`post-receive` Git hook](https://git-scm.com/docs/githooks#post-receive), however it does depend on your server setup.

#### Tag naming for build triggers { #understanding-tag-naming-build-triggers }

Tag naming for build triggers in Project Quay lets you create custom tags using templates that include commit information such as SHA, branch name, author, and date. 

You can use these templates to automatically tag your built images with meaningful identifiers based on the Git commit that triggered the build.

One option is to include any string of characters assigned as a tag for each built image. Alternatively, you can use the following tag templates on the **Configure Tagging** section of the build trigger to tag images with information from each commit:

![Configure Tagging](../images/custom-tagging.png)

- **${commit}**: Full SHA of the issued commit
- **${parsed_ref.branch}**: Branch information (if available)
- **${parsed_ref.tag}**: Tag information (if available)
- **${parsed_ref.remote}**: The remote name
- **${commit_info.date}**: Date when the commit was issued
- **${commit_info.author.username}**: Username of the author of the commit
- **${commit_info.short_sha}**: First 7 characters of the commit SHA
- **${committer.properties.username}**: Username of the committer

This list is not complete, but does contain the most useful options for tagging purposes. You can find the complete tag template schema in the Project Quay source repository.

**Additional resources**

- [Tag template schema in the Project Quay source repository](https://github.com/quay/quay/blob/abfde5b9d2cf7d7145e68a00c9274011b4fe0661/buildtrigger/basehandler.py#L96-L195)
- [Set up custom tag templates in build triggers for Project Quay and Quay.io](https://access.redhat.com/solutions/7033393)

#### Skipping a source control-triggered build { #skipping-source-control-triggered-build }

You can skip source control-triggered builds in Project Quay by adding `[skip build]` or `[build skip]` to your commit message. This prevents the build system from automatically building images for commits that do not require new builds.

### Manually trigger a build { #manually-triggering-a-build-trigger }

Manual build triggering in Project Quay lets you start builds on demand without waiting for automatic triggers from source control. You can manually trigger builds from the Builds page by selecting a build trigger and specifying a commit ID.

**Procedure**

1. On the **Builds** page, **Start new build**.

2. When prompted, select **Invoke Build Trigger**.

3. Click **Run Trigger Now** to manually start the process.

4. Enter a commit ID from which to initiate the build, for example, `1c002dd`.

    After the build starts, you can see the *build ID* on the **Repository Builds** page.

5. You can check the status of your *build* by clicking the commit in the **Build History** page, or by running the following command:

    ```terminal
    $ oc get pods -n virtual-builders
    ```

    ```text title="Example output"
    NAME                                               READY   STATUS    RESTARTS   AGE
    f192fe4a-c802-4275-bcce-d2031e635126-9l2b5-25lg2   1/1     Running   0          7s
    ```

6. After the *build* has completed, the `oc get pods -n virtual-builders` command returns no resources:

    ```terminal
    $ oc get pods -n virtual-builders
    ```

    ```text title="Example output"
    No resources found in virtual-builders namespace.
    ```

## Create an OAuth application in GitHub { #github-app }

To enable GitHub integration for automated builds in Project Quay, you can create an OAuth application in GitHub. This allows Project Quay to access GitHub repositories and trigger container image builds when commits or pull requests are made.

**Procedure**

1. Log into [GitHub Enterprise](https://github.com/enterprise).

2. In the navigation pane, select your username → **Your organizations**.

3. In the navigation pane, select **Applications** → **Developer Settings**.

4. In the navigation pane, click **OAuth Apps** → **New OAuth App**. You are navigated to the following page:

    ![Register a new OAuth application](../images/register-app.png)

5. Enter a name for the application in the **Application name** textbox.

6. In the **Homepage URL** textbox, enter your Project Quay URL.

    !!! note

        If you are using public GitHub, the Homepage URL entered must be accessible by your users. It can still be an internal URL.

7. In the **Authorization callback URL**, enter **https://&lt;RED_HAT_QUAY_URL>/oauth2/github/callback**.

8. Click **Register application** to save your settings.

9. When the new application’s summary is shown, record the Client ID and the Client Secret shown for the new application.

## Troubleshooting Builds { #troubleshooting-builds }

Builder instances in Project Quay are ephemeral and shut down automatically after builds complete or fail. To troubleshoot build issues, you must capture logs while the builds are running.

### Debug configuration flag { #debug-configuration-flag }

The DEBUG configuration flag in Project Quay prevents builder instances from shutting down automatically after builds complete or fail. Set this flag to True to debug builder node issues.

```yaml
  EXECUTORS:
    - EXECUTOR: ec2
      DEBUG: true
      ...
    - EXECUTOR: kubernetes
      DEBUG: true
      ...
```

When set to `True`, the debug feature prevents the *build nodes* from shutting down after the `quay-builder` service is done or fails. It also prevents the *build manager* from cleaning up the instances by terminating EC2 instances or deleting Kubernetes jobs. This allows debugging *builder node* issues.

Debugging should not be set in a production cycle. The lifetime service still exists; for example, the instance still shuts down after approximately two hours. When this happens, EC2 instances are terminated and Kubernetes jobs are completed.

Enabling debug also affects the `ALLOWED_WORKER_COUNT` because the unterminated instances and jobs still count toward the total number of running workers. As a result, the existing *builder workers* must be manually deleted if `ALLOWED_WORKER_COUNT` is reached to be able to schedule new *builds*.

### Troubleshoot Amazon EC2 { #troubleshooting-amazon-ec2-builds }

To troubleshoot Amazon EC2 builds in Project Quay, you can identify the builder instance in the EC2 console and access it via SSH. Check the quay-builder service logs to diagnose build issues.

**Procedure**

1. Start a Build in Project Quay.

2. In the EC2 console, identify the Build instance. Build instances are named `Quay Ephemeral Builder` and have the tag {`<Build_UUID>: <uuid>`}

3. Using the SSH key set by the `EC2_KEY_NAME` configuration field, log in to the Builder instance by running the following command:

    ```terminal
    $ ssh -i /path/to/ssh/key/in/ec2/or/config/id_rsa core@<instance_ip>
    ```

4. Obtain the `quay-builder` service logs by entering the following commands:

    ```terminal
    $ systemctl status quay-builder
    ```

    ```terminal
    $ journalctl -f -u quay-builder
    ```

### Troubleshoot OpenShift Container Platform and Kubernetes Builds { #troubleshooting-openshift-kubernetes-builds }

To troubleshoot OpenShift Container Platform and Kubernetes builds in Project Quay, you can create a port forwarding tunnel to the builder pod and access it via SSH. Check the quay-builder service logs to diagnose build issues.

**Procedure**

1. Create a port forwarding tunnel between your local machine and a pod running with either an OpenShift Container Platform cluster or a Kubernetes cluster by entering the following command:

    ```terminal
    $ oc port-forward <builder_pod> 9999:2222
    ```

2. Establish an SSH connection to the remote host using a specified SSH key and port, for example:

    ```terminal
    $ ssh -i /path/to/ssh/key/set/in/ssh_authorized_keys -p 9999 core@localhost
    ```

3. Obtain the `quay-builder` service logs by entering the following commands:

    ```terminal
    $ systemctl status quay-builder
    ```

    ```terminal
    $ journalctl -f -u quay-builder
    ```
