---
title: Troubleshooting Project Quay
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Troubleshooting Project Quay { #support-overview }

To troubleshoot your Project Quay deployment and resolve issues yourself or prepare a support ticket, you can use this guide. You can gather logs and config, run in debug mode, perform health checks, and fix common errors on standalone and Operator-based deployments.

## Getting support { #getting-support }

To get help with Project Quay or file a support ticket, you can use the Red Hat Customer Portal and Knowledgebase. You can search articles, submit a support case, or use the debugging tool and health endpoint to gather information before contacting support.

To identify issues with your deployment, you can use the Project Quay debugging tool, or check the health endpoint of your deployment to obtain information about your problem. After you have debugged or obtained health information about your deployment, you can search the Red Hat Knowledgebase for a solution or file a support ticket.

If you have a suggestion for improving this documentation or have found an error, submit a Jira issue to the `ProjectQuay` project. Provide specific details, such as the section name and Project Quay version.

### About the Red Hat Knowledgebase { #support-knowledgebase-about }

The Red Hat Knowledgebase provides rich content aimed at helping you make the most of Red Hat’s products and technologies. The Red Hat Knowledgebase consists of articles, product documentation, and videos outlining best practices on installing, configuring, and using Red Hat products. In addition, you can search for solutions to known issues, each providing concise root cause descriptions and remedial steps.

The Project Quay Support Team also maintains a consolidate troubleshooting article for Project Quay that details solutions to common problems. This evolving document can guide you through various issues effectively and efficiently.

**Additional resources**

- [Create a Jira issue](https://issues.redhat.com/secure/CreateIssue!default.jspa)
- [Red Hat Knowledgebase](https://access.redhat.com/knowledgebase)
- [Consolidate troubleshooting article for Project Quay](https://access.redhat.com/articles/6975387)

### Search the Red Hat Knowledgebase { #support-knowledgebase-search }

To find solutions for Project Quay issues, you can search the Red Hat Knowledgebase. Log in to the Customer Portal, enter keywords related to your problem, and apply the Project Quay and Knowledgebase filters.

**Prerequisites**

- You have a Red Hat Customer Portal account.

**Procedure**

1. Log in to the [Red Hat Customer Portal](http://access.redhat.com).

2. In the main Red Hat Customer Portal search field, input keywords and strings relating to the problem, including:

    - Project Quay components (such as **database**)
    - Related procedure (such as **installation**)
    - Warnings, error messages, and other outputs related to explicit failures

3. Click **Search**.

4. Select the **Project Quay** product filter.

5. Select the **Knowledgebase** content type filter.

### Submit a support case { #support-submitting-a-case }

To file a support ticket for Project Quay, you can submit a support case from the Red Hat Customer Portal. Log in, open a support case, enter problem details, select Project Quay and your version, and optionally attach debug logs.

**Prerequisites**

- You have a Red Hat Customer Portal account.
- You have a Red Hat standard or premium Subscription.

**Procedure**

1. Log in to the [Red Hat Customer Portal](http://access.redhat.com) and select **Open a support case**.
2. Select the **Troubleshoot** tab.
3. For **Summary**, enter a concise but descriptive problem summary and further details about the symptoms being experienced, as well as your expectations.
4. Review the list of suggested Red Hat Knowledgebase solutions for a potential match against the problem that is being reported. If the suggested articles do not address the issue, continue to the following step.
5. For **Product**, select **Project Quay**.
6. Select the version of Project Quay that you are using.
7. Click **Continue**.
8. Optional. Drag and drop, paste, or browse to upload a file. This could be debug logs gathered from your Project Quay deployment.
9. Click **Get support** to file your ticket.

## Running Project Quay in debug mode { #running-quay-debug-mode-intro }

To gather debugging information for support cases and troubleshoot issues, you can run Project Quay in debug mode. Debug mode provides verbose logging that speeds up reproducing errors and supports root cause analysis for geo-replication, Operator, standalone deployments, and object storage.

### Project Quay debug variables { #debug-configuration-fields }

Project Quay offers two configuration fields that can be added to your `config.yaml` file to help diagnose issues or help obtain log information.

**Debug configuration variables**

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
  <td>Whether to enable or disable debug logs. Must be <code>True</code> or <code>False</code>.</td>
</tr>
<tr>
  <td><strong>USERS_DEBUG</strong></td>
  <td>Integer. Either <code>0</code> or <code>1</code>.</td>
  <td>Used to debug LDAP operations in clear text, including passwords. Must be used with <code>DEBUGLOG=TRUE</code>.<br><br>[IMPORTANT] ==== Setting <code>USERS_DEBUG=1</code> exposes credentials in clear text. This variable should be removed from the Project Quay deployment after debugging. The log file that is generated with this environment variable should be scrutinized, and passwords should be removed before sending to other users. Use with caution. ====</td>
</tr>
</tbody>
</table>


### Run a standalone Project Quay deployment in debug mode { #running-standalone-debug-mode }

To run a standalone Project Quay deployment in debug mode and get verbose logging for troubleshooting, you can use `podman run` with `DEBUGLOG=true`. View debug output with the `podman logs` command.

**Procedure**

1. Enter the following command to run your standalone Project Quay deployment in debug mode:

    ```terminal
    $ podman run -p 443:8443 -p 80:8080 -e DEBUGLOG=true  -v /config:/conf/stack -v /storage:/datastorage -d {productrepo}/{quayimage}:{productminv}
    ```

2. To view the debug logs, enter the following command:

    ```terminal
    $ podman logs <quay_container_name>
    ```

### Run an LDAP Project Quay deployment in debug mode { #running-ldap-debug-mode }

To run an LDAP Project Quay deployment in debug mode and debug LDAP operations, you can use `podman run` with `DEBUGLOG=true` and `USERS_DEBUG=1`. View debug output with the `podman logs` command.

**Procedure**

1. Enter the following command to run your LDAP Project Quay deployment in debug mode:

    ```terminal
    $ podman run -p 443:8443 -p 80:8080 -e DEBUGLOG=true -e USERS_DEBUG=1  -v /config:/conf/stack -v /storage:/datastorage -d {productrepo}/{quayimage}:{productminv}
    ```

2. To view the debug logs, enter the following command:

    ```terminal
    $ podman logs <quay_container_name>
    ```

    !!! warning

        Setting `USERS_DEBUG=1` exposes credentials in clear text. This variable should be removed from the Project Quay deployment after debugging. The log file that is generated with this environment variable should be scrutinized, and passwords should be removed before sending to other users. Use with caution.

### Run the Project Quay Operator in debug mode { #running-operator-debug-mode }

To run the Project Quay Operator in debug mode and get verbose logging for troubleshooting, you can edit the `QuayRegistry` custom resource and add `DEBUGLOG=true` to the env overrides. After the Operator restarts, try pulling an image or dump logs from Quay pods for more information.

**Procedure**

1. Enter the following command to edit the `QuayRegistry` custom resource definition:

    ```terminal
    $ oc edit quayregistry <quay_registry_name> -n <quay_namespace>
    ```

2. Update the `QuayRegistry` to add the following parameters:

    ```yaml
    spec:
      - kind: quay
        managed: true
        overrides:
          env:
          - name: DEBUGLOG
            value: "true"
    ```

3. After the Project Quay Operator has restarted with debugging enabled, try pulling an image from the registry. If the pull is still slow, dump all logs from all `Quay` pods to a file, and check the files for more information.

## Logging information for Project Quay { #obtaining-quay-logs }

To troubleshoot, monitor, and secure your Project Quay deployment, you can use log information from containers and pods. Logs support debugging, performance monitoring, security analysis, capacity planning, and deployment verification.

Some of the reasons why obtaining log information is valuable include the following:

- **Debugging and Troubleshooting**: Logs provide insights into what’s happening inside the application, allowing developers and system administrators to identify and resolve issues. By analyzing log messages, one can identify errors, exceptions, warnings, or unexpected behavior that might occur during the application’s execution.
- **Performance Monitoring**: Monitoring logs helps to track the performance of the application and its components. Monitoring metrics like response times, request rates, and resource utilization can help in optimizing and scaling the application to meet the demand.
- **Security Analysis**: Logs can be essential in auditing and detecting potential security breaches. By analyzing logs, suspicious activities, unauthorized access attempts, or any abnormal behavior can be identified, helping in detecting and responding to security threats.
- **Tracking User Behavior**: In some cases, logs can be used to track user activities and behavior. This is particularly important for applications that handle sensitive data, where tracking user actions can be useful for auditing and compliance purposes.
- **Capacity Planning**: Log data can be used to understand resource utilization patterns, which can aid in capacity planning. By analyzing logs, one can identify peak usage periods, anticipate resource needs, and optimize infrastructure accordingly.
- **Error Analysis**: When errors occur, logs can provide valuable context about what happened leading up to the error. This can help in understanding the root cause of the issue and facilitating the debugging process.
- **Verification of Deployment**: Logging during the deployment process can help verify if the application is starting correctly and if all components are functioning as expected.
- **Continuous Integration/Continuous Deployment (CI/CD)**: In CI/CD pipelines, logging is essential to capture build and deployment statuses, allowing teams to monitor the success or failure of each stage.

### Obtain log information for Project Quay { #obtaining-log-information-quay }

To obtain log information for your Project Quay deployment and troubleshoot authentication, authorization, or object storage issues, you can use oc logs for Operator deployments or podman logs for standalone deployments. You can then search the Red Hat Knowledgebase or file a support ticket.

**Procedure**

- If you are using the Project Quay Operator on OpenShift Container Platform, enter the following command to view the logs:

    ```terminal
    $ oc logs <quay_pod_name>
    ```

- If you are on a standalone Project Quay deployment, enter the following command:

    ```terminal
    $ podman logs <quay_container_name>
    ```

    ```terminal title="Example output"
    ...
    gunicorn-web stdout | 2023-01-20 15:41:52,071 [205] [DEBUG] [app] Starting request: urn:request:0d88de25-03b0-4cf9-b8bc-87f1ac099429 (/oauth2/azure/callback) {'X-Forwarded-For': '174.91.79.124'}
    ...
    ```

### Examine verbose logs { #obtaining-verbose-container-pod-logs }

To get a detailed status check of your Project Quay database pod or container, you can use oc logs or podman logs with --previous and copy PostgreSQL logs with oc cp or podman cp. Enable DEBUGLOG=true for additional debugging information.

!!! note

    Additional debugging information can be returned if you have deployed Project Quay in one of the following ways:

    - You have deployed Project Quay by passing in the `DEBUGLOG=true` variable.
    - You have deployed Project Quay with LDAP authentication enabled by passing in the `DEBUGLOG=true` and `USERS_DEBUG=1` variables.
    - You have configured Project Quay on OpenShift Container Platform by updating the `QuayRegistry` resource to include `DEBUGLOG=true`.

    For more information, see "Running Project Quay in debug mode".

**Procedure**

1. Enter the following commands to examine verbose database logs.

    1. If you are using the Project Quay Operator on OpenShift Container Platform, enter the following commands:

        ```terminal
        $ oc logs <quay_pod_name> --previous 
        ```

        ```terminal
        $ oc logs <quay_pod_name> --previous -c <container_name>
        ```

        ```terminal
        $ oc cp <quay_pod_name>:/var/lib/pgsql/data/userdata/log/* /path/to/desired_directory_on_host
        ```

    2. If you are using a standalone deployment of Project Quay, enter the following commands:

        ```terminal
        $ podman logs <quay_container_id> --previous
        ```

        ```terminal
        $ podman logs <quay_container_id> --previous -c <container_name>
        ```

        ```terminal
        $ podman cp <quay_container_id>:/var/lib/pgsql/data/userdata/log/* /path/to/desired_directory_on_host
        ```

## Configuration information for Project Quay { #obtaining-quay-config-information }

To identify and resolve Project Quay configuration issues, you can check the configuration YAML. You can verify parameters, resource limits, connectivity, authentication, replication, and backup settings.

Checking the configuration YAML can help you address the following issues:

- **Incorrect Configuration Parameters**: If the database is not functioning as expected or is experiencing performance issues, your configuration parameters could be at fault. By checking the configuration YAML, administrators can ensure that all the required parameters are set correctly and match the intended settings for the database.
- **Resource Limitations**: The configuration YAML might specify resource limits for the database, such as memory and CPU limits. If the database is running into resource constraints or experiencing contention with other services, adjusting these limits can help optimize resource allocation and improve overall performance.
- **Connectivity Issues**: Incorrect network settings in the configuration YAML can lead to connectivity problems between the application and the database. Ensuring that the correct network configurations are in place can resolve issues related to connectivity and communication.
- **Data Storage and Paths**: The configuration YAML may include paths for storing data and logs. If the paths are misconfigured or inaccessible, the database may encounter errors while reading or writing data, leading to operational issues.
- **Authentication and Security**: The configuration YAML may contain authentication settings, including usernames, passwords, and access controls. Verifying these settings is crucial for maintaining the security of the database and ensuring only authorized users have access.
- **Plugin and Extension Settings**: Some databases support extensions or plugins that enhance functionality. Issues may arise if these plugins are misconfigured or not loaded correctly. Checking the configuration YAML can help identify any problems with plugin settings.
- **Replication and High Availability Settings**: In clustered or replicated database setups, the configuration YAML may define replication settings and high availability configurations. Incorrect settings can lead to data inconsistency and system instability.
- **Backup and Recovery Options**: The configuration YAML might include backup and recovery options, specifying how data backups are performed and how data can be recovered in case of failures. Validating these settings can ensure data safety and successful recovery processes.

By checking your configuration YAML, Project Quay administrators can detect and resolve these issues before they cause significant disruptions to the application or service relying on the database.

### Read the configuration file from an Operator deployment by using the OpenShift CLI { #obtaining-configuration-information-quay }

To obtain configuration information for your Project Quay deployment and troubleshoot issues, you can use `oc exec`, `oc cp`, or `oc rsync` for Operator deployments. Use these options to update your `config.yaml` file, search the Red Hat Knowledgebase, or file a support ticket.

**Procedure**

1. To obtain configuration information on Project Quay Operator deployments, you can use `oc exec`, `oc cp`, or `oc rsync`.

    1. To use the `oc exec` command, enter the following command:

        ```terminal
        $ oc exec -it <quay_pod_name> -- cat /conf/stack/config.yaml
        ```

        This command returns your `config.yaml` file directly to your terminal.

    2. To use the `oc copy` command, enter the following commands:

        ```terminal
        $ oc cp <quay_pod_name>:/conf/stack/config.yaml /tmp/config.yaml
        ```

        To display this information in your terminal, enter the following command:

        ```terminal
        $ cat /tmp/config.yaml
        ```

    3. To use the `oc rsync` command, enter the following commands:

        ```terminal
        oc rsync <quay_pod_name>:/conf/stack/ /tmp/local_directory/
        ```

        To display this information in your terminal, enter the following command:

        ```terminal
        $ cat /tmp/local_directory/config.yaml
        ```

        ```yaml title="Example output"
        DISTRIBUTED_STORAGE_CONFIG:
        local_us:
        - RHOCSStorage
        - access_key: redacted
          bucket_name: lht-quay-datastore-68fff7b8-1b5e-46aa-8110-c4b7ead781f5
          hostname: s3.openshift-storage.svc.cluster.local
          is_secure: true
          port: 443
          secret_key: redacted
          storage_path: /datastorage/registry
        DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS:
        - local_us
        DISTRIBUTED_STORAGE_PREFERENCE:
        - local_us
        ```

### Obtain database configuration information { #obtaining-db-config-info }

To obtain database configuration information for your Project Quay deployment, you can use `oc exec` for Operator deployments or `podman exec` for standalone deployments to read `postgresql.conf` from the database pod or container.

!!! warning

    Interacting with the PostgreSQL database is potentially destructive. Red Hat recommends that you perform the following procedure with a Project Quay Support Specialist.

**Procedure**

- If you are using the Project Quay Operator on OpenShift Container Platform, enter the following command:

    ```terminal
    $ oc exec -it <database_pod> -- cat /var/lib/pgsql/data/userdata/postgresql.conf    
    ```

- If you are using a standalone deployment of Project Quay, enter the following command:

    ```terminal
    $ podman exec -it <database_container> cat /var/lib/pgsql/data/userdata/postgresql.conf
    ```

## Performing health checks on Project Quay deployments { #health-check-quay }

Use Project Quay health check endpoints to monitor instance, end-to-end, and warning status before issues become critical.

Health checks help ensure that everything is working correctly, and can be used to identify potential issues before they become critical problems. By monitoring the health of a system, Project Quay administrators can address abnormalities or potential failures for things like geo-replication deployments, Operator deployments, standalone Project Quay deployments, object storage issues, and so on. Performing health checks can also help reduce the likelihood of encountering troubleshooting scenarios.

!!! warning

    Links contained herein to any external website(s) are provided for convenience only. Red Hat has not reviewed the links and is not responsible for the content or its availability. The inclusion of any link to an external website does not imply endorsement by Red Hat of the website or its entities, products, or services. You agree that Red Hat is not responsible or liable for any loss or expenses that may result due to your use of (or reliance on) the external site or content.

Project Quay has several health check endpoints. The following table shows you the health check, a description, an endpoint, and an example output.

**Health check endpoints**

<table>
<thead>
<tr>
  <th>Health check</th>
  <th>Description</th>
  <th>Endpoint</th>
  <th>Example output</th>
</tr>
</thead>
<tbody>
<tr>
  <td><code>instance</code></td>
  <td>The <code>instance</code> endpoint acquires the entire status of the specific Project Quay instance. Returns a <code>dict</code> with key-value pairs for the following: <code>auth</code>, <code>database</code>, <code>disk_space</code>, <code>registry_gunicorn</code>, <code>service_key</code>, and <code>web_gunicorn</code>. Returns a number indicating the health check response of either <code>200</code>, which indicates that the instance is healthy, or <code>503</code>, which indicates an issue with your deployment. When <code>HEALTH_CHECKER_INSTANCE_CHECK_PREFERRED_STORAGE</code> is set to <code>true</code>, a <code>preferred_storage</code> key is also included in the response. If the preferred storage engine is unavailable, the endpoint returns <code>503</code>. This check is automatically skipped when the registry is in readonly mode.</td>
  <td><code>https://{quay_ip_endpoint}/health/instance</code> <em>or</em> <code>https://{quay_ip_endpoint}/health</code></td>
  <td>Default:<pre>{"data":{"services":{"auth":true,"database":true,"disk_space":true,"registry_gunicorn":true,"service_key":true,"web_gunicorn":true}},"status_code":200}</pre>With <code>HEALTH_CHECKER_INSTANCE_CHECK_PREFERRED_STORAGE: true</code>, storage healthy:<pre>{"data":{"services":{"auth":true,"database":true,"disk_space":true,"preferred_storage":true,"registry_gunicorn":true,"service_key":true,"web_gunicorn":true}},"status_code":200}</pre>Preferred storage unavailable:<pre>{"data":{"services":{"auth":true,"database":true,"disk_space":true,"preferred_storage":false,"registry_gunicorn":true,"service_key":true,"web_gunicorn":true}},"status_code":503}</pre></td>
</tr>
<tr>
  <td><code>endtoend</code></td>
  <td>The <code>endtoend</code> endpoint conducts checks on all services of your Project Quay instance. Returns a <code>dict</code> with key-value pairs for the following: <code>auth</code>, <code>database</code>, <code>redis</code>, <code>storage</code>. Returns a number indicating the health check response of either <code>200</code>, which indicates that the instance is healthy, or <code>503</code>, which indicates an issue with your deployment. By default, only the preferred storage engine is validated. When <code>DISTRIBUTED_STORAGE_VALIDATE_ENDTOEND</code> is set to <code>true</code>, all configured storage engines are checked. With <code>DISTRIBUTED_STORAGE_REQUIRES_ALL_AVAILABLE: false</code> (default), <code>503</code> is returned only when all storage engines fail simultaneously; a partial failure returns <code>200</code>. With <code>DISTRIBUTED_STORAGE_REQUIRES_ALL_AVAILABLE: true</code>, <code>503</code> is returned if any single storage engine is unavailable. The storage check is automatically skipped when the registry is in readonly mode.</td>
  <td><code>https://{quay_ip_endpoint}/health/endtoend</code></td>
  <td>All services healthy:<pre>{"data":{"services":{"auth":true,"database":true,"redis":true,"storage":true}},"status_code":200}</pre>Storage engine unavailable (superuser view with <code>DISTRIBUTED_STORAGE_VALIDATE_ENDTOEND: true</code>):<pre>{&#10;  "data": {&#10;    "services": {&#10;      "auth": true,&#10;      "database": true,&#10;      "redis": true,&#10;      "storage": false&#10;    },&#10;    "services_expanded": {&#10;      "auth": {"status": true},&#10;      "database": {"status": true},&#10;      "redis": {"status": true},&#10;      "storage": {&#10;        "status": false,&#10;        "failure": "Storage check failed with exception An error occurred (403) when calling the HeadBucket operation: Forbidden"&#10;      }&#10;    },&#10;    "notes": [],&#10;    "hostname": "quay-pod-abc123"&#10;  },&#10;  "status_code": 503&#10;}</pre></td>
</tr>
<tr>
  <td><code>warning</code></td>
  <td>The <code>warning</code> endpoint conducts a check on the warnings. Returns a <code>dict</code> with key-value pairs for the following: <code>disk_space_warning</code>. Returns a number indicating the health check response of either <code>200</code>, which indicates that the instance is healthy, or <code>503</code>, which indicates an issue with your deployment.</td>
  <td><code>https://{quay_ip_endpoint}/health/warning</code></td>
  <td><code>{"data":{"services":{"disk_space_warning":true}},"status_code":503}</code></td>
</tr>
</tbody>
</table>


!!! note

    Superusers and sessions with `health_debug` enabled receive a `services_expanded` field in health check responses that includes per-service failure details.

### Navigate to a Project Quay health check endpoint { #instance-endpoint-quay }

To check the health of your Project Quay instance and view service status, you can navigate to the `health/instance` endpoint in your browser. The endpoint returns JSON with `status_code 200` for healthy or `503` when your deployment has an issue.

**Procedure**

1. On your web browser, navigate to `https://{quay_ip_endpoint}/health/instance`.

2. You are taken to the health instance page, which returns information like the following:

    ```json
    {"data":{"services":{"auth":true,"database":true,"disk_space":true,"registry_gunicorn":true,"service_key":true,"web_gunicorn":true}},"status_code":200}
    ```

    For Project Quay, `"status_code": 200` means that the instance is healthy. Conversely, if you receive `"status_code": 503`, your deployment has an issue.

## Troubleshooting Project Quay components  { #troubleshooting-components }

To troubleshoot specific Project Quay components and resolve component-related issues, you can use the procedures in this document. You can also run in debug mode, obtain logs and config, perform health checks, then search the Red Hat Knowledgebase or file a support ticket.

By using the following procedures, you are able to troubleshoot common component issues. Afterwards, you can search for solutions on the Red Hat Knowledgebase or file a support ticket with the Red Hat Support team.

### Troubleshooting the Project Quay database { #database-troubleshooting }

To troubleshoot the Project Quay database and resolve connectivity, configuration, or resource issues, you can check deployment type, pod or container status, logs, connectivity, and configuration. You can also examine resource allocation and interact with the PostgreSQL database.

- **Image Metadata**. The database stores metadata associated with container images, such as image names, versions, creation timestamps, and the user or organization that owns the image. This information allows for easy identification and organization of container images within the registry.
- **Image Tags**. You can assign tags to container images for labeling and versioning. The PostgreSQL database maintains the mapping between image tags and their corresponding image manifests, so you can retrieve specific versions of container images based on the provided tags.
- **Image Layers**. Container images are composed of multiple layers, which are stored as individual objects. The database records information about these layers, including their order, checksums, and sizes. This data is crucial for efficient storage and retrieval of container images.
- **User and Organization Data**. Project Quay supports user and organization management, allowing users to authenticate and manage access to container images. The PostgreSQL database stores user and organization information, including usernames, email addresses, authentication tokens, and access permissions.
- **Repository Information**. Project Quay organizes container images into repositories, which act as logical units for grouping related images. The database maintains repository data, including names, descriptions, visibility settings, and access control information, enabling users to manage and share their repositories effectively.
- **Event Logs**. Project Quay tracks various events and activities related to image management and repository operations. These event logs, including image pushes, pulls, deletions, and repository modifications, are stored in the PostgreSQL database, providing an audit trail and allowing administrators to monitor and analyze system activities.

You can use the following procedures to troubleshoot the database:

- **Checking the type of deployment**: Determine if the database is deployed as a container on a virtual machine or as a pod on OpenShift Container Platform.
- **Checking the container or pod status**: Verify the status of the `database` pod or container using specific commands based on the deployment type.
- **Examining the database container or pod logs**: Access and examine the logs of the database pod or container, including commands for different deployment types.
- **Checking the connectivity between Project Quay and the database pod**: Check the connectivity between Project Quay and the `database` pod using relevant commands.
- **Checking the database configuration**: Check the database configuration at various levels (OpenShift Container Platform or PostgreSQL level) based on the deployment type.
- **Checking resource allocation**: Monitor resource allocation for the Project Quay deployment, including disk usage and other resource usage.
- **Interacting with the Project Quay database**: Learn how to interact with the PostgreSQL database, including commands to access and query databases.

#### Troubleshooting Project Quay database issues { #database-troubleshooting-issues }

To troubleshoot Project Quay database issues and resolve common errors like `database connection refused` or `authentication failed`, you can check the database logs, verify credentials, and ensure the database is running.

#### Reset superuser passwords on Project Quay standalone deployments { #troubleshooting-forgotten-passwords }

To reset the superuser password on your Project Quay standalone deployment, you can generate a bcrypt-hashed password with Python, exec into the PostgreSQL container with `podman exec`, and update the user table with the new hashed password.

**Prerequisites**

- You have created a Project Quay superuser.
- You have installed Python 3.9.
- You have installed the `pip` package manager for Python.
- You have installed the `bcrypt` package for `pip`.

**Procedure**

1. Generate a secure, hashed password using the `bcrypt` package in Python 3.9 by entering the following command:

    ```terminal
    $ python3.9 -c 'import bcrypt; print(bcrypt.hashpw(b"newpass1234", bcrypt.gensalt(12)).decode("utf-8"))'
    ```

    ```terminal title="Example output"
    $2b$12$T8pkgtOoys3G5ut7FV1She6vXlYgU.6TeoGmbbAVQtN8X8ch4knKm
    ```

2. Enter the following command to show the container ID of your Project Quay container registry:

    ```terminal
    $ sudo podman ps -a
    ```

    ```terminal title="Example output"
    CONTAINER ID  IMAGE                                       COMMAND         CREATED         STATUS             PORTS                   NAMES
    70560beda7aa  registry.redhat.io/rhel8/redis-5:1         run-redis       2 hours ago     Up 2 hours ago     0.0.0.0:6379->6379/tcp                       redis
    8012f4491d10  registry.redhat.io/quay/quay-rhel8:v3.8.2  registry        3 minutes ago   Up 8 seconds ago   0.0.0.0:80->8080/tcp, 0.0.0.0:443->8443/tcp  quay
    8b35b493ac05  registry.redhat.io/rhel8/postgresql-10:1   run-postgresql  39 seconds ago  Up 39 seconds ago  0.0.0.0:5432->5432/tcp                       postgresql-quay
    ```

3. Execute an interactive shell for the `postgresql` container image by entering the following command:

    ```terminal
    $ sudo podman exec -it 8b35b493ac05 /bin/bash
    ```

4. Re-enter the `quay` PostgreSQL database server, specifying the database, username, and host address:

    ```terminal
    bash-4.4$ psql -d quay -U quayuser -h 192.168.1.28 -W
    ```

5. Update the `password_hash` of the superuser admin who lost their password:

    ```terminal
    quay=> UPDATE public.user SET password_hash = '$2b$12$T8pkgtOoys3G5ut7FV1She6vXlYgU.6TeoGmbbAVQtN8X8ch4knKm' where username = 'quayadmin';
    ```

    ```terminal title="Example output"
    UPDATE 1
    ```

6. Enter the following to command to ensure that the `password_hash` has been updated:

    ```terminal
    quay=> select * from public.user;
    ```

    ```terminal title="Example output"
    id | uuid | username | password_hash | email | verified | stripe_id | organization | robot | invoice_email | invalid_login_attempts | last_invalid_login |removed_tag_expiration_s | enabled | invoice_email_address | company | family_name | given_name | location | maximum_queued_builds_count | creation_date | last_accessed
    ----+--------------------------------------+-----------+--------------------------------------------------------------+-----------------------+---
    -------+-----------+--------------+-------+---------------+------------------------+----------------------------+--------------------------+------
    ---+-----------------------+---------+-------------+------------+----------+-----------------------------+----------------------------+-----------
    1 | 73f04ef6-19ba-41d3-b14d-f2f1eed94a4a | quayadmin | $2b$12$T8pkgtOoys3G5ut7FV1She6vXlYgU.6TeoGmbbAVQtN8X8ch4knKm | quayadmin@example.com | t | | f | f | f | 0 | 2023-02-23 07:54:39.116485 | 1209600 | t | | | | | | | 2023-02-23 07:54:39.116492
    ```

7. Log in to your Project Quay deployment using the new password:

    ```terminal
    $ sudo podman login -u quayadmin -p newpass1234 http://quay-server.example.com --tls-verify=false
    ```

    ```terminal title="Example output"
    Login Succeeded!
    ```

#### Reset superuser passwords on the Project Quay Operator { #resetting-superuser-password-on-operator }

To reset the superuser password on your Project Quay Operator deployment, you can generate a bcrypt-hashed password with Python, log in to the PostgreSQL database with `oc rsh` and `psql`, and update the user table with the new hashed password.

**Prerequisites**

- You have created a Project Quay superuser.
- You have installed Python 3.9.
- You have installed the `pip` package manager for Python.
- You have installed the `bcrypt` package for `pip`.

**Procedure**

1. Log in to your Project Quay deployment.

2. On the OpenShift Container Platform UI, navigate to **Workloads** → **Secrets**.

3. Select the namespace for your Project Quay deployment, for example, `Project quay`.

4. Locate and store the PostgreSQL database credentials.

5. Generate a secure, hashed password using the `bcrypt` package in Python 3.9 by entering the following command:

    ```terminal
    $ python3.9 -c 'import bcrypt; print(bcrypt.hashpw(b"newpass1234", bcrypt.gensalt(12)).decode("utf-8"))'
    ```

    ```terminal title="Example output"
    $2b$12$zoilcTG6XQeAoVuDuIZH0..UpvQEZcKh3V6puksQJaUQupHgJ4.4y
    ```

6. On the CLI, log in to the database, for example:

    ```terminal
    $ oc rsh quayuser-quay-quay-database-669c8998f-v9qsl
    ```

7. Enter the following command to open a connection to the `quay` PostgreSQL database server, specifying the database, username, and host address:

    ```terminal
    sh-4.4$ psql -U quayuser-quay-quay-database -d quayuser-quay-quay-database -W
    ```

8. Enter the following command to connect to the default database for the current user:

    ```terminal
    quay=> \c
    ```

9. Update the `password_hash` of the superuser admin who lost their password:

    ```terminal
    quay=> UPDATE public.user SET password_hash = '$2b$12$zoilcTG6XQeAoVuDuIZH0..UpvQEZcKh3V6puksQJaUQupHgJ4.4y' where username = 'quayadmin';
    ```

10. Enter the following to command to ensure that the `password_hash` has been updated:

    ```terminal
    quay=> select * from public.user;
    ```

    ```terminal title="Example output"
    id | uuid | username | password_hash | email | verified | stripe_id | organization | robot | invoice_email | invalid_login_attempts | last_invalid_login |removed_tag_expiration_s | enabled | invoice_email_address | company | family_name | given_name | location | maximum_queued_builds_count | creation_date | last_accessed
    ----+--------------------------------------+-----------+--------------------------------------------------------------+-----------------------+---
    -------+-----------+--------------+-------+---------------+------------------------+----------------------------+--------------------------+------
    ---+-----------------------+---------+-------------+------------+----------+-----------------------------+----------------------------+-----------
    1 | 73f04ef6-19ba-41d3-b14d-f2f1eed94a4a | quayadmin | $2b$12$zoilcTG6XQeAoVuDuIZH0..UpvQEZcKh3V6puksQJaUQupHgJ4.4y | quayadmin@example.com | t | | f | f | f | 0 | 2023-02-23 07:54:39.116485 | 1209600 | t | | | | | | | 2023-02-23 07:54:39.116492
    ```

11. Navigate to your Project Quay UI on OpenShift Container Platform and log in using the new credentials.

**Additional resources**

- [Resetting Superuser Password for Quay](https://access.redhat.com/solutions/6964805)

### Troubleshooting Project Quay authentication { #authentication-troubleshooting }

Authentication and authorization secure access to Project Quay and safeguard container images, verify identities, and enforce access controls.

The following authentication methods are supported by Project Quay:

- **Username and password**. Users can authentication by providing their username and password, which are validated against the user database configured in Project Quay. This traditional method requires users to enter their credentials to gain access.
- **OAuth**. Project Quay supports OAuth authentication, which allows users to authenticate using their credentials from third party services like Google, GitHub, or Keycloak. OAuth enables a seamless and federated login experience, eliminating the need for separate account creation and simplifying user management.
- **OIDC**. OpenID Connect enables single sign-on (SSO) capabilities and integration with enterprise identity providers. With OpenID Connect, users can authenticate using their existing organizational credentials, providing a unified authentication experience across various systems and applications.
- **Token-based authentication**. Users can obtain unique tokens that grant access to specific resources within Project Quay. Tokens can be obtained through various means, such as OAuth or by generating API tokens within the Project Quay user interface. Token-based authentication is often used for automated or programmatic access to the registry.
- **External identity provider**. Project Quay can integrate with external identity providers, such as LDAP or AzureAD, for authentication purposes. This integration allows organizations to use their existing identity management infrastructure, enabling centralized user authentication and reducing the need for separate user databases.

#### Troubleshoot Project Quay authentication and authorization issues for specific users { #authentication-troubleshooting-issues }

To troubleshoot Project Quay authentication and authorization issues for specific users, you can exec into the Project Quay pod or container and query the `federatedlogin` and `user` tables to verify user records.

**Procedure**

1. Exec into the Project Quay pod or container. For more information, see "Interacting with the Project Quay database".

2. Enter the following command to show all users for external authentication:

    ```terminal
    quay=# select * from federatedlogin;
    ```

    ```terminal title="Example output"
    id | user_id | service_id |                service_ident                |               metadata_json               
    ----+---------+------------+---------------------------------------------+-------------------------------------------
    1 |       1 |          3 | testuser0                                   | {}
    2 |       1 |          8 | PK7Zpg2Yu2AnfUKG15hKNXqOXirqUog6G-oE7OgzSWc | {"service_username": "live.com#testuser0"}
    3 |       2 |          3 | testuser1                                    | {}
    4 |       2 |          4 | 110875797246250333431                       | {"service_username": "testuser1"}
    5 |       3 |          3 | testuser2                                    | {}
    6 |       3 |          1 | 26310880                                    | {"service_username": "testuser2"}
    (6 rows)
    ```

3. Verify that the users are inserted into the `user` table:

    ```terminal
    quay=# select username, email from "user";
    ```

    ```terminal title="Example output"
    username  |        email         
    -----------+----------------------
    testuser0 | testuser0@outlook.com
    testuser1  | testuser1@gmail.com
    testuser2  | testuser2@redhat.com
    (3 rows)
    ```

#### Interact with the Project Quay database { #interact-with-database }

To interact with the Project Quay PostgreSQL database and troubleshoot authorization or authentication issues, you can exec into the database using `oc exec` for Project Quay on OpenShift Container Platform or `podman exec` for standalone, then enter the PostgreSQL shell with `psql`.

!!! warning

    Interacting with the PostgreSQL database is potentially destructive. Red Hat recommends that you perform the following procedure with a Project Quay Support Specialist.

!!! note

    Interacting with the PostgreSQL database can also be used to troubleshoot authorization and authentication issues.

**Procedure**

1. Exec into the Project Quay database.

    1. Enter the following commands to exec into the Project Quay database pod on OpenShift Container Platform:

        ```terminal
        $ oc exec -it <quay_database_pod> -- psql
        ```

    2. Enter the following command to exec into the Project Quay database on a standalone deployment:

        ```terminal
        $ sudo podman exec -it <quay_container_name> /bin/bash
        ```

2. Enter the PostgreSQL shell.

    !!! warning

        Interacting with the PostgreSQL database is potentially destructive. Red Hat recommends that you perform the following procedure with a Project Quay Support Specialist.

    1. If you are using the Project Quay Operator, enter the following command to enter the PostgreSQL shell:

        ```terminal
        $ oc rsh <quay_pod_name> psql -U your_username -d your_database_name
        ```

    2. If you are on a standalone Project Quay deployment, enter the following command to enter the PostgreSQL shell:

        ```terminal
        bash-4.4$ psql -U your_username -d your_database_name
        ```

#### Troubleshoot crashloopbackoff states { #troubleshooting-crashloop-backoff-state }

To troubleshoot `crashloopbackoff` states for your Project Quay deployment and restore pods or containers, you can scale down the Quay Operator and database, then edit the database deployment as needed.

**Procedure**

1. If your container or pod is in a `crashloopbackoff` state, you can enter the following commands.

    1. Enter the following command to scale down the Project Quay Operator:

        ```terminal
        $ oc scale deployment/quay-operator.v3.8.z  --replicas=0
        ```

        ```terminal title="Example output"
        deployment.apps/quay-operator.v3.8.z scaled
        ```

    2. Enter the following command to scale down the Project Quay database:

        ```terminal
        $ oc scale deployment/<quay_database> --replicas=0
        ```

        ```terminal title="Example output"
        deployment.apps/<quay_database> scaled
        ```

    3. Enter the following command to edit the Project Quay database:

        !!! warning

            Interacting with the PostgreSQL database is potentially destructive. Red Hat recommends that you perform the following procedure with a Project Quay Support Specialist.

        ```terminal
        $ oc edit deployment <quay_database> 
        ```

        ```yaml
        ...
         template:
           metadata:
             creationTimestamp: null
             labels:
               quay-component: <quay_database>
               quay-operator/quayregistry: quay-operator.v3.8.z
           spec:
             containers:
             - env:
               - name: POSTGRESQL_USER
                 value: postgres
               - name: POSTGRESQL_DATABASE
                 value: postgres
               - name: POSTGRESQL_PASSWORD
                 value: postgres
               - name: POSTGRESQL_ADMIN_PASSWORD
                 value: postgres
               - name: POSTGRESQL_MAX_CONNECTIONS
                 value: "1000"
               image: registry.redhat.io/rhel8/postgresql-10@sha256:a52ad402458ec8ef3f275972c6ebed05ad64398f884404b9bb8e3010c5c95291
               imagePullPolicy: IfNotPresent
               name: postgres
               command: ["/bin/bash", "-c", "sleep 86400"]
        ...
        ```

        - Add the `command: ["/bin/bash", "-c", "sleep 86400"]` line in the same indentation.

            ```terminal title="Example output"
            deployment.apps/<quay_database> edited
            ```

    4. Execute the following command inside of your `<quay_database>`:

        ```terminal
        $ oc exec -it <quay_database> -- cat /var/lib/pgsql/data/userdata/postgresql/logs/* /path/to/desired_directory_on_host
        ```

#### Check the connectivity between Project Quay and the database pod { #connectivity-networking }

To check the connectivity between your Project Quay instance and the database pod and troubleshoot connection issues, you can use `oc exec` for Operator deployments or `podman exec` for standalone deployments.

**Procedure**

1. Check the connectivity between Project Quay and the database pod.

    1. If you are using the Project Quay Operator on OpenShift Container Platform, enter the following command:

        ```terminal
        $ oc exec -it _quay_pod_name_ -- curl -v telnet://<database_pod_name>:5432
        ```

    2. If you are using a standalone deployment of Project Quay, enter the following command:

        ```terminal
        $ podman exec -it <quay_container_name >curl -v telnet://<database_container_name>:5432
        ```

#### Check resource allocation { #check-resource-allocation }

To check resource allocation for your Project Quay deployment and monitor disk, CPU, and memory usage, you can use `oc exec` or `podman exec` for disk usage and `oc adm top pods` or `podman stats` for other resources.

**Procedure**

1. Obtain a list of running containers.

2. Monitor disk usage of your Project Quay deployment.

    1. If you are using the Project Quay Operator on OpenShift Container Platform, enter the following command:

        ```terminal
        $ oc exec -it <quay_database_pod_name> -- df -ah 
        ```

    2. If you are using a standalone deployment of Project Quay, enter the following command:

        ```terminal
        $ podman exec -it <quay_database_conatiner_name> df -ah 
        ```

3. Monitor other resource usage.

    1. Enter the following command to check resource allocation on a Project Quay Operator deployment:

        ```terminal
        $ oc adm top pods
        ```

    2. Enter the following command to check the status of a specific pod on a standalone deployment of Project Quay:

        ```terminal
        $ podman pod stats <pod_name>
        ```

    3. Enter the following command to check the status of a specific container on a standalone deployment of Project Quay:

        ```terminal
        $ podman stats <container_name>
        ```

        The following information is returned:

        - **CPU %**. The percentage of CPU usage by the container since the last measurement. This value represents the container’s share of the available CPU resources.
        - **MEM USAGE / LIMIT**. The current memory usage of the container followed by its memory limit. The values are displayed in the format `current_usage / memory_limit`. For example, `300.4MiB / 7.795GiB` indicates that the container is currently using 300.4 megabytes of memory out of a limit of 7.795 gigabytes.
        - **MEM %**. The percentage of memory usage by the container in relation to its memory limit.
        - **NET I/O**. The network I/O (input/output) statistics of the container. It displays the amount of data transmitted and received by the container over the network. The values are displayed in the format: `transmitted_bytes / received_bytes`.
        - **BLOCK I/O**. The block I/O (input/output) statistics of the container. It represents the amount of data read from and written to the block devices (for example, disks) used by the container. The values are displayed in the format `read_bytes / written_bytes`.

### Troubleshooting Project Quay object storage { #storage-troubleshooting }

To troubleshoot Project Quay object storage and resolve issues with container image storage, you can use the procedures in this section. Object storage manages data as discrete units called objects, each with a unique identifier and metadata.

Unlike traditional file systems that organize data into hierarchical directories and files, object storage treats data as independent entities. Each object contains the data itself, along with metadata that describes the object and enables efficient retrieval.

Project Quay uses object storage as the underlying storage mechanism for storing and managing container images. It stores container images as individual objects. Each container image is treated as an object, with its own unique identifier and associated metadata.

#### Troubleshoot Project Quay object storage issues { #storage-troubleshooting-issues }

To troubleshoot Project Quay object storage issues, you can check the `QuayRegistry` CR and `config.yaml` file, verify supported storage and network connectivity, enable debug mode, and test storage access outside Quay.

**Procedure**

- Enter the following command to see what object storage is used:

    ```terminal
    $ oc get quayregistry quay-registry-name -o yaml   
    ```

- Ensure that the object storage you are using is officially supported by Project Quay by checking the tested integrations page.

- Enable debug mode.

- Check your object storage configuration in your `config.yaml` file. Ensure that the configuration is accurate and matches the settings provided by your object storage provider. You can check information like access credentials, endpoint URLs, bucket and container names, and other relevant configuration parameters.

- Ensure that Project Quay has network connectivity to the object storage endpoint. Check the network configurations to ensure that no restrictions block communication between Project Quay and the object storage endpoint.

- If `FEATURE_STORAGE_PROXY` is enabled in your `config.yaml` file, check to see if its download URL is accessible. This can be found in the Project Quay debug logs. For example:

    ```terminal
    $ curl -vvv "https://QUAY_HOSTNAME/_storage_proxy/dhaWZKRjlyO......Kuhc=/https/quay.hostname.com/quay-test/datastorage/registry/sha256/0e/0e1d17a1687fa270ba4f52a85c0f0e7958e13d3ded5123c3851a8031a9e55681?AWSAccessKeyId=xxxx&Signature=xxxxxx4%3D&Expires=1676066703"
    ```

- Try access the object storage service outside of Project Quay to determine if the issue is specific to your deployment, or the underlying object storage. You can use command line tools like `aws`, `gsutil`, or `s3cmd` provided by the object storage provider to perform basic operations like listing buckets, containers, or uploading and downloading objects. This might help you isolate the problem.

**Additional resources**

- [Tested integrations](https://access.redhat.com/articles/4067991)
- [Running Project Quay in debug mode](#running-quay-debug-mode-intro)

## Geo-replication { #georepl-intro }

Geo-replication connects multiple geographically distributed Project Quay deployments so that clients use them as a single registry. Standalone and Operator-based deployments support geo-replication.

With geo-replication, regions share one database and one Redis instance while each region keeps local object storage. Clients push and pull through a common entrypoint, typically a global load balancer, and blob data replicates asynchronously between storage backends.

### Troubleshooting geo-replication for Project Quay { #geo-repl-troubleshooting-issues }

To troubleshoot geo-replication for Project Quay and resolve replication issues, you can use the procedures in the following sections. These procedures enable you to identify and fix problems with geo-replication deployments.

#### Check data replication in backend buckets { #check-data-replication }

To ensure that your Project Quay data is properly replicated in all backend buckets, you can use the `aws CLI` to list objects in the bucket. Run `aws s3 ls` with `--recursive`, `--human-readable`, and `--summarize` to verify replication.

**Prerequisites**

- You have installed the `aws` CLI.

**Procedure**

1. Enter the following command to ensure that your data is replicated in all backend buckets:

    ```terminal
    $ aws --profile quay_prod_s3 --endpoint=http://10.0.x.x:port s3 ls ocp-quay --recursive --human-readable --summarize
    ```

    ```terminal title="Example output"
    Total Objects: 17996
    Total Size: 514.4 GiB
    ```

#### Checking the status of your backend storage { #check-backend-storage-running }

To check the status of your Project Quay backend storage and verify access, you can use provider dashboards and CLIs for AWS, GCS, NooBaa, ODF, Ceph, Azure, or OpenStack Swift. Ensure all Project Quay instances have access to all S3 storage backends.

- **Amazon Web Service Storage (AWS)**. Check the AWS S3 service health status on the AWS Service Health Dashboard. Validate your access to S3 by listing objects in a known bucket using the `aws` CLI or SDKs.
- **Google Cloud Storage (GCS)**. Check the Google Cloud Status Dashboard for the status of the GCS service. Verify your access to GCS by listing objects in a known bucket using the Google Cloud SDK or GCS client libraries.
- **NooBaa**. Check the NooBaa management console or administrative interface for any health or status indicators. Ensure that the NooBaa services and related components are running and accessible. Verify access to NooBaa by listing objects in a known bucket using the NooBaa CLI or SDK.
- **Red Hat OpenShift Data Foundation**. Check the OpenShift Container Platform Console or management interface for the status of the Red Hat OpenShift Data Foundation components. Verify the availability of Red Hat OpenShift Data Foundation S3 interface and services. Ensure that the Red Hat OpenShift Data Foundation services are running and accessible. Validate access to Red Hat OpenShift Data Foundation S3 by listing objects in a known bucket using the appropriate S3-compatible SDK or CLI.
- **Ceph**. Check the status of Ceph services, including Ceph monitors, OSDs, and RGWs. Validate that the Ceph cluster is healthy and operational. Verify access to Ceph object storage by listing objects in a known bucket using the appropriate Ceph object storage API or CLI.
- **Azure Blob Storage**. Check the Azure Status Dashboard to see the health status of the Azure Blob Storage service. Validate your access to Azure Blob Storage by listing containers or objects using the Azure CLI or Azure SDKs.
- **OpenStack Swift**. Check the OpenStack Status page to verify the status of the OpenStack Swift service. Ensure that the Swift services, like the proxy server, container servers, object servers, are running and accessible. Validate your access to Swift by listing containers or objects using the appropriate Swift CLI or SDK.

After checking the status of your backend storage, ensure that all Project Quay instances have access to all s3 storage backends.

**Additional resources**

- [AWS Service Health Dashboard](https://health.aws.amazon.com/health/status)
- [Google Cloud Status Dashboard](https://status.cloud.google.com/)
- [Azure Status Dashboard](https://azure.status.microsoft/en-us/status)
- [OpenStack Status](https://www.ibm.com/docs/ro/cmwo/4.3.0.0?topic=services-checking-status)

## Repository mirroring { #arch-mirroring-intro }

With repository mirroring in Project Quay, you can copy images from an external registry into your cluster. You sync by repository or organization name and tag, set intervals, and filter architectures.

From a Project Quay registry with mirroring enabled, you can:

- Choose a repository or organization from an external registry to mirror
- Add credentials to access the external registry
- Identify specific container image repository or organization names and tags to sync
- Set intervals at which a repository or organization is synced
- Check the current state of synchronization
- Filter the architectures that are mirrored

Repository mirroring suits distinct registries that must share selected upstream content. You can configure mirroring in the Project Quay configuration file or by using the Project Quay API when you are ready to implement it.

### Verifying authentication and permissions  { #repo-mirroring-troubleshooting-issues }

To verify authentication and permissions for Project Quay repository mirroring and resolve mirroring issues, you can ensure credentials have the necessary access on source and destination instances.

On the Project Quay UI, check the following settings:

- The access control settings. Ensure that the user or service account performing the mirroring operation has the required privileges.
- The permissions of your robot account on the Project Quay registry.

### Clair security scanner { #clair-vulnerability-scanner }

Clair is a vulnerability scanner that analyzes container image layers and reports security issues from upstream CVE databases in Project Quay. You can use these reports to identify vulnerabilities that affect image content.

Clair v4 (Clair) leverages static code analyses for parsing image content and reporting vulnerabilities affecting the content. Quay.io includes Clair, enables it automatically, and the Project Quay development team manages it.

For Quay.io users, images are automatically indexed after they are pushed to your repository. Reports are then fetched from Clair, which matches images against its CVE database to report security information. This process happens automatically on Quay.io, and manual rescans are not required.

For standalone or Operator-based deployments of Project Quay, Clair can be deployed and scaled separately. Configuration fields for Clair are documented in the Clair configuration overview. Red Hat removes this chapter in a future version of Project Quay.

**Additional resources**

- [Vulnerability reporting with Clair on Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index)
- [Clair configuration overview](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index#config-fields-overview)

#### Troubleshooting Clair issue { #clair-troubleshooting-issues }

To troubleshoot Clair vulnerability scanning in Project Quay and resolve scan issues, you can verify image compatibility, allowlist Clair updaters when using a proxy, check the Clair config.yaml, and inspect image metadata.

##### Verifying image compatibility { #verify-image-compatibility }

If you are using Clair, ensure that Clair supports the images you are trying to scan. Clair has certain requirements and does not support all image formats or configurations.

##### Allowlisting Clair updaters { #allowlist-clair-updaters }

If you are using Clair behind a proxy configuration, you must allowlist the updaters in your proxy or firewall configuration.

##### Checking Clair configuration { #checking-clair-configuration }

Check your Clair `config.yaml` file to ensure that no misconfigurations or inconsistencies could lead to issues.

##### Inspect image metadata { #inspect-image-metadata }

In some cases, you might receive an **Unsupported** message. This might indicate that the scanner is unable to extract the necessary metadata from the image. Check if the image metadata is properly formatted and accessible.

**Additional resources**

- [Clair vulnerability databases](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index#clair-updaters)
- [Clair updater URLs](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index#clair-updater-urls)
- [Clair configuration overview](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/vulnerability_reporting_with_clair_on_red_hat_quay/index#config-fields-overview)

**Additional resources**

- [Troubleshooting Clair](https://access.redhat.com/articles/7018077)
