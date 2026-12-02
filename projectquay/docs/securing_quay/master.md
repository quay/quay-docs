---
title: Securing Project Quay
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Securing Project Quay { #securing-quay }

Project Quay offers administrators the ability to secure communication and trusted access to their repositories through the use of Transport Layer Security (TLS), certificate management, and encryption techniques. Properly configuring SSL/TLS and implementing custom certificates can help safeguard data, secure external connections, and maintain trust between Project Quay and the integrated services of your choosing. 

The following topics are covered:

- Configuring custom SSL/TLS certificates for standalone Project Quay deployments
- Configuring custom SSL/TLS certificates for Project Quay on OpenShift Container Platform
- Inheriting the OpenShift Container Platform cluster TLS security profile for Project Quay on OpenShift Container Platform
- Referencing an external TLS Secret for automated certificate rotation on Project Quay on OpenShift Container Platform
- Enabling TLS encryption for Operator-managed PostgreSQL on Project Quay on OpenShift Container Platform
- Adding additional Certificate Authorities to the Project Quay container
- Adding additional Certificate Authorities to Project Quay on OpenShift Container Platform

## Configuring SSL and TLS for Project Quay { #ssl-tls-quay-overview }

Transport Layer Security (TLS) is a cryptographic protocol that secures network communication between clients and the Project Quay server. You can configure Project Quay with certificates from a trusted Certificate Authority or with self-signed certificates for internal use.

### Create a Certificate Authority { #creating-a-certificate-authority }

To secure your Project Quay deployment with self-signed certificates, you can create a root certificate authority and generate a server certificate for your registry hostname. You can use OpenSSL to create the CA key, signing request, and certificate files.

**Procedure**

1. Generate the root CA key by entering the following command:

    ```terminal
    $ openssl genrsa -out rootCA.key 2048
    ```

2. Generate the root CA certificate by entering the following command:

    ```terminal
    $ openssl req -x509 -new -nodes -key rootCA.key -sha256 -days 1024 -out rootCA.pem
    ```

3. Enter the information to incorporate into your certificate request, including the server hostname, for example:

    ```terminal
    Country Name (2 letter code) [XX]:IE
    State or Province Name (full name) []:GALWAY
    Locality Name (eg, city) [Default City]:GALWAY
    Organization Name (eg, company) [Default Company Ltd]:QUAY
    Organizational Unit Name (eg, section) []:DOCS
    Common Name (eg, your name or your server's hostname) []:quay-server.example.com
    ```

4. Generate the server key by entering the following command:

    ```terminal
    $ openssl genrsa -out ssl.key 2048
    ```

5. Generate a signing request by entering the following command:

    ```terminal
    $ openssl req -new -key ssl.key -out ssl.csr
    ```

6. Enter the information to incorporate into your certificate request, including the server hostname, for example:

    ```terminal
    Country Name (2 letter code) [XX]:IE
    State or Province Name (full name) []:GALWAY
    Locality Name (eg, city) [Default City]:GALWAY
    Organization Name (eg, company) [Default Company Ltd]:QUAY
    Organizational Unit Name (eg, section) []:DOCS
    Common Name (eg, your name or your server's hostname) []:quay-server.example.com
    Email Address []:
    ```

7. Create a configuration file `openssl.cnf`, specifying the server hostname, for example:

    ```terminal title="Example openssl.cnf file"
    [req]
    req_extensions = v3_req
    distinguished_name = req_distinguished_name
    [req_distinguished_name]
    [ v3_req ]
    basicConstraints = CA:FALSE
    keyUsage = nonRepudiation, digitalSignature, keyEncipherment
    subjectAltName = @alt_names
    [alt_names]
    DNS.1 = <quay-server.example.com>
    IP.1 = 192.168.1.112
    ```

8. Use the configuration file to generate the certificate `ssl.cert`:

    ```terminal
    $ openssl x509 -req -in ssl.csr -CA rootCA.pem -CAkey rootCA.key -CAcreateserial -out ssl.cert -days 356 -extensions v3_req -extfile openssl.cnf
    ```

9. Confirm your created certificates and files by entering the following command:

    ```terminal
    $ ls /path/to/certificates
    ```

    ```terminal title="Example output"
    rootCA.key ssl-bundle.cert ssl.key custom-ssl-config-bundle-secret.yaml rootCA.pem ssl.cert
    openssl.cnf rootCA.srl  ssl.csr
    ```

### Configuring SSL/TLS for standalone Project Quay deployments { #configuring-ssl-tls }

For standalone Project Quay deployments, you configure SSL/TLS certificates by using the CLI and updating `config.yaml` manually. Child procedures in this section cover certificate creation, configuration, testing, and trust setup.

#### Configure custom SSL/TLS certificates by using the command line interface { #configuring-ssl-using-cli }

To enable custom SSL/TLS certificates on your Project Quay deployment, you can copy certificate files to your configuration directory and update the `config.yaml` file to use HTTPS. You can then restart the registry container to apply the SSL/TLS configuration.

**Prerequisites**

- You have created a certificate authority and signed the certificate.

**Procedure**

1. Copy the certificate file and primary key file to your configuration directory, ensuring they are named `ssl.cert` and `ssl.key` respectively:

    ```terminal
    cp ~/ssl.cert ~/ssl.key /path/to/configuration_directory
    ```

2. Navigate to the configuration directory by entering the following command:

    ```terminal
    $ cd /path/to/configuration_directory
    ```

3. Edit the `config.yaml` file and specify that you want Project Quay to handle SSL/TLS:

    ```yaml title="Example config.yaml file"
    # ...
    SERVER_HOSTNAME: <quay-server.example.com>
    ...
    PREFERRED_URL_SCHEME: https
    # ...
    ```

4. Optional: Append the contents of the `rootCA.pem` file to the end of the `ssl.cert` file by entering the following command:

    ```terminal
    $ cat rootCA.pem >> ssl.cert
    ```

5. Stop the `Quay` container by entering the following command:

    ```terminal
    $ sudo podman stop <quay_container_name>
    ```

6. Restart the registry by entering the following command:

    ```attributes"

    $ sudo podman run -d --rm -p 80:8080 -p 443:8443 \
      --name=quay \
      -v $QUAY/config:/conf/stack:Z \
      -v $QUAY/storage:/datastorage:Z \
      quay.io/projectquay/quay:v5.0.0
    ```

#### Configure Podman to trust the Certificate Authority { #configuring-podman-trust-ca }

To configure Podman to trust your self-signed certificate authority for Project Quay, you can copy the root CA to the hostname-specific certificate directory under `/etc/containers/certs.d/` or `/etc/docker/certs.d/`. .Procedure

1. Copy the root CA file to one of `/etc/containers/certs.d/` or `/etc/docker/certs.d/`. Use the exact path determined by the server hostname, and name the file `ca.crt`:

    ```terminal
    $ sudo cp rootCA.pem /etc/containers/certs.d/quay-server.example.com/ca.crt
    ```

2. Verify that you no longer need to use the `--tls-verify=false` option when logging in to your Project Quay registry:

    ```terminal
    $ sudo podman login quay-server.example.com
    ```

    ```terminal title="Example output"
    Login Succeeded!
    ```

#### Configure the system to trust the certificate authority { #configuring-system-trust-ca }

To trust your self-signed certificate authority, you can add the root CA to the system-wide trust store and update certificate configuration. You can verify trust with the trust list command before browsing your Project Quay registry over HTTPS.

**Procedure**

1. Enter the following command to copy the `rootCA.pem` file to the consolidated system-wide trust store:

    ```terminal
    $ sudo cp rootCA.pem /etc/pki/ca-trust/source/anchors/
    ```

2. Enter the following command to update the system-wide trust store configuration:

    ```terminal
    $ sudo update-ca-trust extract
    ```

3. Optional. You can use the `trust list` command to ensure that the `Quay` server has been configured:

    ```terminal
    $ trust list | grep quay
        label: quay-server.example.com
    ```

    Now, when you browse to the registry at `https://quay-server.example.com`, the lock icon shows that the connection is secure:

    ![Connection not secure](../images/ssl-connection-secure.png)

4. To remove the `rootCA.pem` file from system-wide trust, delete the file and update the configuration:

    ```terminal
    $ sudo rm /etc/pki/ca-trust/source/anchors/rootCA.pem
    ```

    ```terminal
    $ sudo update-ca-trust extract
    ```

    ```terminal
    $ trust list | grep quay
    ```

**Additional resources**

- [Using shared system certificates](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/9/html-single/securing_networks/index#using-shared-system-certificates_securing-networks)

### Configuring custom SSL/TLS certificates for Project Quay on OpenShift Container Platform { #operator-custom-ssl-certs-config-bundle }

When you deploy Project Quay on OpenShift Container Platform, the Operator can use OpenShift Container Platform Certificate Authority certificates or custom SSL/TLS certificates in the config bundle. 

Configuring custom certificates can be done before or after initial deployment by updating the `configBundleSecret` and setting the `tls` component to `unmanaged` (`managed: false`). By default, when Project Quay is deployed on OpenShift Container Platform, the `tls` component of the `QuayRegistry` custom resource definition (CRD) is set to `managed` (`managed: true`). As a result, OpenShift Container Platform’s Certificate Authority is used to create HTTPS endpoints and to rotate SSL/TLS certificates.

You can configure custom SSL/TLS certificates before or after the initial deployment of Project Quay on OpenShift Container Platform. This process involves creating or updating the `configBundleSecret` resource within the `QuayRegistry` YAML file to integrate your custom certificates and setting the `tls` component to `unmanaged`.

!!! warning

    When configuring custom SSL/TLS certificates for Project Quay, administrators are responsible for certificate rotation.

The following procedures enable you to apply custom SSL/TLS certificates to ensure secure communication and meet specific security requirements for your Project Quay on OpenShift Container Platform deployment. These steps assumed you have already created a Certificate Authority (CA) bundle or an `ssl.key`, and an `ssl.cert`. The procedure then shows you how to integrate those files into your Project Quay on OpenShift Container Platform deployment, which ensures that your registry operates with the specified security settings and conforms to your organization’s SSL/TLS policies.

!!! note

    - The following procedure is used for securing Project Quay with an HTTPS certificate. Note that this differs from managing Certificate Authority Trust Bundles. CA Trust Bundles are used by system processes within the `Quay` container to verify certificates against trusted CAs, and ensure that services like LDAP, storage backend, and OIDC connections are trusted.
    - If you are adding the certificates to an existing deployment, you must include the existing `config.yaml` file in the new config bundle secret, even if you are not making any configuration changes.

**Additional resources**

- [Referencing an external TLS Secret for Project Quay on OpenShift Container Platform](#operator-external-tls-secret-reference)

### OpenShift Container Platform cluster TLS security profile inheritance { #operator-ocp-tls-security-profile }

To align Project Quay with the OpenShift Container Platform TLS security policy, the Project Quay Operator can apply the cluster-wide `tlsSecurityProfile` to the registry and mirror workers.

The Operator reads the `tlsSecurityProfile` from the OpenShift Container Platform `APIServer` cluster resource and applies the corresponding `SSL_PROTOCOLS` and `SSL_CIPHERS` settings without requiring manual configuration.

#### How TLS profile inheritance works { #how-tls-profile-inheritance-works }

The Operator reads `spec.tlsSecurityProfile` from the `APIServer` cluster resource and translates the profile into Project Quay `SSL_PROTOCOLS` and `SSL_CIPHERS` values in the generated `config.yaml`. Supported profile types are `Old`, `Intermediate`, `Modern`, and `Custom`. If the cluster has no profile set, the Operator defaults to the `Intermediate` profile (TLS 1.2 and TLS 1.3).

To fully override cluster-profile inheritance, set both `SSL_PROTOCOLS` and `SSL_CIPHERS` in the `configBundleSecret`. Setting either field disables inheritance for both fields. On Kubernetes clusters without the `config.openshift.io` API, the Operator does not inject TLS settings and Project Quay uses its built-in defaults.

#### Managed TLS and unmanaged TLS { #managed-unmanaged-tls-profile-inheritance }

How the cluster TLS security profile applies depends on whether the Operator or Project Quay terminates TLS:

- When the `tls` component is set to `managed`, the OpenShift Container Platform Route enforces the cluster TLS profile. No additional TLS protocol or cipher configuration is required in the config bundle.
- When the `tls` component is set to `unmanaged`, Project Quay terminates TLS directly. When neither `SSL_PROTOCOLS` nor `SSL_CIPHERS` is set in the config bundle, Project Quay inherits the cluster TLS security profile.

**Additional resources**

- [Configuring custom SSL/TLS certificates for Project Quay on OpenShift Container Platform](#operator-custom-ssl-certs-config-bundle)

### Preserve TLS settings before upgrading Project Quay on OpenShift Container Platform { #preserving-tls-settings-operator-upgrade_quay-security }

The Project Quay Operator can inherit the cluster-wide TLS security profile. Before upgrading, review your cluster profile and set `SSL_PROTOCOLS` and `SSL_CIPHERS` if you need to preserve your current TLS behavior.

The Operator inherits the cluster-wide TLS security profile from the OpenShift `APIServer` configuration when neither `SSL_PROTOCOLS` nor `SSL_CIPHERS` is set in the `configBundleSecret` resource.

When the `tls` component is set to `managed`, the OpenShift Route already enforces the cluster TLS profile, and no action is required.

When the `tls` component is set to `unmanaged`, Project Quay terminates TLS directly and inherits the cluster profile after the upgrade unless you override it in the config bundle. If you have already set both `SSL_PROTOCOLS` and `SSL_CIPHERS`, no additional TLS configuration is required before upgrading. Setting only one field disables cluster-profile inheritance for both fields.

**Prerequisites**

- You have cluster administrator access to review the OpenShift Container Platform `APIServer` configuration.
- You can edit the `configBundleSecret` referenced by your `QuayRegistry` custom resource (CR).

**Procedure**

1. Review the cluster TLS security profile:

    ```terminal
    $ oc get apiserver cluster -o jsonpath='{.spec.tlsSecurityProfile}{"\n"}'
    ```

2. If you must preserve your current TLS settings, add `SSL_PROTOCOLS` and `SSL_CIPHERS` to the `config.yaml` file in your `configBundleSecret` before upgrading. For example:

    ```yaml
    # ...
    SSL_PROTOCOLS:
      - TLSv1.2
      - TLSv1.3
    SSL_CIPHERS:
      - ECDHE-RSA-AES128-GCM-SHA256
      - ECDHE-ECDSA-AES128-GCM-SHA256
      - ECDHE-RSA-AES256-GCM-SHA384
      - ECDHE-ECDSA-AES256-GCM-SHA384
      # Add other required ciphers
    # ...
    ```

    !!! note

        Include every cipher suite your clients require. To fully override cluster-profile inheritance, set both `SSL_PROTOCOLS` and `SSL_CIPHERS`. Setting either field disables inheritance for both fields.

3. Update the `configBundleSecret` with the modified `config.yaml` file. You can edit the secret in the OpenShift Container Platform web console or recreate it from a local file. For example:

    ```terminal
    $ oc create secret generic <config_bundle_secret_name> \
      --from-file config.yaml=./config.yaml \
      --dry-run=client -o yaml | oc apply -f -
    ```

    For more information, see [Modify the configuration file by using the OpenShift Container Platform web console](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#modifying-configuration-file-ocp) and [Overriding the cluster TLS security profile](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#operator-ocp-tls-security-profile).

4. Proceed with the Project Quay Operator upgrade. If the cluster TLS profile is acceptable and neither `SSL_PROTOCOLS` nor `SSL_CIPHERS` is set, no additional TLS configuration is required.

**Additional resources**

- [SSL/TLS configuration fields](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/configure_red_hat_quay/index#config-fields-ssl)
- [OpenShift Container Platform cluster TLS security profile inheritance](https://docs.redhat.com/en/documentation/red_hat_quay/3/html-single/release_notes/index#ocp-tls-security-profile-inheritance)

#### Create a custom SSL/TLS configBundleSecret resource { #creating-custom-ssl-certs-config-bundle }

To upload custom SSL/TLS certificates to Project Quay on OpenShift Container Platform, you can create a `configBundleSecret` resource that includes your `ssl.cert` and `ssl.key files` and reference it from the `QuayRegistry` custom resource.

**Prerequisites**

- You have base64 decoded the original config bundle into a `config.yaml` file. For more information, see [Modify Red Hat Quay configuration on OpenShift Container Platform](../config_quay/master.md#modifying-quayregistry-cr-after-deployment).
- You have generated custom SSL certificates and keys.

**Procedure**

1. Create a new YAML file, for example, `custom-ssl-config-bundle-secret.yaml`:

    ```terminal
    $ touch custom-ssl-config-bundle-secret.yaml
    ```

2. Create the `custom-ssl-config-bundle-secret` resource.

    1. Create the resource by entering the following command:

        ```terminal
        $ oc -n <namespace> create secret generic custom-ssl-config-bundle-secret \
          --from-file=config.yaml=</path/to/config.yaml> \
          --from-file=ssl.cert=</path/to/ssl.cert> \
          --from-file=extra_ca_cert_<name-of-certificate>.crt=ca-certificate-bundle.crt \
          --from-file=ssl.key=</path/to/ssl.key> \
          --dry-run=client -o yaml > custom-ssl-config-bundle-secret.yaml
        ```

        where:

        `--from-file=config.yaml=</path/to/config.yaml>`
        :   Specifies your base64 decoded `config.yaml` file.

        `--from-file=ssl.cert=</path/to/ssl.cert>`
        :   Specifies your `ssl.cert` file.

        `--from-file=extra_ca_cert_<name-of-certificate>.crt=ca-certificate-bundle.crt`
        :   Specifies an additional CA PEM using a Secret key that starts with `extra_ca_cert_` (for example, `--from-file=extra_ca_cert_<name-of-certificate>.crt=ca-certificate-bundle.crt`). The Project Quay Operator writes these files under `conf/stack/extra_ca_certs/` in the deployed bundle. For LDAP, OIDC, or other integrations that need custom CAs, supply the PEMs this way and use `conf/stack/extra_ca_certs/<file>` in `config.yaml` when a field such as `ssl_ca_path` requires an explicit path. This parameter is optional.

        `--from-file=ssl.key=</path/to/ssl.key>`
        :   Specifies your `ssl.key` file.

3. Optional. You can check the content of the `custom-ssl-config-bundle-secret.yaml` file by entering the following command:

    ```terminal
    $ cat custom-ssl-config-bundle-secret.yaml
    ```

    ```terminal title="Example output"
    apiVersion: v1
    data:
      config.yaml: QUxMT1dfUFVMTFNfV0lUSE9VVF9TVFJJQ1RfTE9HR0lORzogZmFsc2UKQVVUSEVOVElDQVRJT05fVFlQRTogRGF0YWJhc2UKREVGQVVMVF9UQUdfRVhQSVJBVElPTjogMncKRElTVFJJQlVURURfU1R...
      ssl.cert: LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUVYakNDQTBhZ0F3SUJBZ0lVTUFBRk1YVWlWVHNoMGxNTWI3U1l0eFV5eTJjd0RRWUpLb1pJaHZjTkFRRUwKQlFBd2dZZ3hDekFKQmdOVkJBWVR...
      extra_ca_cert_<name-of-certificate>:LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUVYakNDQTBhZ0F3SUJBZ0lVTUFBRk1YVWlWVHNoMGxNTWI3U1l0eFV5eTJjd0RRWUpLb1pJaHZjTkFRRUwKQlFBd2dZZ3hDe...
      ssl.key: LS0tLS1CRUdJTiBQUklWQVRFIEtFWS0tLS0tCk1JSUV2UUlCQURBTkJna3Foa2lHOXcwQkFRRUZBQVNDQktjd2dnU2pBZ0VBQW9JQkFRQ2c0VWxZOVV1SVJPY1oKcFhpZk9MVEdqaS9neUxQMlpiMXQ...
    kind: Secret
    metadata:
      creationTimestamp: null
      name: custom-ssl-config-bundle-secret
      namespace: <namespace>
    ```

4. Create the `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc create -n <namespace> -f custom-ssl-config-bundle-secret.yaml
    ```

    ```terminal title="Example output"
    secret/custom-ssl-config-bundle-secret created
    ```

5. Update the `QuayRegistry` YAML file to reference the `custom-ssl-config-bundle-secret` object by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"configBundleSecret":"custom-ssl-config-bundle-secret"}}'
    ```

    ```terminal title="Example output"
    quayregistry.quay.redhat.com/example-registry patched
    ```

6. Set the `tls` component of the `QuayRegistry` YAML to `False` by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"components":[{"kind":"tls","managed":false}]}}'
    ```

    ```terminal title="Example output"
    quayregistry.quay.redhat.com/example-registry patched
    ```

7. Ensure that your `QuayRegistry` YAML file has been updated to use the custom SSL `configBundleSecret` resource, and that your and `tls` resource is set to `False` by entering the following command:

    ```terminal
    $ oc get quayregistry <registry_name> -n <namespace> -o yaml
    ```

    ```terminal title="Example output"
    # ...
      configBundleSecret: custom-ssl-config-bundle-secret
    # ...
    spec:
      components:
      - kind: tls
        managed: false
    # ...
    ```

**Verification**

- Confirm a TLS connection to the server and port by entering the following command:

    ```terminal
    $  openssl s_client -connect <quay-server.example.com>:443
    ```

    ```terminal title="Example output"
    # ...
    SSL-Session:
        Protocol  : TLSv1.3
        Cipher    : TLS_AES_256_GCM_SHA384
        Session-ID: 0E995850DC3A8EB1A838E2FF06CE56DBA81BD8443E7FA05895FBD6FBDE9FE737
        Session-ID-ctx: 
        Resumption PSK: 1EA68F33C65A0F0FA2655BF9C1FE906152C6E3FEEE3AEB6B1B99BA7C41F06077989352C58E07CD2FBDC363FA8A542975
        PSK identity: None
        PSK identity hint: None
        SRP username: None
        TLS session ticket lifetime hint: 7200 (seconds)

    # ...
    ```

#### Reference an external TLS Secret for Project Quay on OpenShift Container Platform { #operator-external-tls-secret-reference }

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

##### Use cert-manager with an external TLS Secret { #example-certificate-manager }

You can install cert-manager on your cluster, issue a certificate into a `kubernetes.io/tls` Secret, and reference that Secret from the `tls` component of your `QuayRegistry` CR. When cert-manager renews the certificate, the Project Quay Operator detects the updated Secret and rolls out updated pods.

**Prerequisites**

- You have installed cert-manager on the cluster. For more information, see the [cert-manager documentation](https://cert-manager.io/docs/installation/).
- You have a `ClusterIssuer` or `Issuer` that can issue certificates for your registry hostname.
- You know the hostname clients use to reach the registry. After deployment, this hostname is often available in `status.registryEndpoint` on the `QuayRegistry` CR.

**Procedure**

1. Create a `ClusterIssuer` CR, for example a self-signed issuer for testing:

    ```yaml
    apiVersion: cert-manager.io/v1
    kind: ClusterIssuer
    metadata:
      name: selfsigned-issuer
    spec:
      selfSigned: {}
    ```

2. Create a `Certificate` CR that writes to the Secret referenced by your `QuayRegistry` `secretRef`. Set `dnsNames` to the registry route hostname, for example the host in `status.registryEndpoint`:

    ```yaml
    apiVersion: cert-manager.io/v1
    kind: Certificate
    metadata:
      name: quay-tls
      namespace: <namespace>
    spec:
      secretName: quay-tls
      duration: 2160h
      renewBefore: 360h
      issuerRef:
        name: selfsigned-issuer
        kind: ClusterIssuer
      dnsNames:
      - <quay_route_hostname>
    ```

3. Configure the `QuayRegistry` CR to reference the Secret. For example:

    ```yaml
    apiVersion: quay.redhat.com/v1
    kind: QuayRegistry
    metadata:
      name: <registry_name>
      namespace: <namespace>
    spec:
      components:
      - kind: tls
        managed: false
        secretRef:
          name: quay-tls
    ```

4. Wait for cert-manager to populate the TLS Secret. Then, confirm that the Operator has reconciled the registry by running the following command:

    ```terminal
    $ oc wait quayregistry <registry_name> -n <namespace> --for=condition=ComponentTLSReady=True --timeout=300s
    ```

5. Optional. Force certificate renewal to verify that rotation triggers a rollout. This requires the cert-manager command-line plugin:

    ```terminal
    $ oc cert-manager renew quay-tls -n <namespace>
    ```

    After renewal, wait again for `ComponentTLSReady=True` and confirm that Project Quay pods were replaced.

6. Optional. Delete the TLS Secret by running the following command:

    ```terminal
    $ oc delete secret quay-tls -n <namespace>
    ```

## Certificate-based authentication between Project Quay and SQL { #cert-based-auth-quay-sql }

You can configure certificate-based authentication between Project Quay and SQL databases such as PostgreSQL and GCP CloudSQL by supplying client-side SSL/TLS certificates. This approach verifies the server certificate against a trusted Certificate Authority and supports automated deployments.

### TLS encryption for Operator-managed PostgreSQL { #operator-managed-postgres-tls }

You can enable TLS encryption for Operator-managed PostgreSQL databases used by Project Quay and Clair. Configure TLS through the `overrides.tls` fields on the `postgres` and `clairpostgres` components in the `QuayRegistry` custom resource.

!!! warning

    This feature configures transport encryption for Operator-managed PostgreSQL connections. It is distinct from the managed `tls` component, which handles Project Quay’s external HTTPS endpoint.

When TLS is enabled, the Operator configures PostgreSQL to accept encrypted connections and mounts the TLS certificates on the database pod. TLS is opt-in. Existing deployments continue to use unencrypted database connections until you explicitly enable it.

!!! note

    After you enable TLS, confirm that PostgreSQL reports `ssl = on`. Optionally verify that Project Quay or Clair client sessions appear in `pg_stat_ssl`, or that the registry database URI includes an `sslmode` setting such as `verify-full`, depending on your Operator version and configuration.

You can enable TLS independently for the `postgres` and `clairpostgres` components.

#### Certificate options { #operator-managed-postgres-tls-cert-options }

**Operator-managed PostgreSQL TLS certificate sources**

<table>
<thead>
<tr>
  <th>Option</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td>OpenShift Container Platform Service CA (default on OpenShift Container Platform)</td>
  <td>When you set <code>overrides.tls.enabled: true</code> without a <code>secretRef</code>, the Operator uses the OpenShift Container Platform Service CA on clusters that support Routes. The Operator annotates the PostgreSQL Service with <code>service.beta.openshift.io/serving-cert-secret-name</code> and mounts the generated serving certificate.</td>
</tr>
<tr>
  <td>Operator-generated self-signed certificates</td>
  <td>On Kubernetes clusters without the OpenShift Container Platform Service CA, the Operator generates ECDSA P-256 certificates with a 10-year validity period when no <code>secretRef</code> is provided.</td>
</tr>
<tr>
  <td>User-provided or cert-manager certificates</td>
  <td>Reference a Secret containing <code>ca.crt</code>, <code>tls.crt</code>, and <code>tls.key</code> by using <code>overrides.tls.secretRef.name</code>. This format is compatible with cert-manager output. When the referenced Secret changes, the Operator reconciles the deployment.</td>
</tr>
</tbody>
</table>


!!! note

    This feature does not provide mutual TLS (mTLS) or automatic certificate rotation. To integrate with enterprise PKI or automate rotation, use `secretRef` with cert-manager or your own certificate management process.

**Additional resources**

- [cert-manager Operator for Red Hat OpenShift](https://docs.redhat.com/en/documentation/openshift_container_platform/4.22/html/security_and_compliance/cert-manager-operator-for-red-hat-openshift)

#### Enable TLS for Operator-managed PostgreSQL { #operator-managed-postgres-tls-enable }

To encrypt database traffic for Operator-managed PostgreSQL used by Project Quay and Clair, you can set `overrides.tls.enabled: true` on the `postgres` and `clairpostgres` components in the `QuayRegistry` custom resource.

**Prerequisites**

- The `postgres` and/or `clairpostgres` components that you want to protect are set to `managed: true`.
- You have access to edit the `QuayRegistry` custom resource in your registry namespace.

**Procedure**

1. Edit your `QuayRegistry` custom resource. For example:

    ```terminal
    $ oc edit quayregistry <registry_name> -n <namespace>
    ```

2. Under `spec.components`, add `overrides.tls.enabled: true` to the managed PostgreSQL components. For example:

    ```yaml
    spec:
      components:
        - kind: postgres
          managed: true
          overrides:
            tls:
              enabled: true
        - kind: clairpostgres
          managed: true
          overrides:
            tls:
              enabled: true
    ```

3. Save the changes and wait for the Operator to reconcile the registry.

    !!! note

        On OpenShift Container Platform, the Operator might briefly report `RolloutBlocked` while it waits for the Service CA to create the serving certificate Secret. Reconciliation retries until the Secret is available.

4. Verify that PostgreSQL has SSL enabled:

    ```terminal
    $ oc exec -n <namespace> deploy/<registry_name>-quay-database -c postgres -- \
      bash -lc 'psql -U "$POSTGRESQL_USER" -d "$POSTGRESQL_DATABASE" -tAc "SHOW ssl;"'
    ```

    The command should return `on`. For Clair, run the same check against the Clair PostgreSQL deployment when that component is managed.

5. Verify that the `QuayRegistry` status shows a healthy deployment and that `RolloutBlocked` is not stuck in an error state.

6. Optional: Confirm client TLS sessions with the following command:

    ```terminal
    $ oc exec -n <namespace> deploy/<registry_name>-quay-database -c postgres -- \
      bash -lc 'psql -U "$POSTGRESQL_USER" -d "$POSTGRESQL_DATABASE" -tAc "SELECT count(*) FROM pg_stat_ssl s JOIN pg_stat_activity a ON s.pid = a.pid WHERE s.ssl = true AND a.client_addr IS NOT NULL;"'
    ```

    A count greater than `0` indicates active TLS client connections. If the count remains `0`, PostgreSQL still has TLS enabled on the server, but clients might not yet be connecting with SSL. Check the registry database URI or connection arguments for an `sslmode` value such as `verify-full`, and review Operator Events for certificate or CA errors.

#### Provide custom TLS certificates { #operator-managed-postgres-tls-custom-certs }

To use your own certificates instead of Operator-generated or Service CA certificates, create a Secret and reference it from the component override.

**Prerequisites**

- TLS is enabled on the target component (`overrides.tls.enabled: true`).

- You have a Secret containing PEM-encoded `ca.crt`, `tls.crt`, and `tls.key` entries.

- Your TLS certificate includes Subject Alternative Name (SAN) entries that match the PostgreSQL Service DNS names. For the `postgres` component, include the following names:

    ```text
    <registry_name>-quay-database
    <registry_name>-quay-database.<namespace>
    <registry_name>-quay-database.<namespace>.svc
    <registry_name>-quay-database.<namespace>.svc.cluster.local
    localhost
    ```

    For the `clairpostgres` component, include the following names:

    ```text
    <registry_name>-clair-postgres
    <registry_name>-clair-postgres.<namespace>
    <registry_name>-clair-postgres.<namespace>.svc
    <registry_name>-clair-postgres.<namespace>.svc.cluster.local
    localhost
    ```

**Procedure**

1. Create a Secret in the same namespace as your `QuayRegistry` custom resource. For example:

    ```yaml
    apiVersion: v1
    kind: Secret
    metadata:
      name: <postgres_or_clairpostgres_name>-tls
      namespace: <namespace>
    type: Opaque
    stringData:
      ca.crt: |
        -----BEGIN CERTIFICATE-----
        ...
        -----END CERTIFICATE-----
      tls.crt: |
        -----BEGIN CERTIFICATE-----
        ...
        -----END CERTIFICATE-----
      tls.key: |
        -----BEGIN EC PRIVATE KEY-----
        ...
        -----END EC PRIVATE KEY-----
    ```

2. Reference the Secret from the PostgreSQL component override:

    ```yaml
        - kind: postgres
          managed: true
          overrides:
            tls:
              enabled: true
              secretRef:
                name: <postgres_or_clairpostgres_name>-tls
    ```

3. Save the `QuayRegistry` and wait for reconciliation.

**Verification**

1. Connect to the Project Quay PostgreSQL pod and check that SSL is enabled:

    ```terminal
    $ oc exec -n <namespace> deploy/<registry>-quay-database -c postgres -- bash -lc 'psql -U "$POSTGRESQL_USER" -d "$POSTGRESQL_DATABASE" -tAc "SHOW ssl;"'
    ```

    The command should return `on`.

2. Optional: Confirm that client connections use SSL:

    ```terminal
    $ oc exec -n <namespace> deploy/<registry_name>-quay-database -c postgres -- \
      bash -lc 'psql -U "$POSTGRESQL_USER" -d "$POSTGRESQL_DATABASE" -tAc "SELECT count(*) FROM pg_stat_ssl s JOIN pg_stat_activity a ON s.pid = a.pid WHERE s.ssl = true AND a.client_addr IS NOT NULL;"'
    ```

    A count greater than `0` indicates active TLS client connections. If the count remains `0`, PostgreSQL still has TLS enabled on the server, but clients might not yet be connecting with SSL. Check the registry database URI or connection arguments for an `sslmode` value such as `verify-full`, and review Operator Events for certificate or CA errors.

#### Disable TLS { #operator-managed-postgres-tls-disable }

You can disable TLS on an existing deployment without data loss by removing or setting `overrides.tls.enabled` to `false` on the affected components. The Operator removes TLS configuration from PostgreSQL and restores unencrypted connection strings.

**Procedure**

1. Edit the `QuayRegistry` custom resource.
2. Set `overrides.tls.enabled: false` or remove the `overrides.tls` block from the `postgres` and/or `clairpostgres` components.
3. Save the changes and wait for the Operator to reconcile the registry.

#### Troubleshooting Operator-managed PostgreSQL TLS configurations { #operator-managed-postgres-tls-troubleshooting }

If TLS configuration is invalid, the Operator sets a `RolloutBlocked` condition on the `QuayRegistry` and emits Kubernetes Events with details.

Common causes include:

- A referenced TLS Secret does not exist
- The Secret is missing `ca.crt`, `tls.crt`, or `tls.key`
- The certificate and private key do not match
- The certificate has expired

On OpenShift Container Platform, if the Service CA serving certificate Secret has not yet been created, the Operator emits Events such as a PostgreSQL service CA error and retries until the Secret is available. A brief `RolloutBlocked` condition during that wait is expected.

If `SHOW ssl;` returns `on` but `pg_stat_ssl` shows no TLS client sessions, PostgreSQL is accepting encrypted connections, but Project Quay or Clair might still be connecting without SSL. Check the registry configuration for an `sslmode` value on the database URI or connection arguments, and review Operator Events for certificate or CA problems.

For external PostgreSQL databases, continue to configure TLS through `DB_URI` and related configuration fields in the config bundle. For more information, see [Database configuration fields](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-db).

### Configure certificate-based authentication with SQL { #configuring-cert-based-auth-quay-sql }

To connect Project Quay to an SQL database with client-side certificates, you can create a `configBundleSecret` that includes TLS certificate files and update `DB_CONNECTION_ARGS` and `DB_URI` in the `config.yaml` file. 

This procedure uses CloudSQL as an example and also applies to PostgreSQL and other supported databases.

**Prerequisites**

- You have generated custom Certificate Authorities (CAs) and your SSL/TLS certificates and keys are available in `PEM` format that will be used to generate an SSL connection with your CloudSQL database. For more information, see [Configure SSL/TLS for Project Quay on OpenShift Container Platform](#operator-custom-ssl-certs-config-bundle).
- You have `base64 decoded` the original config bundle into a `config.yaml` file. For more information, see [Modify Red Hat Quay configuration on OpenShift Container Platform](../config_quay/master.md#modifying-quayregistry-cr-after-deployment).
- You are using an externally managed PostgreSQL or CloudSQL database. For more information, see [Using and existing PostgreSQL database](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index#operator-unmanaged-postgres) with the `DB_URI` variable set.
- Your externally managed PostgreSQL or CloudSQL database is configured for SSL/TLS.
- The `postgres` component of your `QuayRegistry` CRD is set to `managed: false`, and your CloudSQL database is set with the `DB_URI` configuration variable. The following procedure uses `postgresql://<cloudsql_username>:<dbpassword>@<database_host>:<port>/<database_name>`.

**Procedure**

1. After you have generated the CAs and SSL/TLS certificates and keys for your CloudSQL database and ensured that they are in `.pem` format, test the SSL connection to your CloudSQL server:

    1. Initiate a connection to your CloudSQL server by entering the following command:

        ```terminal
        $ psql "sslmode=verify-ca sslrootcert=<ssl_server_certificate_authority>.pem sslcert=<ssl_client_certificate>.pem sslkey=<ssl_client_key>.pem hostaddr=<database_host> port=<5432> user=<cloudsql_username> dbname=<cloudsql_database_name>"
        ```

2. In your Project Quay directory, create a new YAML file, for example, `quay-config-bundle.yaml`, by running the following command:

    ```terminal
    $ touch quay-config-bundle.yaml
    ```

3. Create a `postgresql-client-certs` resource by entering the following command:

    ```terminal
    $ oc -n <quay_namespace> create secret generic postgresql-client-certs \
    --from-file config.yaml=<path/to/config.yaml> \
    --from-file=tls.crt=<path/to/ssl_client_certificate.pem> \
    --from-file=tls.key=<path/to/ssl_client_key.pem> \
    --from-file=ca.crt=<path/to/ssl_server_certificate.pem>
    ```

    where:

    `config.yaml=<path/to/config.yaml>`
    :   Specifies your base64 decoded `config.yaml` file.

    `tls.crt=<path/to/ssl_client_certificate.pem>`
    :   Specifies your SSL certificate in `.pem` format.

    `tls.key=<path/to/ssl_client_key.pem>`
    :   Specifies your SSL key in `.pem` format.

    `ca.crt=<path/to/ssl_server_certificate.pem>`
    :   Specifies your SSL root CA in `.pem` format.

4. Edit your \`\`quay-config-bundle.yaml\` file to include the following database connection settings:

    !!! warning

        - The information included in the `DB_CONNECTION_ARGS` variable, for example, `sslmode`, `sslrootcert`, `sslcert`, and `sslkey` **must** match the information appended to the `DB_URI` variable. Failure to match might result in a failed connection.
        - You cannot specify custom filenames or paths. Certificate file paths for `sslrootcert`, `sslcert`, and `sslkey` are hardcoded defaults and mounted into the `Quay` pod from the Kubernetes secret. You must adhere to the following naming conventions or it will result in a failed connection.

    ```yaml
    DB_CONNECTION_ARGS:
        autorollback: true
        sslmode: verify-ca
        sslrootcert: /.postgresql/root.crt
        sslcert: /.postgresql/postgresql.crt
        sslkey: /.postgresql/postgresql.key
        threadlocals: true
    DB_URI: postgresql://<dbusername>:<dbpassword>@<database_host>:<port>/<database_name>?sslmode=verify-full&sslrootcert=/.postgresql/root.crt&sslcert=/.postgresql/postgresql.crt&sslkey=/.postgresql/postgresql.key
    ```

    where:

    `DB_CONNECTION_ARGS.sslmode`
    :   Specifies `verify-ca`, which ensures that the database connection uses SSL/TLS and verifies the server certificate against a trusted CA. This can work with both trusted CA and self-signed CA certificates. However, this mode does not verify the hostname of the server. For full hostname and certificate verification, use `verify-full`. For more information about the configuration options available, see [PostgreSQL SSL/TLS connection arguments](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#config-fields-postgres).

    `DB_CONNECTION_ARGS.sslrootcert`
    :   Specifies the `root.crt` file that contains the root certificate used to verify the SSL/TLS connection with your CloudSQL database. This file is mounted in the `Quay` pod from the Kubernetes secret.

    `DB_CONNECTION_ARGS.sslcert`
    :   Specifies the `postgresql.crt` file that contains the client certificate used to authenticate the connection to your CloudSQL database. This file is mounted in the `Quay` pod from the Kubernetes secret.

    `DB_CONNECTION_ARGS.sslkey`
    :   Specifies the `postgresql.key` file that contains the private key associated with the client certificate. This file is mounted in the `Quay` pod from the Kubernetes secret.

    `DB_CONNECTION_ARGS.threadlocals`
    :   Specifies auto-rollback for connections.

    `DB_URI`
    :   Specifies the URI that accesses your CloudSQL database. Must be appended with the `sslmode` type, your `root.crt`, `postgresql.crt`, and `postgresql.key` files. The SSL/TLS information included in `DB_URI` must match the information provided in `DB_CONNECTION_ARGS`. If you are using CloudSQL, you must include your database username and password in this variable.

5. Create the `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc create -n <namespace> -f quay-config-bundle.yaml
    ```

    ```terminal title="Example output"
    secret/quay-config-bundle created
    ```

6. Update the `QuayRegistry` YAML file to reference the `quay-config-bundle` object by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"configBundleSecret":"quay-config-bundle"}}'
    ```

    ```terminal title="Example output"
    quayregistry.quay.redhat.com/example-registry patched
    ```

7. Ensure that your `QuayRegistry` YAML file has been updated to use the extra CA certificate `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc get quayregistry <registry_name> -n <namespace> -o yaml
    ```

    ```terminal title="Example output"
    # ...
      configBundleSecret: quay-config-bundle
    # ...
    ```

## Adding additional Certificate Authorities for Project Quay { #config-extra-ca-certs-quay }

Certificate Authorities (CAs) enable Project Quay to verify SSL/TLS connections to external services such as OIDC providers, LDAP servers, and storage backends. The steps for adding additional CAs differ between standalone deployments and Project Quay on OpenShift Container Platform.

### Add additional Certificate Authorities to the Project Quay container { #config-extra-ca-certs-standalone }

To add Certificate Authorities to a standalone Project Quay container, you can copy CA files into the `extra_ca_certs` directory in your configuration folder and restart the registry container. Project Quay uses these certificates to verify TLS connections to external services.

**Prerequisites**

- You have a CA for the desired service.

**Procedure**

1. View the certificate to be added to the container by entering the following command:

    ```terminal
    $ cat storage.crt
    ```

    ```terminal title="Example output"
    -----BEGIN CERTIFICATE-----
    MIIDTTCCAjWgAwIBAgIJAMVr9ngjJhzbMA0GCSqGSIb3DQEBCwUAMD0xCzAJBgNV...
    -----END CERTIFICATE-----
    ```

2. Create the `extra_ca_certs` in the `/config` folder of your Project Quay directory by entering the following command:

    ```terminal
    $ mkdir -p /path/to/quay_config_folder/extra_ca_certs
    ```

3. Copy the CA file to the `extra_ca_certs` folder. For example:

    ```terminal
    $ cp storage.crt /path/to/quay_config_folder/extra_ca_certs/
    ```

4. Ensure that the `storage.crt` file exists within the `extra_ca_certs` folder by entering the following command:

    ```terminal
    $ tree /path/to/quay_config_folder/extra_ca_certs
    ```

    ```terminal title="Example output"
    /path/to/quay_config_folder/extra_ca_certs
    ├── storage.crt----
    ```

5. Obtain the `CONTAINER ID` of your `Quay` consider by entering the following command:

    ```terminal
    $ podman ps
    ```

    ```terminal title="Example output"
    CONTAINER ID        IMAGE                                COMMAND                  CREATED             STATUS              PORTS
    5a3e82c4a75f        <registry>/<repo>/quay:{productminv} "/sbin/my_init"          24 hours ago        Up 18 hours         0.0.0.0:80->80/tcp, 0.0.0.0:443->443/tcp, 443/tcp   grave_keller
    ```

6. Restart the container by entering the following command

    ```terminal
    $ podman restart 5a3e82c4a75f
    ```

7. Confirm that the certificate was copied into the container namespace by running the following command:

    ```terminal
    $ podman exec -it 5a3e82c4a75f cat /etc/ssl/certs/storage.pem
    ```

    ```terminal title="Example output"
    -----BEGIN CERTIFICATE-----
    MIIDTTCCAjWgAwIBAgIJAMVr9ngjJhzbMA0GCSqGSIb3DQEBCwUAMD0xCzAJBgNV...
    -----END CERTIFICATE-----
    ```

### Adding additional Certificate Authorities to Project Quay on OpenShift Container Platform { #config-additional-cas-ocp }

On Project Quay on OpenShift Container Platform, additional Certificate Authorities (CAs) in the configuration bundle are added to the registry trust store. Project Quay uses these CAs to verify TLS connections to external services.

This path is the same logical location as the `extra_ca_certs` directory used on standalone deployments. On Project Quay on OpenShift Container Platform, you do not create that directory on a node yourself. Instead, add each CA PEM file to the `configBundleSecret` as its own Secret data entry whose key name begins with `extra_ca_cert_`. The Project Quay Operator extracts these keys when it reconciles the registry and writes the files under `conf/stack/extra_ca_certs/`. The file name in that directory is the key name with the `extra_ca_cert_` prefix removed. For example, a Secret key `extra_ca_cert_ldap-ca.pem` is available at runtime as `conf/stack/extra_ca_certs/ldap-ca.pem`.

You do not add an `extra_ca_certs` list or block to `config.yaml` only to load those CAs on Project Quay on OpenShift Container Platform. The supported approach is the `extra_ca_cert_*` keys in the bundle Secret, as shown in the procedures that follow.

When another setting requires an explicit path to one of those PEM files (for example, `ssl_ca_path` for a given integration), set the path in `config.yaml` to the runtime location under `conf/stack/extra_ca_certs/`, for example:

```yaml
# ...
ssl_ca_path: conf/stack/extra_ca_certs/ldap-ca.pem
# ...
```

The following procedures show you how to download your existing configuration file, include additional CA files in the `configBundleSecret`, and re-apply the bundle so that OpenShift Container Platform deploys the updated configuration.

#### Modify the configuration file by using the CLI { #operator-config-cli-download }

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

#### Add additional Certificate Authorities to Project Quay on OpenShift Container Platform { #adding-ca-certs-to-config }

To add additional Certificate Authorities to Project Quay on OpenShift Container Platform, you can extend the `configBundleSecret` with `extra_ca_cert_*` entries for each CA PEM file and update the `QuayRegistry` custom resource to reference the updated secret. 

Each key name determines the file name under conf/stack/extra_ca_certs/ at runtime. Additional CAs are not declared as an `extra_ca_certs` field inside the `config.yaml` file. Each CA is a separate entry in the Secret: the key must start with `extra_ca_cert_`, and the remainder of the key name becomes the file name under `conf/stack/extra_ca_certs/` after the Operator reconciles the registry.

**Prerequisites**

- You have base64 decoded the original config bundle into a `config.yaml` file. For more information, see [Modify Red Hat Quay configuration on OpenShift Container Platform](../config_quay/master.md#modifying-quayregistry-cr-after-deployment).
- You have a Certificate Authority (CA) file or files.

**Procedure**

1. Create a new YAML file, for example, `extra-ca-certificate-config-bundle-secret.yaml`:

    ```terminal
    $ touch extra-ca-certificate-config-bundle-secret.yaml
    ```

2. Create the `extra-ca-certificate-config-bundle-secret` resource.

    1. Create the resource by entering the following command:

        ```terminal
        $ oc -n <namespace> create secret generic extra-ca-certificate-config-bundle-secret \
          --from-file=config.yaml=</path/to/config.yaml> \
          --from-file=extra_ca_cert_<name-of-certificate-one>=<path/to/certificate_one> \
          --from-file=extra_ca_cert_<name-of-certificate-two>=<path/to/certificate_two> \
          --from-file=extra_ca_cert_<name-of-certificate-three>=<path/to/certificate_three> \
          --dry-run=client -o yaml > extra-ca-certificate-config-bundle-secret.yaml
        ```

        where:

        `--from-file=config.yaml=</path/to/config.yaml>`
        :   Specifies your base64 decoded `config.yaml` file.

        `--from-file=extra_ca_cert_<name-of-certificate-one>=<path/to/certificate_one>`
        :   Specifies the extra CA file to be added to the system trust bundle.

        `--from-file=extra_ca_cert_<name-of-certificate-two>=<path/to/certificate_two>`
        :   Specifies a second CA file to be added into the system trust bundle. This parameter is optional.

        `--from-file=extra_ca_cert_<name-of-certificate-three>=<path/to/certificate_three>`
        :   Specifies a third CA file to be added into the system trust bundle. This parameter is optional.

3. Optional. You can check the content of the `extra-ca-certificate-config-bundle-secret.yaml` file by entering the following command:

    ```terminal
    $ cat extra-ca-certificate-config-bundle-secret.yaml
    ```

    ```terminal title="Example output"
    apiVersion: v1
    data:
      config.yaml: <example_scren>...
      extra_ca_cert_certificate-one: <example_secret>...
      extra_ca_cert_certificate-three: <example_secret>...
      extra_ca_cert_certificate-two: <example_secret>...
    kind: Secret
    metadata:
      creationTimestamp: null
      name: extra-ca-certificate-config-bundle-secret
      namespace: <namespace>
    ```

4. Create the `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc create -n <namespace> -f extra-ca-certificate-config-bundle-secret.yaml
    ```

    ```terminal title="Example output"
    secret/extra-ca-certificate-config-bundle-secret created
    ```

5. Update the `QuayRegistry` YAML file to reference the `extra-ca-certificate-config-bundle-secret` object by entering the following command:

    ```terminal
    $ oc patch quayregistry <registry_name> -n <namespace> --type=merge -p '{"spec":{"configBundleSecret":"extra-ca-certificate-config-bundle-secret"}}'
    ```

    ```terminal title="Example output"
    quayregistry.quay.redhat.com/example-registry patched
    ```

6. Ensure that your `QuayRegistry` YAML file has been updated to use the extra CA certificate `configBundleSecret` resource by entering the following command:

    ```terminal
    $ oc get quayregistry <registry_name> -n <namespace> -o yaml
    ```

    ```terminal title="Example output"
    # ...
      configBundleSecret: extra-ca-certificate-config-bundle-secret
    # ...
    ```

### Add custom SSL/TLS certificates when Project Quay is deployed on Kubernetes { #config-custom-ssl-cert-kubernetes }

To add custom SSL/TLS certificates to your Project Quay deployment on Kubernetes, you can base64 encode the certificate, add it to the config secret, and restart the pods. 

The following procedure works around the limitation where the superuser panel certificate upload function does not work with Kubernetes deployments.

**Prerequisites**

- Project Quay has been deployed.
- You have a custom `ca.crt` file.

**Procedure**

1. Base64 encode the contents of an SSL/TLS certificate by entering the following command:

    ```terminal
    $ cat ca.crt | base64 -w 0
    ```

    ```terminal title="Example output"
    ...c1psWGpqeGlPQmNEWkJPMjJ5d0pDemVnR2QNCnRsbW9JdEF4YnFSdVd3PT0KLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo=
    ```

2. Enter the following `kubectl` command to edit the `quay-enterprise-config-secret` file:

    ```terminal
    $ kubectl --namespace quay-enterprise edit secret/quay-enterprise-config-secret
    ```

3. Add an entry for the certificate and paste the full `base64` encoded stringer under the entry. For example:

    ```terminal
      custom-cert.crt:
    c1psWGpqeGlPQmNEWkJPMjJ5d0pDemVnR2QNCnRsbW9JdEF4YnFSdVd3PT0KLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo=
    ```

4. Use the `kubectl delete` command to remove all Project Quay pods. For example:

    ```terminal
    $ kubectl delete pod quay-operator.v3.7.1-6f9d859bd-p5ftc quayregistry-clair-postgres-7487f5bd86-xnxpr quayregistry-quay-app-upgrade-xq2v6  quayregistry-quay-database-859d5445ff-cqthr quayregistry-quay-redis-84f888776f-hhgms
    ```

    Afterwards, the Project Quay deployment automatically schedules replace pods with the new certificate data.
