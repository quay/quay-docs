---
title: Deploy Project Quay - High Availability
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Deploy Project Quay - High Availability { #deploy-quay-ha }

To deploy a high availability, enterprise-quality Project Quay registry, you can configure load balancing, a PostgreSQL database, Ceph object storage, Redis, and multiple registry nodes.

!!! warning

    The Project Quay configuration tool is unsupported for standalone high availability deployments. Create and maintain the `config.yaml` file manually, as described in this guide.

## Project Quay core components { #poc-overview }

Project Quay deployments include internal services and external dependencies such as a database, Redis, and object storage. Use this overview when you plan a proof of concept or high availability installation.

### Architecture { #poc-architecture }

Project Quay includes several core components, both internal and external.

For a fuller architectural breakdown, see the Project Quay architecture guide in *Additional resources*.

### Internal components { #poc-internal-components }

Project Quay includes the following internal components:

- **Quay (container registry)**. Runs the `Quay` container as a service, consisting of several components in the pod.
- **Clair**. Scans container images for vulnerabilities and suggests fixes.

### External components { #poc-external-components }

Project Quay includes the following external components:

- **Database**. Used by Project Quay as its primary metadata storage. Note that this is not for image storage.

- **Redis (key-value store)**. Stores live builder logs and the Project Quay tutorial. Also includes the locking mechanism that is required for garbage collection.

- **Cloud storage**. For supported deployments, one of the following storage types must be used:

    - **Public cloud storage**. In public cloud environments, you should use the cloud provider’s object storage, such as Amazon Web Services Amazon S3 or Google Cloud Google Cloud Storage.
    - **Private cloud storage**. In private clouds, an S3 or Swift compliant Object Store is needed, such as Ceph RADOS, or OpenStack Swift.

    !!! warning

        Do not use "Locally mounted directory" Storage Engine for any production configurations. Mounted NFS volumes are not supported. Local storage is meant for Project Quay test-only installations.

**Additional resources**

- [Project Quay architecture guide](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/red_hat_quay_architecture/index)

## Preparing hosts for a high availability deployment { #preparing-for-quay-ha }

To prepare for a high availability Project Quay deployment, you need compatible database, object storage, load balancer, and RHEL systems that meet the sizing requirements in this guide.

!!! warning

    The Project Quay configuration tool is unsupported for standalone high availability deployments. Create and maintain the `config.yaml` file manually, as described in this guide. For a full list of configuration fields, see *Additional resources*.

!!! note

    This procedure presents guidance on how to set up a highly available, production-quality deployment of Project Quay.

### Prerequisites { #prerequisites-quay-ha }

Here are a few things you need to know before you begin the Project Quay high availability deployment:

- Either Postgres or MySQL can be used to provide the database service. Postgres was chosen here as the database because it includes the features needed to support Clair security scanning. Other options include:

    - Crunchy Data PostgreSQL Operator: Although not supported directly by Red Hat, the Postgres Operator is available from Crunchy Data for use with Project Quay. If you take this route, you should have a support contract with Crunchy Data and work directly with them for usage guidance or issues relating to the operator and their database.
    - If your organization already has a high-availability (HA) database, you can use that database with Project Quay. See the Project Quay Support Policy for details on support for third-party databases and other components.

- Ceph Object Gateway (also called RADOS Gateway) is one example of a product that can provide the object storage needed by Project Quay. If you want your Project Quay setup to do geo-replication, Ceph Object Gateway or other supported object storage is required. For cloud installations, you can use any of the following cloud object storage:

    - Amazon S3 (see *Additional resources* for details on configuring an S3 bucket policy for Quay)
    - Azure Blob Storage
    - Google Cloud Storage
    - Ceph Object Gateway
    - OpenStack Swift
    - CloudFront + S3
    - NooBaa S3 Storage

- The haproxy server is used in this example, although you can use any proxy service that works for your environment.

- Number of systems: This procedure uses seven systems (physical or virtual) that are assigned with the following tasks:

    - **A: db01: Load balancer and database**: Runs the haproxy load balancer and a Postgres database. Note that these components are not themselves highly available, but are used to indicate how you might set up your own load balancer or production database.
    - **B: quay01, quay02, quay03: Quay and Redis**: Three (or more) systems are assigned to run the Quay and Redis services.
    - **C: ceph01, ceph02, ceph03, ceph04, ceph05: Ceph**: Three (or more) systems provide the Ceph service, for storage. If you are deploying to a cloud, you can use the cloud storage features described earlier. This procedure employs an additional system for Ansible (ceph05) and one for a Ceph Object Gateway (ceph04).

Each system should have the following attributes:

- **Red Hat Enterprise Linux (RHEL)** 8: Obtain the latest Red Hat Enterprise Linux 8 server media from the Downloads page and follow the installation instructions available in the Red Hat Enterprise Linux 9 product documentation.

    - **Valid Red Hat Subscription**: Configure a valid Red Hat Enterprise Linux 8 server subscription.
    - **CPUs**: Two or more virtual CPUs
    - **RAM**: 4GB for each A and B system; 8GB for each C system
    - **Disk space**:  About 20GB of disk space for each A and B system (10GB for the operating system and 10GB for docker storage).  At least 30GB of disk space for C systems (or more depending on required container storage).

### Using podman { #using-podman-quay-ha }

This document uses podman for creating and deploying containers. If you do not have podman available on your system, you should be able to use the equivalent docker commands. For more information on podman and related technologies, see *Additional resources*.

!!! note

    Production quality deployments of Project Quay generally use Podman. Docker has not been tested with Project Quay 5, and will be deprecated in a future release.

**Additional resources**

- [Configure Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index)
- [Postgres Operator](https://access.crunchydata.com/documentation/postgres-operator/latest/)
- [Crunchy Data](https://www.crunchydata.com/)
- [Project Quay Support Policy](https://access.redhat.com/support/policy/updates/rhquay/policies)
- [S3 IAM Bucket Policy](https://access.redhat.com/solutions/3680151)
- [Red Hat Enterprise Linux Downloads](https://access.redhat.com/downloads/content/479/ver=/rhel---9/9.0/x86_64/product-software)
- [Product Documentation for Red Hat Enterprise Linux 9](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/9/)
- [Building, running, and managing Linux containers on Red Hat Enterprise Linux 8](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html-single/building_running_and_managing_containers/index)

## Set up the HAProxy load balancer and the PostgreSQL database { #setting-up-load-balancer-database }

To configure the HAProxy load balancer and PostgreSQL database for Project Quay, you can configure HAProxy front ends, open required ports, and deploy a PostgreSQL container with the `pg_trgm` extension.

**Prerequisites**

- You have installed the Podman or Docker CLI.

**Procedure**

1. On the first two systems, `q01` and `q02`, install the HAProxy load balancer and the PostgreSQL database. This configures HAProxy as the access point and load balancer for the following services running on other systems:

    - Project Quay (ports 80 and 443 on B systems)
    - Redis (port 6379 on B systems)
    - RADOS (port 7480 on C systems)

2. Open all HAProxy ports in SELinux and selected HAProxy ports in the firewall:

    ```terminal
    # setsebool -P haproxy_connect_any=on
    # firewall-cmd --permanent --zone=public --add-port=6379/tcp --add-port=7480/tcp
    success
    # firewall-cmd --reload
    success
    ```

3. Configure the `/etc/haproxy/haproxy.cfg` to point to the systems and ports providing the Project Quay, Redis and Ceph RADOS services. The following are examples of defaults and added frontend and backend settings:

    ```
    #---------------------------------------------------------------------
    # common defaults that all the 'listen' and 'backend' sections will
    # use if not designated in their block
    #---------------------------------------------------------------------
    defaults
        mode                    tcp
        log                     global
        option                  httplog
        option                  dontlognull
        option http-server-close
        option forwardfor       except 127.0.0.0/8
        option                  redispatch
        retries                 3
        timeout http-request    10s
        timeout queue           1m
        timeout connect         10s
        timeout client          1m
        timeout server          1m
        timeout http-keep-alive 10s
        timeout check           10s
        maxconn                 3000

    #---------------------------------------------------------------------
    # main frontend which proxys to the backends
    #---------------------------------------------------------------------

    frontend  fe_http *:80
        default_backend             be_http
    frontend  fe_https *:443
        default_backend             be_https
    frontend fe_redis *:6379
       default_backend              be_redis
    frontend  fe_rdgw *:7480
        default_backend             be_rdgw
    backend be_http
        balance     roundrobin
        server quay01 quay01:80 check
        server quay02 quay02:80 check
        server quay03 quay03:80 check
    backend be_https
        balance     roundrobin
        server quay01 quay01:443 check
        server quay02 quay02:443 check
        server quay03 quay03:443 check
    backend be_rdgw
        balance     roundrobin
        server ceph01 ceph01:7480 check
        server ceph02 ceph02:7480 check
        server ceph03 ceph03:7480 check
    backend be_redis
    server quay01 quay01:6379 check inter 1s
    server quay02 quay02:6379 check inter 1s
    server quay03 quay03:6379 check inter 1s
    ```

    After the new `haproxy.cfg` file is in place, restart the HAProxy service by entering the following command:

    ```terminal
    # systemctl restart haproxy
    ```

4. Create a folder for the PostgreSQL database by entering the following command:

    ```terminal
    $ mkdir -p /var/lib/pgsql/data
    ```

5. Set the following permissions for the `/var/lib/pgsql/data` folder:

    ```terminal
    $ chmod 777 /var/lib/pgsql/data
    ```

6. Enter the following command to start the PostgreSQL database:

    ```terminal
    $ sudo podman run -d --name postgresql_database \
        -v /var/lib/pgsql/data:/var/lib/pgsql/data:Z  \
        -e POSTGRESQL_USER=quayuser -e POSTGRESQL_PASSWORD=quaypass \
        -e POSTGRESQL_DATABASE=quaydb -p 5432:5432 \
        registry.redhat.io/rhel8/postgresql-13:1-109
    ```

    !!! note

        Data from the container will be stored on the host system in the `/var/lib/pgsql/data` directory.

7. List the available extensions by entering the following command:

    ```terminal
    $ sudo podman exec -it postgresql_database /bin/bash -c 'echo "SELECT * FROM pg_available_extensions" | /opt/rh/rh-postgresql96/root/usr/bin/psql'
    ```

    ```terminal title="Example output"
       name    | default_version | installed_version |           comment
    -----------+-----------------+-------------------+----------------------------------------
     adminpack | 1.0             |                   | administrative functions for PostgreSQL
    ...
    ```

8. Create the `pg_trgm` extension by entering the following command:

    ```terminal
    $ sudo podman exec -it postgresql_database /bin/bash -c 'echo "CREATE EXTENSION IF NOT EXISTS pg_trgm;" | /opt/rh/rh-postgresql96/root/usr/bin/psql -d quaydb'
    ```

9. Confirm that the `pg_trgm` has been created by entering the following command:

    ```terminal
    $ sudo podman exec -it postgresql_database /bin/bash -c 'echo "SELECT * FROM pg_extension" | /opt/rh/rh-postgresql96/root/usr/bin/psql'
    ```

    ```terminal title="Example output"
     extname | extowner | extnamespace | extrelocatable | extversion | extconfig | extcondition
    ---------+----------+--------------+----------------+------------+-----------+--------------
     plpgsql |       10 |           11 | f              | 1.0        |           |
     pg_trgm |       10 |         2200 | t              | 1.3        |           |
    (2 rows)
    ```

10. Alter the privileges of the Postgres user `quayuser` and grant them the `superuser` role to give the user unrestricted access to the database:

    ```terminal
    $ sudo podman exec -it postgresql_database /bin/bash -c 'echo "ALTER USER quayuser WITH SUPERUSER;" | /opt/rh/rh-postgresql96/root/usr/bin/psql'
    ```

    ```terminal title="Example output"
    ALTER ROLE
    ```

11. If you have a firewalld service active on your system, run the following commands to make the PostgreSQL port available through the firewall:

    ```terminal
    # firewall-cmd --permanent --zone=trusted --add-port=5432/tcp
    ```

    ```terminal
    # firewall-cmd --reload
    ```

12. Optional. If you do not have the `postgres` CLI package installed, install it by entering the following command:

    ```terminal
    # yum install postgresql -y
    ```

13. Use the `psql` command to test connectivity to the PostgreSQL database.

    !!! note

        To verify that you can access the service remotely, run the following command on a remote system.

    ```
    # psql -h localhost quaydb quayuser
    ```

    ```terminal title="Example output"
    Password for user test:
    psql (9.2.23, server 9.6.5)
    WARNING: psql version 9.2, server version 9.6.
             Some psql features might not work.
    Type "help" for help.

    test=> \q
    ```

## Setting up Ceph object storage { #set-up-ceph }

To provide object storage for Project Quay, you can install a multi-node Ceph cluster and configure a Ceph Object Gateway for registry image data.

For this Project Quay configuration, we create a three-node Ceph cluster, with several other supporting nodes, as follows:

- ceph01, ceph02, and ceph03 - Ceph Monitor, Ceph Manager and Ceph OSD nodes
- ceph04 - Ceph RGW node
- ceph05 - Ceph Ansible administration node

For details on installing Ceph nodes, see *Additional resources*.

Once you have set up the Ceph storage cluster, create a Ceph Object Gateway (also referred to as a RADOS gateway). See *Additional resources* for details.

**Additional resources**

- [Installing Red Hat Ceph Storage on Red Hat Enterprise Linux](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux)
- [Installing the Ceph Object Gateway](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html/installation_guide_for_red_hat_enterprise_linux/deploying-red-hat-ceph-storage#installing-the-ceph-object-gateway)

### Install each Ceph node { #install-each-ceph-node }

To prepare Ceph nodes for a Project Quay deployment, you can verify prerequisites, configure OSD storage, install RHEL, and create an Ansible administration user on each node.

**Procedure**

1. Review prerequisites for setting up Ceph nodes in *Additional resources*. In particular:

    - Decide if you want to use RAID controllers on OSD nodes.
    - Decide if you want a separate cluster network for your Ceph network configuration.

2. Prepare OSD storage (ceph01, ceph02, and ceph03 only). Set up the OSD storage on the three OSD nodes (ceph01, ceph02, and ceph03). See OSD Ansible Settings in *Additional resources* for details on supported storage types that you will enter into your Ansible configuration later.  For this example, a single, unformatted block device (`/dev/sdb`), that is separate from the operating system, is configured on each of the OSD nodes. If you are installing on metal, you might want to add an extra hard drive to the machine for this purpose.

3. Install Red Hat Enterprise Linux Server edition, as described in *Additional resources*.

4. Register and subscribe each Ceph node as described in *Additional resources*. Here is how to subscribe to the necessary repos:

    ```terminal
    # subscription-manager repos --disable=*
    # subscription-manager repos --enable=rhel-7-server-rpms
    # subscription-manager repos --enable=rhel-7-server-extras-rpms
    # subscription-manager repos --enable=rhel-7-server-rhceph-3-mon-rpms
    # subscription-manager repos --enable=rhel-7-server-rhceph-3-osd-rpms
    # subscription-manager repos --enable=rhel-7-server-rhceph-3-tools-rpms
    ```

5. Create an ansible user with root privilege on each node. Choose any name you like. For example:

    ```terminal
    # USER_NAME=ansibleadmin
    # useradd $USER_NAME -c "Ansible administrator"
    # passwd $USER_NAME
    New password: *********
    Retype new password: *********
    # cat << EOF >/etc/sudoers.d/admin
    admin ALL = (root) NOPASSWD:ALL
    EOF
    # chmod 0440 /etc/sudoers.d/$USER_NAME
    ```

**Additional resources**

- [Requirements for Installing Red Hat Ceph Storage](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/index#requirements-for-installing-rhcs)
- [Considerations for using a RAID controller with OSD nodes](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/index#considerations-for-using-a-raid-controller-with-osd-nodes)
- [Verifying the network configuration for Red Hat Ceph Storage](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/index#verifying-the-network-configuration-for-red-hat-ceph-storage)
- [Installing a Red Hat Ceph Storage cluster](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/index#installing-a-red-hat-ceph-storage-cluster)
- [Red Hat Enterprise Linux 7 Installation Guide](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/7/html-single/installation_guide/)
- [Registering Red Hat Ceph Storage Nodes](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/#registering-red-hat-ceph-storage-nodes-to-cdn-and-attaching-subscriptions)

### Configure the Ceph Ansible node (ceph05) { #configure-ceph-ansible-node }

To deploy a Ceph cluster with Ansible, you can configure the ceph05 administration node, prepare inventory files, and run the ceph-ansible playbook against the monitor and OSD nodes.

Log into the Ceph Ansible node (ceph05) and configure it as follows. You will need the ceph01, ceph02, and ceph03 nodes to be running to complete these steps.

**Procedure**

1. In the Ansible user’s home directory create a directory to store temporary values created from the ceph-ansible playbook

    ```terminal
    # USER_NAME=ansibleadmin
    # sudo su - $USER_NAME
    [ansibleadmin@ceph05 ~]$ mkdir ~/ceph-ansible-keys
    ```

2. Enable password-less ssh for the ansible user. Run ssh-keygen on ceph05 (leave passphrase empty), then run and repeat ssh-copy-id to copy the public key to the Ansible user on ceph01, ceph02, and ceph03 systems:

    ```terminal
    # USER_NAME=ansibleadmin
    # sudo su - $USER_NAME
    [ansibleadmin@ceph05 ~]$ ssh-keygen
    [ansibleadmin@ceph05 ~]$ ssh-copy-id $USER_NAME@ceph01
    [ansibleadmin@ceph05 ~]$ ssh-copy-id $USER_NAME@ceph02
    [ansibleadmin@ceph05 ~]$ ssh-copy-id $USER_NAME@ceph03
    [ansibleadmin@ceph05 ~]$ exit
    #
    ```

3. Install the ceph-ansible package:

    ```terminal
    # yum install ceph-ansible
    ```

4. Create a symbolic between these two directories:

    ```terminal
    # ln -s /usr/share/ceph-ansible/group_vars \
        /etc/ansible/group_vars
    ```

5. Create copies of Ceph sample yml files to modify:

    ```terminal
    # cd /usr/share/ceph-ansible
    # cp group_vars/all.yml.sample group_vars/all.yml
    # cp group_vars/osds.yml.sample group_vars/osds.yml
    # cp site.yml.sample site.yml
    ```

6. Edit the copied group_vars/all.yml file. See General Ansible Settings in *Additional resources* for details. For example:

    ```yaml
    ceph_origin: repository
    ceph_repository: rhcs
    ceph_repository_type: cdn
    ceph_rhcs_version: 3
    monitor_interface: eth0
    public_network: 192.168.122.0/24
    ```

    Note that your network device and address range may differ.

7. Edit the copied `group_vars/osds.yml` file. See the OSD Ansible Settings in *Additional resources* for details. In this example, the second disk device (`/dev/sdb`) on each OSD node is used for both data and journal storage:

    ```yaml
    osd_scenario: collocated
    devices:
      - /dev/sdb
    dmcrypt: true
    osd_auto_discovery: false
    ```

8. Edit the `/etc/ansible/hosts` inventory file to identify the Ceph nodes as Ceph monitor, OSD and manager nodes. In this example, the storage devices are identified on each node as well:

    ```ini
    [mons]
    ceph01
    ceph02
    ceph03

    [osds]
    ceph01 devices="[ '/dev/sdb' ]"
    ceph02 devices="[ '/dev/sdb' ]"
    ceph03 devices="[ '/dev/sdb' ]"

    [mgrs]
    ceph01 devices="[ '/dev/sdb' ]"
    ceph02 devices="[ '/dev/sdb' ]"
    ceph03 devices="[ '/dev/sdb' ]"
    ```

9. Add this line to the `/etc/ansible/ansible.cfg` file, to save the output from each Ansible playbook run into your Ansible user’s home directory:

    ```ini
    retry_files_save_path = ~/
    ```

10. Check that Ansible can reach all the Ceph nodes you configured as your Ansible user:

    ```terminal
    # USER_NAME=ansibleadmin
    # sudo su - $USER_NAME
    [ansibleadmin@ceph05 ~]$ ansible all -m ping
    ceph01 | SUCCESS => {
        "changed": false,
        "ping": "pong"
    }
    ceph02 | SUCCESS => {
        "changed": false,
        "ping": "pong"
    }
    ceph03 | SUCCESS => {
        "changed": false,
        "ping": "pong"
    }
    [ansibleadmin@ceph05 ~]$
    ```

11. Run the ceph-ansible playbook (as your Ansible user):

    ```terminal
    [ansibleadmin@ceph05 ~]$ cd /usr/share/ceph-ansible/
    [ansibleadmin@ceph05 ~]$ ansible-playbook site.yml
    ```

    At this point, the Ansible playbook checks your Ceph nodes and configures them for the services you requested. If anything fails, make needed corrections and rerun the command.

12. Log into one of the three Ceph nodes (ceph01, ceph02, or ceph03) and check the health of the Ceph cluster:

    ```terminal
    # ceph health
    HEALTH_OK
    ```

13. On the same node, verify that monitoring is working using rados:

    ```terminal
    # ceph osd pool create test 8
    # echo 'Hello World!' > hello-world.txt
    # rados --pool test put hello-world hello-world.txt
    # rados --pool test get hello-world fetch.txt
    # cat fetch.txt
    Hello World!
    ```

**Additional resources**

- [Installing a Red Hat Ceph Storage cluster](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html-single/installation_guide_for_red_hat_enterprise_linux/index#installing-a-red-hat-ceph-storage-cluster)

### Installing the Ceph Object Gateway { #install-ceph-object-gateway }

To expose Ceph storage to Project Quay, you can install a Ceph Object Gateway on the RADOS gateway node and connect it to your Ceph cluster.

On the Ansible system (ceph05), configure a Ceph Object Gateway to your Ceph Storage cluster (which will ultimately run on ceph04). See *Additional resources* for details.

**Additional resources**

- [Installing the Ceph Object Gateway](https://access.redhat.com/documentation/en-us/red_hat_ceph_storage/3/html/installation_guide_for_red_hat_enterprise_linux/deploying-red-hat-ceph-storage#installing-the-ceph-object-gateway)

## Set up Redis { #set-up-redis }

To run Redis for Project Quay builder logs and locking, you can deploy the Redis container on each registry node and verify connectivity through the load balancer.

With Red Hat Enterprise Linux 8 server installed on each of the three Project Quay systems (quay01, quay02, and quay03), install and start the Redis service as follows:

**Procedure**

1. Run Redis as a container on each of the three quay0\* systems:

    ```terminal
    # mkdir -p /var/lib/redis
    # chmod 777 /var/lib/redis
    # sudo podman run -d -p 6379:6379 \
        -v /var/lib/redis:/var/lib/redis/data:Z \
        registry.redhat.io/rhel8/redis-5
    ```

2. Use the `telnet` command to test connectivity to the redis service. Type MONITOR (to begin monitoring the service) and QUIT to exit:

    ```terminal
    # yum install telnet -y
    # telnet 192.168.122.99 6379
    Trying 192.168.122.99...
    Connected to 192.168.122.99.
    Escape character is '^]'.
    MONITOR
    +OK
    +1525703165.754099 [0 172.17.0.1:43848] "PING"
    QUIT
    +OK
    Connection closed by foreign host.
    ```

    !!! note

        For more information on using `podman` and restarting containers, see "Using Podman."

## Configure Project Quay for high availability { #configuring-quay-ha }

To configure Project Quay for high availability, you can create a `config.yaml` file that defines database, Redis, storage, and registry settings before starting the registry containers.

**Prerequisites**

- You completed the load balancer, database, Ceph, and Redis setup procedures in this guide.
- You generated unique values for `SECRET_KEY` and `DATABASE_SECRET_KEY`. These values must remain consistent across all Project Quay nodes.

**Procedure**

1. On the first Project Quay node, for example `quay01`, create a directory for the configuration bundle:

    ```terminal
    # mkdir -p /mnt/quay/config
    ```

2. Create a `config.yaml` file in that directory. The following example shows the minimum fields for a high availability deployment that uses the PostgreSQL database, Redis, and Ceph Object Gateway resources from earlier procedures:

    ```yaml
    AUTHENTICATION_TYPE: Database
    PREFERRED_URL_SCHEME: https
    SERVER_HOSTNAME: quay.example.com
    SECRET_KEY: <secret_key_value>
    DATABASE_SECRET_KEY: <database_secret_key_value>
    SETUP_COMPLETE: true
    DB_URI: postgresql://quayuser:quaypass@db01:5432/quaydb
    BUILDLOGS_REDIS:
      host: db01
      port: 6379
    USER_EVENTS_REDIS:
      host: db01
      port: 6379
    DISTRIBUTED_STORAGE_CONFIG:
      radosGWStorage:
        - RadosGWStorage
        - access_key: <access_key>
          bucket_name: <bucket_name>
          hostname: db01
          is_secure: false
          port: '7480'
          secret_key: <secret_key>
          storage_path: /datastorage/registry
    DISTRIBUTED_STORAGE_PREFERENCE:
      - radosGWStorage
    DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
    SUPER_USERS:
      - quayadmin
    ```

    where:

    `SERVER_HOSTNAME`
    :   Specifies the hostname or IP address that clients use to reach the Project Quay service, typically the load balancer front end.

    `DB_URI`
    :   Specifies the database user, password, host, and database name from "Setting up the HAProxy load balancer and the PostgreSQL database."

    `BUILDLOGS_REDIS.host`
    :   Specifies the load balancer hostname that exposes Redis on port `6379`.

    `USER_EVENTS_REDIS.host`
    :   Specifies the load balancer hostname that exposes Redis on port `6379`.

    `DISTRIBUTED_STORAGE_CONFIG.radosGWStorage.hostname`
    :   Specifies the load balancer hostname that exposes the Ceph RADOS gateway on port `7480`. For additional RadosGW fields, see "Ceph Object Gateway (RadosGW) storage example."

    `SUPER_USERS`
    :   Specifies an initial superuser account. This field is optional.

3. Configure additional registry settings as needed. The following fields are commonly updated for production high availability deployments:

    - **TLS certificates**: Place `ssl.cert` and `ssl.key` in `/mnt/quay/config` and set `PREFERRED_URL_SCHEME: https`. See [Using SSL to protect connections to Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/securing_red_hat_quay/index#ssl-tls-quay-overview).

        !!! warning

            Using SSL certificates is recommended for production deployments. If you do not use SSL, configure your container clients to treat the registry as an insecure registry, as described in [Test an Insecure Registry](https://docs.docker.com/registry/insecure/).

    - **Clair image scanning**: Configure security scanner settings before enabling Clair. See [Clair Security Scanning](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index#clair-vulnerability-scanner).

    - **Repository mirroring**: Set `FEATURE_REPO_MIRROR: true` and related fields in `config.yaml`. See [Enable repository mirroring for Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#enabling-repository-mirroring-quay).

    - **Action log storage, authentication, and access control**: See [Configure Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/configure_red_hat_quay/index) for the complete list of supported configuration fields.

4. Copy the configuration directory, including `config.yaml` and any TLS certificate files, to each Project Quay node in the cluster, for example `quay02` and `quay03`.

## Deploy Project Quay registry nodes { #deploying-quay-ha }

To deploy Project Quay in a high availability cluster, you can start the registry container on each node with the shared `config.yaml` bundle and verify access through the load balancer.

For a basic setup, you can deploy on a single node. For high availability, deploy three or more nodes, for example `quay01`, `quay02`, and `quay03`.

!!! note

    The resulting Project Quay service listens on port `8080` for HTTP and port `8443` for HTTPS. This differs from earlier releases, which listened on ports `80` and `443` respectively. This guide maps `8080` and `8443` to standard ports `80` and `443` on the host.

**Procedure**

1. On each Project Quay node, confirm that `/mnt/quay/config` contains `config.yaml` and any required TLS certificate files from [Configuring Project Quay](#configuring-quay-ha).

2. Deploy Project Quay on the node. After you authenticate to `registry.redhat.io` (see *Additional resources*), run the following command:

    !!! note

        Add `-e DEBUGLOG=true` to the `podman run` command line for the `Quay` container to enable debug-level logging. Add `-e IGNORE_VALIDATION=true` to bypass validation during the startup process.

    ```attributes"
    # sudo podman run --restart=always -p 443:8443 -p 80:8080 \
       --sysctl net.core.somaxconn=4096 \
       --privileged=true \
       -v /mnt/quay/config:/conf/stack:Z \
       -v /mnt/quay/storage:/datastorage:Z \
       -d quay.io/projectquay/quay:v5.0.0
    ```

    !!! note

        Create `/mnt/quay/storage` on each node before running the registry container. Image blobs are stored in Ceph Object Gateway for this high availability example, but Project Quay still uses `/datastorage` for the `storage_path` defined in `config.yaml`.

3. Open a browser to the URL of the node running the `Quay` container.

4. Log in to Project Quay with the superuser account defined in `config.yaml` and confirm that the registry is working.

5. Repeat the deployment on the remaining Project Quay nodes in the cluster.

6. Optional. To add Clair image scanning or repository mirroring, continue with the following sections.

**Additional resources**

- [Accessing Project Quay](https://access.redhat.com/solutions/3533201)

## Upgrade standalone geo-replication { #upgrading-geo-repl-quay }

To upgrade a geo-replication deployment of standalone Project Quay, stop operations on all instances, back up the deployment, then follow the procedure to upgrade each system. Expect intermittent downtime when upgrading to the next y-stream release.

!!! warning

    - When upgrading geo-replication Project Quay deployments to the next y-stream release (for example, Project Quay 3.7 → Project Quay 3.8), or geo-replication deployments, you must stop operations before upgrading.
    - There is intermittent downtime down upgrading from one y-stream release to the next.
    - It is highly recommended to back up your Project Quay deployment before upgrading.

!!! note

    This procedure assumes that you are running Project Quay services on three (or more) systems. For more information, see [Preparing for Project Quay high availability](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/deploy_red_hat_quay_-_high_availability/index#preparing-for-quay-ha).

**Prerequisites**

- You have logged into `registry.redhat.io`

**Procedure**

1. Obtain a list of all Project Quay instances on each system running a Project Quay instance.

    1. Enter the following command on System A to reveal the Project Quay instances:

        ```terminal
        $ sudo podman ps
        ```

        ```terminal title="Example output"
        CONTAINER ID  IMAGE                                      COMMAND         CREATED        STATUS            PORTS                                        NAMES
        ec16ece208c0  registry.redhat.io/quay/quay-rhel8:v{producty-n1}  registry        6 minutes ago  Up 6 minutes ago  0.0.0.0:80->8080/tcp, 0.0.0.0:443->8443/tcp  quay01
        ```

    2. Enter the following command on System B to reveal the Project Quay instances:

        ```terminal
        $ sudo podman ps
        ```

        ```terminal title="Example output"
        CONTAINER ID  IMAGE                                      COMMAND         CREATED        STATUS            PORTS                                        NAMES
        7ae0c9a8b37d  registry.redhat.io/quay/quay-rhel8:v{producty-n1}  registry        5 minutes ago   Up 2 seconds ago   0.0.0.0:82->8080/tcp, 0.0.0.0:445->8443/tcp  quay02
        ```

    3. Enter the following command on System C to reveal the Project Quay instances:

        ```terminal
        $ sudo podman ps
        ```

        ```terminal title="Example output"
        CONTAINER ID  IMAGE                                      COMMAND         CREATED        STATUS            PORTS                                        NAMES
        e75c4aebfee9  registry.redhat.io/quay/quay-rhel8:v{producty-n1}  registry        4 seconds ago   Up 4 seconds ago   0.0.0.0:84->8080/tcp, 0.0.0.0:447->8443/tcp  quay03
        ```

2. Temporarily shut down all Project Quay instances on each system.

    1. Enter the following command on System A to shut down the Project Quay instance:

        ```terminal
        $ sudo podman stop ec16ece208c0
        ```

    2. Enter the following command on System B to shut down the Project Quay instance:

        ```terminal
        $ sudo podman stop 7ae0c9a8b37d
        ```

    3. Enter the following command on System C to shut down the Project Quay instance:

        ```terminal
        $ sudo podman stop e75c4aebfee9
        ```

3. Obtain the latest Project Quay version, for example, Project Quay 5, on each system.

    1. Enter the following command on System A to obtain the latest Project Quay version:

        ```terminal
        $ sudo podman pull registry.redhat.io/quay/quay-rhel8:{productminv}
        ```

    2. Enter the following command on System B to obtain the latest Project Quay version:

        ```terminal
        $ sudo podman pull registry.redhat.io/quay/quay-rhel8:v{producty}
        ```

    3. Enter the following command on System C to obtain the latest Project Quay version:

        ```terminal
        $ sudo podman pull registry.redhat.io/quay/quay-rhel8:{productminv}
        ```

4. On System A of your highly available Project Quay deployment, run the new image version, for example, Project Quay 5:

    ```terminal
    # sudo podman run --restart=always -p 443:8443 -p 80:8080 \
       --sysctl net.core.somaxconn=4096 \
       --name=quay01 \
       -v /mnt/quay/config:/conf/stack:Z \
       -v /mnt/quay/storage:/datastorage:Z \
       -d registry.redhat.io/quay/quay-rhel8:{productminv}
    ```

5. Wait for the new Project Quay container to become fully operational on System A. You can check the status of the container by entering the following command:

    ```terminal
    $ sudo podman ps
    ```

    ```terminal title="Example output"
    CONTAINER ID  IMAGE                                      COMMAND         CREATED        STATUS            PORTS                                        NAMES
    70b9f38c3fb4  registry.redhat.io/quay/quay-rhel8:v{producty} registry        2 seconds ago   Up 2 seconds ago   0.0.0.0:82->8080/tcp, 0.0.0.0:445->8443/tcp  quay01
    ```

6. Optional: Ensure that Project Quay is fully operation by navigating to the Project Quay UI.

7. After ensuring that Project Quay on System A is fully operational, run the new image versions on System B and on System C.

    1. On System B of your highly available Project Quay deployment, run the new image version, for example, Project Quay 5:

        ```terminal
        # sudo podman run --restart=always -p 443:8443 -p 80:8080 \
           --sysctl net.core.somaxconn=4096 \
           --name=quay02 \
           -v /mnt/quay/config:/conf/stack:Z \
           -v /mnt/quay/storage:/datastorage:Z \
           -d registry.redhat.io/quay/quay-rhel8:{productminv}
        ```

    2. On System C of your highly available Project Quay deployment, run the new image version, for example, Project Quay 5:

        ```terminal
        # sudo podman run --restart=always -p 443:8443 -p 80:8080 \
           --sysctl net.core.somaxconn=4096 \
           --name=quay03 \
           -v /mnt/quay/config:/conf/stack:Z \
           -v /mnt/quay/storage:/datastorage:Z \
           -d registry.redhat.io/quay/quay-rhel8:{productminv}
        ```

8. You can check the status of the containers on System B and on System C by entering the following command:

    ```terminal
    $ sudo podman ps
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

**Additional resources**

- [Vulnerability Reporting with Clair on Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html/vulnerability_reporting_with_clair_on_red_hat_quay/index)
- [Repository mirroring in Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html-single/manage_red_hat_quay/index#repo-mirroring-in-red-hat-quay)
- [Use Project Quay](https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html/use_red_hat_quay/index)
