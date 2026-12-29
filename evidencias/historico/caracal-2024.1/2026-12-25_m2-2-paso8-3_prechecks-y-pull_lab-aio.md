(venv-kolla) administrador@lab-aio:/$ kolla-ansible -i ~/all-in-one prechecks
Pre-deployment checking : ansible-playbook -e @/etc/kolla/globals.yml  -e @/etc/kolla/passwords.yml -e CONFIG_DIR=/etc/kolla --ask-become-pass -e kolla_action=precheck /home/administrador/venv-kolla/share/kolla-ansible/ansible/site.yml  --inventory /home/administrador/all-in-one
BECOME password:
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details

PLAY [Gather facts for all hosts] *******************************************************************************************************************************************************************************

TASK [Group hosts to determine when using --limit] **************************************************************************************************************************************************************
ok: [localhost]

TASK [Gather facts] *********************************************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: all_using_limit_True

PLAY [Gather facts for all hosts (if using --limit)] ************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Group hosts based on configuration] ***********************************************************************************************************************************************************************

TASK [Group hosts based on Kolla action] ************************************************************************************************************************************************************************
ok: [localhost]

TASK [Group hosts based on enabled services] ********************************************************************************************************************************************************************
ok: [localhost] => (item=enable_aodh_False)
ok: [localhost] => (item=enable_barbican_False)
ok: [localhost] => (item=enable_blazar_False)
ok: [localhost] => (item=enable_ceilometer_False)
ok: [localhost] => (item=enable_ceph_rgw_False)
ok: [localhost] => (item=enable_cinder_True)
ok: [localhost] => (item=enable_cloudkitty_False)
ok: [localhost] => (item=enable_collectd_False)
ok: [localhost] => (item=enable_cyborg_False)
ok: [localhost] => (item=enable_designate_False)
ok: [localhost] => (item=enable_etcd_False)
ok: [localhost] => (item=enable_glance_True)
ok: [localhost] => (item=enable_gnocchi_False)
ok: [localhost] => (item=enable_grafana_False)
ok: [localhost] => (item=enable_hacluster_False)
ok: [localhost] => (item=enable_heat_True)
ok: [localhost] => (item=enable_horizon_True)
ok: [localhost] => (item=enable_influxdb_False)
ok: [localhost] => (item=enable_ironic_False)
ok: [localhost] => (item=enable_iscsid_True)
ok: [localhost] => (item=enable_keystone_True)
ok: [localhost] => (item=enable_kuryr_False)
ok: [localhost] => (item=enable_letsencrypt_False)
ok: [localhost] => (item=enable_loadbalancer_True)
ok: [localhost] => (item=enable_magnum_False)
ok: [localhost] => (item=enable_manila_False)
ok: [localhost] => (item=enable_mariadb_True)
ok: [localhost] => (item=enable_masakari_False)
ok: [localhost] => (item=enable_memcached_True)
ok: [localhost] => (item=enable_mistral_False)
ok: [localhost] => (item=enable_multipathd_False)
ok: [localhost] => (item=enable_neutron_True)
ok: [localhost] => (item=enable_nova_True)
ok: [localhost] => (item=enable_octavia_False)
ok: [localhost] => (item=enable_opensearch_False)
ok: [localhost] => (item=enable_opensearch_dashboards_False)
ok: [localhost] => (item=enable_openvswitch_True_enable_ovs_dpdk_False)
ok: [localhost] => (item=enable_ovn_False)
ok: [localhost] => (item=enable_placement_True)
ok: [localhost] => (item=enable_prometheus_False)
ok: [localhost] => (item=enable_rabbitmq_True)
ok: [localhost] => (item=enable_redis_False)
ok: [localhost] => (item=enable_skyline_False)
ok: [localhost] => (item=enable_swift_True)
ok: [localhost] => (item=enable_tacker_False)
ok: [localhost] => (item=enable_telegraf_False)
ok: [localhost] => (item=enable_trove_False)
ok: [localhost] => (item=enable_venus_False)
ok: [localhost] => (item=enable_watcher_False)
ok: [localhost] => (item=enable_zun_False)

PLAY [Apply role prechecks] *************************************************************************************************************************************************************************************

TASK [prechecks : Checking loadbalancer group] ******************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/prechecks/tasks/host_os_checks.yml for localhost

TASK [prechecks : Checking host OS distribution] ****************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking host OS release or version] **********************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking if CentOS is Stream] *****************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Fail if not running on CentOS Stream] *********************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Ensure /etc/localtime exist] ******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if /etc/localtime is absent] *************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Ensure /etc/timezone exist] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if /etc/timezone is absent] **************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Checking if system uses systemd] **************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking Docker version] **********************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking empty passwords in passwords.yml. Run kolla-genpwd if this task fails] ***************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if nscd is running] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if nscd is running] **********************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Validate that internal and external vip address are different when TLS is enabled only on either the internal and external network] ***********************************************************
skipping: [localhost]

TASK [prechecks : Validate that enable_ceph is disabled] ********************************************************************************************************************************************************
[DEPRECATION WARNING]: The `bool` filter coerced invalid value '' (str) to False. This feature will be removed in version 2.23. Deprecation warnings can be disabled by setting deprecation_warnings=False in
ansible.cfg.
skipping: [localhost]

TASK [prechecks : Validate rabbitmq variables] ******************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Validate rabbitmq quorum/stream variables] ****************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Checking docker SDK version] ******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking dbus-python package] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking Ansible version] *********************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Check if config_owner_user existed] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if config_owner_group existed] **********************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if ansible user can do passwordless sudo] ***********************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if external mariadb hosts are reachable from the load balancer] *************************************************************************************************************************
skipping: [localhost] => (item=localhost)
skipping: [localhost]

TASK [prechecks : Check if external database address is reachable from all hosts] *******************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role common] ****************************************************************************************************************************************************************************************

TASK [common : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/common/tasks/precheck.yml for localhost

TASK [service-precheck : common | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=fluentd)
skipping: [localhost] => (item=kolla-toolbox)
skipping: [localhost] => (item=cron)
skipping: [localhost]

PLAY [Apply role loadbalancer] **********************************************************************************************************************************************************************************

TASK [loadbalancer : include_tasks] *****************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/loadbalancer/tasks/precheck.yml for localhost

TASK [service-precheck : loadbalancer | Validate inventory groups] **********************************************************************************************************************************************
skipping: [localhost] => (item=haproxy)
skipping: [localhost] => (item=proxysql)
skipping: [localhost] => (item=keepalived)
skipping: [localhost] => (item=haproxy-ssh)
skipping: [localhost]

TASK [loadbalancer : Get container facts] ***********************************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running keepalived] ****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running HAProxy] *******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running ProxySQL] ******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Set facts about whether we can run HAProxy and keepalived VIP prechecks] *******************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking if external haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Assert that external haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if internal haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Assert that internal haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking the kolla_external_vip_interface is present] **************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking the kolla_external_vip_interface is active] ***************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if kolla_internal_vip_address and kolla_external_vip_address are not pingable from any node] **************************************************************************************
ok: [localhost] => (item=172.16.10.250)
ok: [localhost] => (item=172.16.10.250)

TASK [loadbalancer : Checking free port for HAProxy stats] ******************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for HAProxy monitor (api interface)] ************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for HAProxy monitor (vip interface)] ************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for ProxySQL admin (api interface)] *************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for ProxySQL admin (vip interface)] *************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if kolla_internal_vip_address is in the same network as api_interface on all nodes] ***********************************************************************************************
ok: [localhost]

TASK [loadbalancer : Getting haproxy stat] **********************************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Setting haproxy stat fact] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Aodh API HAProxy] ***************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Barbican API HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Blazar API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Ceph RadosGW HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Cinder API HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Cloudkitty API HAProxy] *********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Cyborg API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Designate API HAProxy] **********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Glance API HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Gnocchi API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Grafana server HAProxy] *********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Heat API HAProxy] ***************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Heat API CFN HAProxy] ***********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Horizon HAProxy] ****************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Ironic API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Ironic Inspector HAProxy] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Keystone Internal HAProxy] ******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Keystone Public HAProxy] ********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Magnum API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Manila API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for MariaDB HAProxy/ProxySQL] *******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Masakari API HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Mistral API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Neutron Server HAProxy] *********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova API HAProxy] ***************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova Metadata HAProxy] **********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova NoVNC HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova Serial Proxy HAProxy] ******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Nova Spice HTML5 HAProxy] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Nova Placement API HAProxy] *****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Octavia API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for OpenSearch HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for OpenSearch Dashboards HAProxy] **************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for RabbitMQ Management HAProxy] ****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Swift Proxy Server HAProxy] *****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Tacker Server HAProxy] **********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Trove API HAProxy] **************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Watcher API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Zun API HAProxy] ****************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Check if firewalld is running] *************************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Fail if firewalld is not running] **********************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : aodh] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : barbican] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : blazar] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : ceph-rgw] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cinder] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cloudkitty] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cyborg] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : designate] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : etcd] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : glance] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : gnocchi] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : grafana] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : heat] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : horizon] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : influxdb] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : ironic] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : keystone] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : letsencrypt] *******************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : magnum] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : manila] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : mariadb] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : masakari] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : memcached] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : mistral] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : neutron] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : placement] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : nova] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : nova-cell] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : octavia] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : opensearch] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : prometheus] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : rabbitmq] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : skyline] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : swift] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : tacker] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : trove] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : venus] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : watcher] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : zun] ***************************************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_letsencrypt_True

PLAY [Apply role letsencrypt] ***********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_collectd_True

PLAY [Apply role collectd] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_influxdb_True

PLAY [Apply role influxdb] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_telegraf_True

PLAY [Apply role telegraf] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_redis_True

PLAY [Apply role redis] *****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role mariadb] ***************************************************************************************************************************************************************************************

TASK [mariadb : Group MariaDB hosts based on shards] ************************************************************************************************************************************************************
ok: [localhost] => (item=localhost)

TASK [mariadb : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/mariadb/tasks/precheck.yml for localhost

TASK [service-precheck : mariadb | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=mariadb)
skipping: [localhost] => (item=mariadb-clustercheck)
skipping: [localhost]

TASK [mariadb : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB WSREP] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB IST] *************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB SST] *************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_restart

PLAY [Restart mariadb services] *********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_start

PLAY [Start mariadb services] ***********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_bootstrap_restart

PLAY [Restart bootstrap mariadb service] ************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply mariadb post-configuration] *************************************************************************************************************************************************************************

TASK [Include mariadb post-deploy.yml] **************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Include mariadb post-upgrade.yml] *************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role memcached] *************************************************************************************************************************************************************************************

TASK [memcached : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/memcached/tasks/precheck.yml for localhost

TASK [service-precheck : memcached | Validate inventory groups] *************************************************************************************************************************************************
skipping: [localhost] => (item=memcached)
skipping: [localhost]

TASK [memcached : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [memcached : Checking free port for Memcached] *************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_prometheus_True

PLAY [Apply role prometheus] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role iscsi] *****************************************************************************************************************************************************************************************

TASK [iscsi : include_tasks] ************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/iscsi/tasks/precheck.yml for localhost

TASK [service-precheck : iscsi | Validate inventory groups] *****************************************************************************************************************************************************
skipping: [localhost] => (item=iscsid)
skipping: [localhost] => (item=tgtd)
skipping: [localhost]

TASK [iscsi : Get container facts] ******************************************************************************************************************************************************************************
ok: [localhost]

TASK [iscsi : Checking free port for iscsi] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [iscsi : Check supported platforms for tgtd] ***************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}
[WARNING]: Could not match supplied host pattern, ignoring: enable_multipathd_True

PLAY [Apply role multipathd] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role rabbitmq] **************************************************************************************************************************************************************************************

TASK [rabbitmq : include_tasks] *********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/rabbitmq/tasks/precheck.yml for localhost

TASK [service-precheck : rabbitmq | Validate inventory groups] **************************************************************************************************************************************************
skipping: [localhost] => (item=rabbitmq)
skipping: [localhost]

TASK [rabbitmq : Get container facts] ***************************************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ Management] ****************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ Cluster] *******************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ EPMD] **********************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Check if all rabbit hostnames are resolvable] **************************************************************************************************************************************************
ok: [localhost] => (item=localhost)

TASK [rabbitmq : Check if each rabbit hostname resolves uniquely to the proper IP address] **********************************************************************************************************************
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     STREAM lab-aio'])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     DGRAM  '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     RAW    '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     STREAM '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     DGRAM  '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     RAW    '])
skipping: [localhost]

TASK [rabbitmq : Check if TLS certificate exists for RabbitMQ] **************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if TLS key exists for RabbitMQ] **********************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : List RabbitMQ policies] ************************************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ HA needs to be configured] ***************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : List RabbitMQ queues] **************************************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ quorum queues need to be configured] *****************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ quorum queues for transient queues need to be configured] ********************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ streams need to be configured] ***********************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: rabbitmq_restart

PLAY [Restart rabbitmq services] ********************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply rabbitmq post-configuration] ************************************************************************************************************************************************************************

TASK [Include rabbitmq post-deploy.yml] *************************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_etcd_True

PLAY [Apply role etcd] ******************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role keystone] **************************************************************************************************************************************************************************************

TASK [keystone : include_tasks] *********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/keystone/tasks/precheck.yml for localhost

TASK [service-precheck : keystone | Validate inventory groups] **************************************************************************************************************************************************
skipping: [localhost] => (item=keystone)
skipping: [localhost] => (item=keystone-ssh)
skipping: [localhost] => (item=keystone-fernet)
skipping: [localhost]

TASK [keystone : Get container facts] ***************************************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking free port for Keystone Public] ********************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking free port for Keystone SSH] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking fernet_token_expiry] ******************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}
[WARNING]: Could not match supplied host pattern, ignoring: enable_opensearch_True

PLAY [Apply role opensearch] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role swift] *****************************************************************************************************************************************************************************************

TASK [swift : include_tasks] ************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/swift/tasks/precheck.yml for localhost

TASK [service-precheck : swift | Validate inventory groups] *****************************************************************************************************************************************************
skipping: [localhost] => (item=swift-proxy-server)
skipping: [localhost]

TASK [swift : Get container facts] ******************************************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Account Server] ******************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Container Server] ****************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Object Server] *******************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Account Replication Server] ******************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Container Replication Server] ****************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Object Replication Server] *******************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Rsync] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Proxy Server] ********************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking Swift ring files] ************************************************************************************************************************************************************************
ok: [localhost] => (item=account.builder)
ok: [localhost] => (item=account.ring.gz)
ok: [localhost] => (item=container.builder)
ok: [localhost] => (item=container.ring.gz)
ok: [localhost] => (item=object.builder)
ok: [localhost] => (item=object.ring.gz)

TASK [swift : Fail if ring files don't exist] *******************************************************************************************************************************************************************
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/account.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319403, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.6680074, 'mtime': 1798228155.8930037, 'ctime': 1798228155.8930037, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '8dbd1b226f42529ae91c9d10ecb1d3966aafcf57', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '3326660698', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/account.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'account.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/account.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 246, 'inode': 319411, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.6690075, 'mtime': 1798228155.8880036, 'ctime': 1798228155.8930037, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '8f42c3247106d396de92fdcbf2bcb28bfbef365a', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '1207549300', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/account.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'account.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/container.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319405, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.9170086, 'mtime': 1798228156.173005, 'ctime': 1798228156.173005, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': 'd33c1029f63bc0bfad8b71902d921d038feb22d6', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '2255713521', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/container.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'container.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/container.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 250, 'inode': 319414, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.9180088, 'mtime': 1798228156.168005, 'ctime': 1798228156.173005, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': 'c982ba25b92480a316be82678d484118bf74dae7', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '439749409', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/container.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'container.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/object.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319401, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.4280062, 'mtime': 1798228155.6010022, 'ctime': 1798228155.6010022, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '6129417857d8122cccf781cbac112de50bcd0917', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '2192645191', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/object.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'object.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/object.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 245, 'inode': 319408, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.4280062, 'mtime': 1798228155.596002, 'ctime': 1798228155.6010022, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '32370e82619475597367f1f4ef30b3994e4114fb', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '2653704056', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/object.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'object.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_ceph_rgw_True

PLAY [Apply role ceph-rgw] **************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role glance] ****************************************************************************************************************************************************************************************

TASK [glance : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/glance/tasks/precheck.yml for localhost

TASK [service-precheck : glance | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=glance-api)
skipping: [localhost] => (item=glance-tls-proxy)
skipping: [localhost]

TASK [glance : Get container facts] *****************************************************************************************************************************************************************************
ok: [localhost]

TASK [glance : Checking free port for Glance API] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [glance : Check if S3 configurations are defined] **********************************************************************************************************************************************************
skipping: [localhost] => (item=glance_backend_s3_url)
skipping: [localhost] => (item=glance_backend_s3_bucket)
skipping: [localhost] => (item=glance_backend_s3_access_key)
skipping: [localhost] => (item=glance_backend_s3_secret_key)
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_ironic_True

PLAY [Apply role ironic] ****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role cinder] ****************************************************************************************************************************************************************************************

TASK [cinder : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/cinder/tasks/precheck.yml for localhost

TASK [service-precheck : cinder | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=cinder-api)
skipping: [localhost] => (item=cinder-scheduler)
skipping: [localhost] => (item=cinder-volume)
skipping: [localhost] => (item=cinder-backup)
skipping: [localhost]

TASK [cinder : Get container facts] *****************************************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Checking free port for Cinder API] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Checking at least one valid backend is enabled for Cinder] ***************************************************************************************************************************************
skipping: [localhost]

TASK [cinder : Checking LVM volume group exists for Cinder] *****************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Check if S3 configurations are defined] **********************************************************************************************************************************************************
skipping: [localhost] => (item=cinder_backup_s3_url)
skipping: [localhost] => (item=cinder_backup_s3_bucket)
skipping: [localhost] => (item=cinder_backup_s3_access_key)
skipping: [localhost] => (item=cinder_backup_s3_secret_key)
skipping: [localhost]

PLAY [Apply role placement] *************************************************************************************************************************************************************************************

TASK [placement : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/placement/tasks/precheck.yml for localhost

TASK [service-precheck : placement | Validate inventory groups] *************************************************************************************************************************************************
skipping: [localhost] => (item=placement-api)
skipping: [localhost]

TASK [placement : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [placement : Checking free port for Placement API] *********************************************************************************************************************************************************
ok: [localhost]

PLAY [Bootstrap nova API databases] *****************************************************************************************************************************************************************************

TASK [Bootstrap deploy] *****************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Bootstrap upgrade] ****************************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Bootstrap nova cell databases] ****************************************************************************************************************************************************************************

TASK [Bootstrap deploy] *****************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Bootstrap upgrade] ****************************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role nova] ******************************************************************************************************************************************************************************************

TASK [nova : include_tasks] *************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/nova/tasks/precheck.yml for localhost

TASK [service-precheck : nova | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=nova-api)
skipping: [localhost] => (item=nova-scheduler)
skipping: [localhost] => (item=nova-super-conductor)
skipping: [localhost]

TASK [nova : Get container facts] *******************************************************************************************************************************************************************************
ok: [localhost]

TASK [nova : Checking free port for Nova API] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [nova : Checking free port for Nova Metadata] **************************************************************************************************************************************************************
ok: [localhost]

PLAY [Apply role nova-cell] *************************************************************************************************************************************************************************************

TASK [nova-cell : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/nova-cell/tasks/precheck.yml for localhost

TASK [service-precheck : nova | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=nova-libvirt)
skipping: [localhost] => (item=nova-ssh)
skipping: [localhost] => (item=nova-novncproxy)
skipping: [localhost] => (item=nova-spicehtml5proxy)
skipping: [localhost] => (item=nova-serialproxy)
skipping: [localhost] => (item=nova-conductor)
skipping: [localhost] => (item=nova-compute)
skipping: [localhost] => (item=nova-compute-ironic)
skipping: [localhost]

TASK [nova-cell : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking available compute nodes in inventory] ************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova NoVNC Proxy] ******************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking free port for Nova Serial Proxy] *****************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova Spice HTML5 Proxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova SSH (API interface)] **********************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking free port for Nova SSH (migration interface)] ****************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova Libvirt] **********************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking that host libvirt is not running] ****************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking that nova_libvirt container is not running] ******************************************************************************************************************************************
skipping: [localhost]

PLAY [Refresh nova scheduler cell cache] ************************************************************************************************************************************************************************

TASK [nova : Refresh cell cache in nova scheduler] **************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Reload global Nova super conductor services] **************************************************************************************************************************************************************

TASK [nova : Reload nova super conductor services to remove RPC version pin] ************************************************************************************************************************************
skipping: [localhost]

PLAY [Reload Nova cell services] ********************************************************************************************************************************************************************************

TASK [nova-cell : Reload nova cell services to remove RPC version cap] ******************************************************************************************************************************************
skipping: [localhost] => (item=nova-conductor)
skipping: [localhost] => (item=nova-compute)
skipping: [localhost] => (item=nova-compute-ironic)
skipping: [localhost] => (item=nova-novncproxy)
skipping: [localhost] => (item=nova-serialproxy)
skipping: [localhost] => (item=nova-spicehtml5proxy)
skipping: [localhost]

PLAY [Reload global Nova API services] **************************************************************************************************************************************************************************

TASK [nova : Reload nova API services to remove RPC version pin] ************************************************************************************************************************************************
skipping: [localhost] => (item=nova-scheduler)
skipping: [localhost] => (item=nova-api)
skipping: [localhost]

PLAY [Run Nova API online data migrations] **********************************************************************************************************************************************************************

TASK [nova : Run Nova API online database migrations] ***********************************************************************************************************************************************************
skipping: [localhost]

PLAY [Run Nova cell online data migrations] *********************************************************************************************************************************************************************

TASK [nova-cell : Run Nova cell online database migrations] *****************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role openvswitch] ***********************************************************************************************************************************************************************************

TASK [openvswitch : include_tasks] ******************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/openvswitch/tasks/precheck.yml for localhost

TASK [service-precheck : openvswitch | Validate inventory groups] ***********************************************************************************************************************************************
skipping: [localhost] => (item=openvswitch-db-server)
skipping: [localhost] => (item=openvswitch-vswitchd)
skipping: [localhost]

TASK [openvswitch : Get container facts] ************************************************************************************************************************************************************************
ok: [localhost]

TASK [openvswitch : Checking free port for OVSDB] ***************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_openvswitch_True_enable_ovs_dpdk_True

PLAY [Apply role ovs-dpdk] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_ovn_True

PLAY [Apply role ovn-controller] ********************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role ovn-db] ****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role neutron] ***************************************************************************************************************************************************************************************

TASK [neutron : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/neutron/tasks/precheck.yml for localhost

TASK [service-precheck : neutron | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=neutron-server)
skipping: [localhost] => (item=neutron-openvswitch-agent)
skipping: [localhost] => (item=neutron-linuxbridge-agent)
skipping: [localhost] => (item=neutron-dhcp-agent)
skipping: [localhost] => (item=neutron-l3-agent)
skipping: [localhost] => (item=neutron-sriov-agent)
skipping: [localhost] => (item=neutron-mlnx-agent)
skipping: [localhost] => (item=neutron-eswitchd)
skipping: [localhost] => (item=neutron-metadata-agent)
skipping: [localhost] => (item=neutron-ovn-metadata-agent)
skipping: [localhost] => (item=neutron-bgp-dragent)
skipping: [localhost] => (item=neutron-infoblox-ipam-agent)
skipping: [localhost] => (item=neutron-metering-agent)
skipping: [localhost] => (item=ironic-neutron-agent)
skipping: [localhost] => (item=neutron-tls-proxy)
skipping: [localhost] => (item=neutron-ovn-agent)
skipping: [localhost]

TASK [neutron : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Checking free port for Neutron Server] **********************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Checking number of network agents] **************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Checking tenant network types] ******************************************************************************************************************************************************************
ok: [localhost] => (item=vxlan) => {
    "ansible_loop_var": "item",
    "changed": false,
    "item": "vxlan",
    "msg": "All assertions passed"
}

TASK [neutron : Checking whether Ironic enabled] ****************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Checking if neutron's dns domain has proper value] **********************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Get container volume facts] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Check for ML2/OVN presence] *********************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Check for ML2/OVS presence] *********************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_kuryr_True

PLAY [Apply role kuryr] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_hacluster_True

PLAY [Apply role hacluster] *************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role heat] ******************************************************************************************************************************************************************************************

TASK [heat : include_tasks] *************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/heat/tasks/precheck.yml for localhost

TASK [service-precheck : heat | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=heat-api)
skipping: [localhost] => (item=heat-api-cfn)
skipping: [localhost] => (item=heat-engine)
skipping: [localhost]

TASK [heat : Get container facts] *******************************************************************************************************************************************************************************
ok: [localhost]

TASK [heat : Checking free port for Heat API] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [heat : Checking free port for Heat API CFN] ***************************************************************************************************************************************************************
ok: [localhost]

PLAY [Apply role horizon] ***************************************************************************************************************************************************************************************

TASK [horizon : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/horizon/tasks/precheck.yml for localhost

TASK [service-precheck : horizon | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=horizon)
skipping: [localhost]

TASK [horizon : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [horizon : Checking free port for Horizon] *****************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_magnum_True

PLAY [Apply role magnum] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_mistral_True

PLAY [Apply role mistral] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_manila_True

PLAY [Apply role manila] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_gnocchi_True

PLAY [Apply role gnocchi] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_ceilometer_True

PLAY [Apply role ceilometer] ************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_aodh_True

PLAY [Apply role aodh] ******************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_barbican_True

PLAY [Apply role barbican] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_cyborg_True

PLAY [Apply role cyborg] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_designate_True

PLAY [Apply role designate] *************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_trove_True

PLAY [Apply role trove] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_watcher_True

PLAY [Apply role watcher] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_grafana_True

PLAY [Apply role grafana] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_cloudkitty_True

PLAY [Apply role cloudkitty] ************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_tacker_True

PLAY [Apply role tacker] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_octavia_True

PLAY [Apply role octavia] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_zun_True

PLAY [Apply role zun] *******************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_blazar_True

PLAY [Apply role blazar] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_masakari_True

PLAY [Apply role masakari] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_venus_True

PLAY [Apply role venus] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_skyline_True

PLAY [Apply role skyline] ***************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY RECAP ******************************************************************************************************************************************************************************************************
localhost                  : ok=119  changed=0    unreachable=0    failed=0    skipped=142  rescued=0    ignored=0

(venv-kolla) administrador@lab-aio:/$ kolla-ansible -i ~/all-in-one prechecks
Pre-deployment checking : ansible-playbook -e @/etc/kolla/globals.yml  -e @/etc/kolla/passwords.yml -e CONFIG_DIR=/etc/kolla --ask-become-pass -e kolla_action=precheck /home/administrador/venv-kolla/share/kolla-ansible/ansible/site.yml  --inventory /home/administrador/all-in-one
BECOME password:
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details

PLAY [Gather facts for all hosts] *******************************************************************************************************************************************************************************

TASK [Group hosts to determine when using --limit] **************************************************************************************************************************************************************
ok: [localhost]

TASK [Gather facts] *********************************************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: all_using_limit_True

PLAY [Gather facts for all hosts (if using --limit)] ************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Group hosts based on configuration] ***********************************************************************************************************************************************************************

TASK [Group hosts based on Kolla action] ************************************************************************************************************************************************************************
ok: [localhost]

TASK [Group hosts based on enabled services] ********************************************************************************************************************************************************************
ok: [localhost] => (item=enable_aodh_False)
ok: [localhost] => (item=enable_barbican_False)
ok: [localhost] => (item=enable_blazar_False)
ok: [localhost] => (item=enable_ceilometer_False)
ok: [localhost] => (item=enable_ceph_rgw_False)
ok: [localhost] => (item=enable_cinder_True)
ok: [localhost] => (item=enable_cloudkitty_False)
ok: [localhost] => (item=enable_collectd_False)
ok: [localhost] => (item=enable_cyborg_False)
ok: [localhost] => (item=enable_designate_False)
ok: [localhost] => (item=enable_etcd_False)
ok: [localhost] => (item=enable_glance_True)
ok: [localhost] => (item=enable_gnocchi_False)
ok: [localhost] => (item=enable_grafana_False)
ok: [localhost] => (item=enable_hacluster_False)
ok: [localhost] => (item=enable_heat_True)
ok: [localhost] => (item=enable_horizon_True)
ok: [localhost] => (item=enable_influxdb_False)
ok: [localhost] => (item=enable_ironic_False)
ok: [localhost] => (item=enable_iscsid_True)
ok: [localhost] => (item=enable_keystone_True)
ok: [localhost] => (item=enable_kuryr_False)
ok: [localhost] => (item=enable_letsencrypt_False)
ok: [localhost] => (item=enable_loadbalancer_True)
ok: [localhost] => (item=enable_magnum_False)
ok: [localhost] => (item=enable_manila_False)
ok: [localhost] => (item=enable_mariadb_True)
ok: [localhost] => (item=enable_masakari_False)
ok: [localhost] => (item=enable_memcached_True)
ok: [localhost] => (item=enable_mistral_False)
ok: [localhost] => (item=enable_multipathd_False)
ok: [localhost] => (item=enable_neutron_True)
ok: [localhost] => (item=enable_nova_True)
ok: [localhost] => (item=enable_octavia_False)
ok: [localhost] => (item=enable_opensearch_False)
ok: [localhost] => (item=enable_opensearch_dashboards_False)
ok: [localhost] => (item=enable_openvswitch_True_enable_ovs_dpdk_False)
ok: [localhost] => (item=enable_ovn_False)
ok: [localhost] => (item=enable_placement_True)
ok: [localhost] => (item=enable_prometheus_False)
ok: [localhost] => (item=enable_rabbitmq_True)
ok: [localhost] => (item=enable_redis_False)
ok: [localhost] => (item=enable_skyline_False)
ok: [localhost] => (item=enable_swift_True)
ok: [localhost] => (item=enable_tacker_False)
ok: [localhost] => (item=enable_telegraf_False)
ok: [localhost] => (item=enable_trove_False)
ok: [localhost] => (item=enable_venus_False)
ok: [localhost] => (item=enable_watcher_False)
ok: [localhost] => (item=enable_zun_False)

PLAY [Apply role prechecks] *************************************************************************************************************************************************************************************

TASK [prechecks : Checking loadbalancer group] ******************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/prechecks/tasks/host_os_checks.yml for localhost

TASK [prechecks : Checking host OS distribution] ****************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking host OS release or version] **********************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking if CentOS is Stream] *****************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Fail if not running on CentOS Stream] *********************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Ensure /etc/localtime exist] ******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if /etc/localtime is absent] *************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Ensure /etc/timezone exist] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if /etc/timezone is absent] **************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : include_tasks] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Checking if system uses systemd] **************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Checking Docker version] **********************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking empty passwords in passwords.yml. Run kolla-genpwd if this task fails] ***************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if nscd is running] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Fail if nscd is running] **********************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Validate that internal and external vip address are different when TLS is enabled only on either the internal and external network] ***********************************************************
skipping: [localhost]

TASK [prechecks : Validate that enable_ceph is disabled] ********************************************************************************************************************************************************
[DEPRECATION WARNING]: The `bool` filter coerced invalid value '' (str) to False. This feature will be removed in version 2.23. Deprecation warnings can be disabled by setting deprecation_warnings=False in
ansible.cfg.
skipping: [localhost]

TASK [prechecks : Validate rabbitmq variables] ******************************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Validate rabbitmq quorum/stream variables] ****************************************************************************************************************************************************
skipping: [localhost]

TASK [prechecks : Checking docker SDK version] ******************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking dbus-python package] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Checking Ansible version] *********************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}

TASK [prechecks : Check if config_owner_user existed] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if config_owner_group existed] **********************************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if ansible user can do passwordless sudo] ***********************************************************************************************************************************************
ok: [localhost]

TASK [prechecks : Check if external mariadb hosts are reachable from the load balancer] *************************************************************************************************************************
skipping: [localhost] => (item=localhost)
skipping: [localhost]

TASK [prechecks : Check if external database address is reachable from all hosts] *******************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role common] ****************************************************************************************************************************************************************************************

TASK [common : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/common/tasks/precheck.yml for localhost

TASK [service-precheck : common | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=fluentd)
skipping: [localhost] => (item=kolla-toolbox)
skipping: [localhost] => (item=cron)
skipping: [localhost]

PLAY [Apply role loadbalancer] **********************************************************************************************************************************************************************************

TASK [loadbalancer : include_tasks] *****************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/loadbalancer/tasks/precheck.yml for localhost

TASK [service-precheck : loadbalancer | Validate inventory groups] **********************************************************************************************************************************************
skipping: [localhost] => (item=haproxy)
skipping: [localhost] => (item=proxysql)
skipping: [localhost] => (item=keepalived)
skipping: [localhost] => (item=haproxy-ssh)
skipping: [localhost]

TASK [loadbalancer : Get container facts] ***********************************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running keepalived] ****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running HAProxy] *******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Group hosts by whether they are running ProxySQL] ******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Set facts about whether we can run HAProxy and keepalived VIP prechecks] *******************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking if external haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Assert that external haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if internal haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Assert that internal haproxy certificate exists] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking the kolla_external_vip_interface is present] **************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking the kolla_external_vip_interface is active] ***************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if kolla_internal_vip_address and kolla_external_vip_address are not pingable from any node] **************************************************************************************
ok: [localhost] => (item=172.16.10.250)
ok: [localhost] => (item=172.16.10.250)

TASK [loadbalancer : Checking free port for HAProxy stats] ******************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for HAProxy monitor (api interface)] ************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for HAProxy monitor (vip interface)] ************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for ProxySQL admin (api interface)] *************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for ProxySQL admin (vip interface)] *************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking if kolla_internal_vip_address is in the same network as api_interface on all nodes] ***********************************************************************************************
ok: [localhost]

TASK [loadbalancer : Getting haproxy stat] **********************************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Setting haproxy stat fact] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Aodh API HAProxy] ***************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Barbican API HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Blazar API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Ceph RadosGW HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Cinder API HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Cloudkitty API HAProxy] *********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Cyborg API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Designate API HAProxy] **********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Glance API HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Gnocchi API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Grafana server HAProxy] *********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Heat API HAProxy] ***************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Heat API CFN HAProxy] ***********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Horizon HAProxy] ****************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Ironic API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Ironic Inspector HAProxy] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Keystone Internal HAProxy] ******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Keystone Public HAProxy] ********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Magnum API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Manila API HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for MariaDB HAProxy/ProxySQL] *******************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Masakari API HAProxy] ***********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Mistral API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Neutron Server HAProxy] *********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova API HAProxy] ***************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova Metadata HAProxy] **********************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova NoVNC HAProxy] *************************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Nova Serial Proxy HAProxy] ******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Nova Spice HTML5 HAProxy] *******************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Nova Placement API HAProxy] *****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Octavia API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for OpenSearch HAProxy] *************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for OpenSearch Dashboards HAProxy] **************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for RabbitMQ Management HAProxy] ****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Swift Proxy Server HAProxy] *****************************************************************************************************************************************
ok: [localhost]

TASK [loadbalancer : Checking free port for Tacker Server HAProxy] **********************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Trove API HAProxy] **************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Watcher API HAProxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Checking free port for Zun API HAProxy] ****************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Check if firewalld is running] *************************************************************************************************************************************************************
skipping: [localhost]

TASK [loadbalancer : Fail if firewalld is not running] **********************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : aodh] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : barbican] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : blazar] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : ceph-rgw] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cinder] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cloudkitty] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : cyborg] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : designate] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : etcd] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : glance] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : gnocchi] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : grafana] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : heat] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : horizon] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : influxdb] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : ironic] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : keystone] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : letsencrypt] *******************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : magnum] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : manila] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : mariadb] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : masakari] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : memcached] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : mistral] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : neutron] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : placement] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : nova] **************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : nova-cell] *********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : octavia] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : opensearch] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : prometheus] ********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : rabbitmq] **********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : skyline] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : swift] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : tacker] ************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : trove] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : venus] *************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : watcher] ***********************************************************************************************************************************************************************************
skipping: [localhost]

TASK [include_role : zun] ***************************************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_letsencrypt_True

PLAY [Apply role letsencrypt] ***********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_collectd_True

PLAY [Apply role collectd] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_influxdb_True

PLAY [Apply role influxdb] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_telegraf_True

PLAY [Apply role telegraf] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_redis_True

PLAY [Apply role redis] *****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role mariadb] ***************************************************************************************************************************************************************************************

TASK [mariadb : Group MariaDB hosts based on shards] ************************************************************************************************************************************************************
ok: [localhost] => (item=localhost)

TASK [mariadb : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/mariadb/tasks/precheck.yml for localhost

TASK [service-precheck : mariadb | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=mariadb)
skipping: [localhost] => (item=mariadb-clustercheck)
skipping: [localhost]

TASK [mariadb : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB] *****************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB WSREP] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB IST] *************************************************************************************************************************************************************
ok: [localhost]

TASK [mariadb : Checking free port for MariaDB SST] *************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_restart

PLAY [Restart mariadb services] *********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_start

PLAY [Start mariadb services] ***********************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: mariadb_bootstrap_restart

PLAY [Restart bootstrap mariadb service] ************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply mariadb post-configuration] *************************************************************************************************************************************************************************

TASK [Include mariadb post-deploy.yml] **************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Include mariadb post-upgrade.yml] *************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role memcached] *************************************************************************************************************************************************************************************

TASK [memcached : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/memcached/tasks/precheck.yml for localhost

TASK [service-precheck : memcached | Validate inventory groups] *************************************************************************************************************************************************
skipping: [localhost] => (item=memcached)
skipping: [localhost]

TASK [memcached : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [memcached : Checking free port for Memcached] *************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_prometheus_True

PLAY [Apply role prometheus] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role iscsi] *****************************************************************************************************************************************************************************************

TASK [iscsi : include_tasks] ************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/iscsi/tasks/precheck.yml for localhost

TASK [service-precheck : iscsi | Validate inventory groups] *****************************************************************************************************************************************************
skipping: [localhost] => (item=iscsid)
skipping: [localhost] => (item=tgtd)
skipping: [localhost]

TASK [iscsi : Get container facts] ******************************************************************************************************************************************************************************
ok: [localhost]

TASK [iscsi : Checking free port for iscsi] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [iscsi : Check supported platforms for tgtd] ***************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}
[WARNING]: Could not match supplied host pattern, ignoring: enable_multipathd_True

PLAY [Apply role multipathd] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role rabbitmq] **************************************************************************************************************************************************************************************

TASK [rabbitmq : include_tasks] *********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/rabbitmq/tasks/precheck.yml for localhost

TASK [service-precheck : rabbitmq | Validate inventory groups] **************************************************************************************************************************************************
skipping: [localhost] => (item=rabbitmq)
skipping: [localhost]

TASK [rabbitmq : Get container facts] ***************************************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ Management] ****************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ Cluster] *******************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Checking free port for RabbitMQ EPMD] **********************************************************************************************************************************************************
ok: [localhost]

TASK [rabbitmq : Check if all rabbit hostnames are resolvable] **************************************************************************************************************************************************
ok: [localhost] => (item=localhost)

TASK [rabbitmq : Check if each rabbit hostname resolves uniquely to the proper IP address] **********************************************************************************************************************
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     STREAM lab-aio'])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     DGRAM  '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     RAW    '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     STREAM '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     DGRAM  '])
skipping: [localhost] => (item=[{'changed': False, 'stdout': '172.16.10.2     STREAM lab-aio\n172.16.10.2     DGRAM  \n172.16.10.2     RAW    \n172.16.10.2     STREAM \n172.16.10.2     DGRAM  \n172.16.10.2     RAW    ', 'stderr': '', 'rc': 0, 'cmd': ['getent', 'ahostsv4', 'lab-aio'], 'start': '2026-12-25 19:56:28.350342', 'end': '2026-12-25 19:56:28.353762', 'delta': '0:00:00.003420', 'msg': '', 'invocation': {'module_args': {'_raw_params': 'getent ahostsv4 lab-aio', '_uses_shell': False, 'expand_argument_vars': True, 'stdin_add_newline': True, 'strip_empty_ends': True, 'argv': None, 'chdir': None, 'executable': None, 'creates': None, 'removes': None, 'stdin': None}}, 'stderr_lines': [], 'failed': False, 'item': 'localhost', 'ansible_loop_var': 'item'}, '172.16.10.2     RAW    '])
skipping: [localhost]

TASK [rabbitmq : Check if TLS certificate exists for RabbitMQ] **************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if TLS key exists for RabbitMQ] **********************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : List RabbitMQ policies] ************************************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ HA needs to be configured] ***************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : List RabbitMQ queues] **************************************************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ quorum queues need to be configured] *****************************************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ quorum queues for transient queues need to be configured] ********************************************************************************************************************
skipping: [localhost]

TASK [rabbitmq : Check if RabbitMQ streams need to be configured] ***********************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: rabbitmq_restart

PLAY [Restart rabbitmq services] ********************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply rabbitmq post-configuration] ************************************************************************************************************************************************************************

TASK [Include rabbitmq post-deploy.yml] *************************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_etcd_True

PLAY [Apply role etcd] ******************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role keystone] **************************************************************************************************************************************************************************************

TASK [keystone : include_tasks] *********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/keystone/tasks/precheck.yml for localhost

TASK [service-precheck : keystone | Validate inventory groups] **************************************************************************************************************************************************
skipping: [localhost] => (item=keystone)
skipping: [localhost] => (item=keystone-ssh)
skipping: [localhost] => (item=keystone-fernet)
skipping: [localhost]

TASK [keystone : Get container facts] ***************************************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking free port for Keystone Public] ********************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking free port for Keystone SSH] ***********************************************************************************************************************************************************
ok: [localhost]

TASK [keystone : Checking fernet_token_expiry] ******************************************************************************************************************************************************************
ok: [localhost] => {
    "changed": false,
    "msg": "All assertions passed"
}
[WARNING]: Could not match supplied host pattern, ignoring: enable_opensearch_True

PLAY [Apply role opensearch] ************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role swift] *****************************************************************************************************************************************************************************************

TASK [swift : include_tasks] ************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/swift/tasks/precheck.yml for localhost

TASK [service-precheck : swift | Validate inventory groups] *****************************************************************************************************************************************************
skipping: [localhost] => (item=swift-proxy-server)
skipping: [localhost]

TASK [swift : Get container facts] ******************************************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Account Server] ******************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Container Server] ****************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Object Server] *******************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Account Replication Server] ******************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Container Replication Server] ****************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Object Replication Server] *******************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Rsync] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking free port for Swift Proxy Server] ********************************************************************************************************************************************************
ok: [localhost]

TASK [swift : Checking Swift ring files] ************************************************************************************************************************************************************************
ok: [localhost] => (item=account.builder)
ok: [localhost] => (item=account.ring.gz)
ok: [localhost] => (item=container.builder)
ok: [localhost] => (item=container.ring.gz)
ok: [localhost] => (item=object.builder)
ok: [localhost] => (item=object.ring.gz)

TASK [swift : Fail if ring files don't exist] *******************************************************************************************************************************************************************
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/account.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319403, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.6680074, 'mtime': 1798228155.8930037, 'ctime': 1798228155.8930037, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '8dbd1b226f42529ae91c9d10ecb1d3966aafcf57', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '3326660698', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/account.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'account.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/account.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 246, 'inode': 319411, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.6690075, 'mtime': 1798228155.8880036, 'ctime': 1798228155.8930037, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '8f42c3247106d396de92fdcbf2bcb28bfbef365a', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '1207549300', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/account.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'account.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/container.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319405, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.9170086, 'mtime': 1798228156.173005, 'ctime': 1798228156.173005, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': 'd33c1029f63bc0bfad8b71902d921d038feb22d6', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '2255713521', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/container.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'container.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/container.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 250, 'inode': 319414, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.9180088, 'mtime': 1798228156.168005, 'ctime': 1798228156.173005, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': 'c982ba25b92480a316be82678d484118bf74dae7', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '439749409', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/container.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'container.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/object.builder', 'mode': '0664', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 9510, 'inode': 319401, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.4280062, 'mtime': 1798228155.6010022, 'ctime': 1798228155.6010022, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': True, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 24, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '6129417857d8122cccf781cbac112de50bcd0917', 'mimetype': 'application/octet-stream', 'charset': 'binary', 'version': '2192645191', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/object.builder', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'object.builder', 'ansible_loop_var': 'item'})
skipping: [localhost] => (item={'changed': False, 'stat': {'exists': True, 'path': '/etc/kolla/config/swift/object.ring.gz', 'mode': '0644', 'isdir': False, 'ischr': False, 'isblk': False, 'isreg': True, 'isfifo': False, 'islnk': False, 'issock': False, 'uid': 1000, 'gid': 1000, 'size': 245, 'inode': 319408, 'dev': 2049, 'nlink': 1, 'atime': 1798228156.4280062, 'mtime': 1798228155.596002, 'ctime': 1798228155.6010022, 'wusr': True, 'rusr': True, 'xusr': False, 'wgrp': False, 'rgrp': True, 'xgrp': False, 'woth': False, 'roth': True, 'xoth': False, 'isuid': False, 'isgid': False, 'blocks': 8, 'block_size': 4096, 'device_type': 0, 'readable': True, 'writeable': True, 'executable': False, 'pw_name': 'administrador', 'gr_name': 'administrador', 'checksum': '32370e82619475597367f1f4ef30b3994e4114fb', 'mimetype': 'application/gzip', 'charset': 'binary', 'version': '2653704056', 'attributes': ['extents'], 'attr_flags': 'e'}, 'invocation': {'module_args': {'path': '/etc/kolla/config/swift/object.ring.gz', 'follow': False, 'get_checksum': True, 'get_mime': True, 'get_attributes': True, 'checksum_algorithm': 'sha1'}}, 'failed': False, 'item': 'object.ring.gz', 'ansible_loop_var': 'item'})
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_ceph_rgw_True

PLAY [Apply role ceph-rgw] **************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role glance] ****************************************************************************************************************************************************************************************

TASK [glance : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/glance/tasks/precheck.yml for localhost

TASK [service-precheck : glance | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=glance-api)
skipping: [localhost] => (item=glance-tls-proxy)
skipping: [localhost]

TASK [glance : Get container facts] *****************************************************************************************************************************************************************************
ok: [localhost]

TASK [glance : Checking free port for Glance API] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [glance : Check if S3 configurations are defined] **********************************************************************************************************************************************************
skipping: [localhost] => (item=glance_backend_s3_url)
skipping: [localhost] => (item=glance_backend_s3_bucket)
skipping: [localhost] => (item=glance_backend_s3_access_key)
skipping: [localhost] => (item=glance_backend_s3_secret_key)
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_ironic_True

PLAY [Apply role ironic] ****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role cinder] ****************************************************************************************************************************************************************************************

TASK [cinder : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/cinder/tasks/precheck.yml for localhost

TASK [service-precheck : cinder | Validate inventory groups] ****************************************************************************************************************************************************
skipping: [localhost] => (item=cinder-api)
skipping: [localhost] => (item=cinder-scheduler)
skipping: [localhost] => (item=cinder-volume)
skipping: [localhost] => (item=cinder-backup)
skipping: [localhost]

TASK [cinder : Get container facts] *****************************************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Checking free port for Cinder API] ***************************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Checking at least one valid backend is enabled for Cinder] ***************************************************************************************************************************************
skipping: [localhost]

TASK [cinder : Checking LVM volume group exists for Cinder] *****************************************************************************************************************************************************
ok: [localhost]

TASK [cinder : Check if S3 configurations are defined] **********************************************************************************************************************************************************
skipping: [localhost] => (item=cinder_backup_s3_url)
skipping: [localhost] => (item=cinder_backup_s3_bucket)
skipping: [localhost] => (item=cinder_backup_s3_access_key)
skipping: [localhost] => (item=cinder_backup_s3_secret_key)
skipping: [localhost]

PLAY [Apply role placement] *************************************************************************************************************************************************************************************

TASK [placement : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/placement/tasks/precheck.yml for localhost

TASK [service-precheck : placement | Validate inventory groups] *************************************************************************************************************************************************
skipping: [localhost] => (item=placement-api)
skipping: [localhost]

TASK [placement : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [placement : Checking free port for Placement API] *********************************************************************************************************************************************************
ok: [localhost]

PLAY [Bootstrap nova API databases] *****************************************************************************************************************************************************************************

TASK [Bootstrap deploy] *****************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Bootstrap upgrade] ****************************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Bootstrap nova cell databases] ****************************************************************************************************************************************************************************

TASK [Bootstrap deploy] *****************************************************************************************************************************************************************************************
skipping: [localhost]

TASK [Bootstrap upgrade] ****************************************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role nova] ******************************************************************************************************************************************************************************************

TASK [nova : include_tasks] *************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/nova/tasks/precheck.yml for localhost

TASK [service-precheck : nova | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=nova-api)
skipping: [localhost] => (item=nova-scheduler)
skipping: [localhost] => (item=nova-super-conductor)
skipping: [localhost]

TASK [nova : Get container facts] *******************************************************************************************************************************************************************************
ok: [localhost]

TASK [nova : Checking free port for Nova API] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [nova : Checking free port for Nova Metadata] **************************************************************************************************************************************************************
ok: [localhost]

PLAY [Apply role nova-cell] *************************************************************************************************************************************************************************************

TASK [nova-cell : include_tasks] ********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/nova-cell/tasks/precheck.yml for localhost

TASK [service-precheck : nova | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=nova-libvirt)
skipping: [localhost] => (item=nova-ssh)
skipping: [localhost] => (item=nova-novncproxy)
skipping: [localhost] => (item=nova-spicehtml5proxy)
skipping: [localhost] => (item=nova-serialproxy)
skipping: [localhost] => (item=nova-conductor)
skipping: [localhost] => (item=nova-compute)
skipping: [localhost] => (item=nova-compute-ironic)
skipping: [localhost]

TASK [nova-cell : Get container facts] **************************************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking available compute nodes in inventory] ************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova NoVNC Proxy] ******************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking free port for Nova Serial Proxy] *****************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova Spice HTML5 Proxy] ************************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova SSH (API interface)] **********************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking free port for Nova SSH (migration interface)] ****************************************************************************************************************************************
skipping: [localhost]

TASK [nova-cell : Checking free port for Nova Libvirt] **********************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking that host libvirt is not running] ****************************************************************************************************************************************************
ok: [localhost]

TASK [nova-cell : Checking that nova_libvirt container is not running] ******************************************************************************************************************************************
skipping: [localhost]

PLAY [Refresh nova scheduler cell cache] ************************************************************************************************************************************************************************

TASK [nova : Refresh cell cache in nova scheduler] **************************************************************************************************************************************************************
skipping: [localhost]

PLAY [Reload global Nova super conductor services] **************************************************************************************************************************************************************

TASK [nova : Reload nova super conductor services to remove RPC version pin] ************************************************************************************************************************************
skipping: [localhost]

PLAY [Reload Nova cell services] ********************************************************************************************************************************************************************************

TASK [nova-cell : Reload nova cell services to remove RPC version cap] ******************************************************************************************************************************************
skipping: [localhost] => (item=nova-conductor)
skipping: [localhost] => (item=nova-compute)
skipping: [localhost] => (item=nova-compute-ironic)
skipping: [localhost] => (item=nova-novncproxy)
skipping: [localhost] => (item=nova-serialproxy)
skipping: [localhost] => (item=nova-spicehtml5proxy)
skipping: [localhost]

PLAY [Reload global Nova API services] **************************************************************************************************************************************************************************

TASK [nova : Reload nova API services to remove RPC version pin] ************************************************************************************************************************************************
skipping: [localhost] => (item=nova-scheduler)
skipping: [localhost] => (item=nova-api)
skipping: [localhost]

PLAY [Run Nova API online data migrations] **********************************************************************************************************************************************************************

TASK [nova : Run Nova API online database migrations] ***********************************************************************************************************************************************************
skipping: [localhost]

PLAY [Run Nova cell online data migrations] *********************************************************************************************************************************************************************

TASK [nova-cell : Run Nova cell online database migrations] *****************************************************************************************************************************************************
skipping: [localhost]

PLAY [Apply role openvswitch] ***********************************************************************************************************************************************************************************

TASK [openvswitch : include_tasks] ******************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/openvswitch/tasks/precheck.yml for localhost

TASK [service-precheck : openvswitch | Validate inventory groups] ***********************************************************************************************************************************************
skipping: [localhost] => (item=openvswitch-db-server)
skipping: [localhost] => (item=openvswitch-vswitchd)
skipping: [localhost]

TASK [openvswitch : Get container facts] ************************************************************************************************************************************************************************
ok: [localhost]

TASK [openvswitch : Checking free port for OVSDB] ***************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_openvswitch_True_enable_ovs_dpdk_True

PLAY [Apply role ovs-dpdk] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_ovn_True

PLAY [Apply role ovn-controller] ********************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role ovn-db] ****************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role neutron] ***************************************************************************************************************************************************************************************

TASK [neutron : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/neutron/tasks/precheck.yml for localhost

TASK [service-precheck : neutron | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=neutron-server)
skipping: [localhost] => (item=neutron-openvswitch-agent)
skipping: [localhost] => (item=neutron-linuxbridge-agent)
skipping: [localhost] => (item=neutron-dhcp-agent)
skipping: [localhost] => (item=neutron-l3-agent)
skipping: [localhost] => (item=neutron-sriov-agent)
skipping: [localhost] => (item=neutron-mlnx-agent)
skipping: [localhost] => (item=neutron-eswitchd)
skipping: [localhost] => (item=neutron-metadata-agent)
skipping: [localhost] => (item=neutron-ovn-metadata-agent)
skipping: [localhost] => (item=neutron-bgp-dragent)
skipping: [localhost] => (item=neutron-infoblox-ipam-agent)
skipping: [localhost] => (item=neutron-metering-agent)
skipping: [localhost] => (item=ironic-neutron-agent)
skipping: [localhost] => (item=neutron-tls-proxy)
skipping: [localhost] => (item=neutron-ovn-agent)
skipping: [localhost]

TASK [neutron : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Checking free port for Neutron Server] **********************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Checking number of network agents] **************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Checking tenant network types] ******************************************************************************************************************************************************************
ok: [localhost] => (item=vxlan) => {
    "ansible_loop_var": "item",
    "changed": false,
    "item": "vxlan",
    "msg": "All assertions passed"
}

TASK [neutron : Checking whether Ironic enabled] ****************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Checking if neutron's dns domain has proper value] **********************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Get container volume facts] *********************************************************************************************************************************************************************
ok: [localhost]

TASK [neutron : Check for ML2/OVN presence] *********************************************************************************************************************************************************************
skipping: [localhost]

TASK [neutron : Check for ML2/OVS presence] *********************************************************************************************************************************************************************
skipping: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_kuryr_True

PLAY [Apply role kuryr] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_hacluster_True

PLAY [Apply role hacluster] *************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role heat] ******************************************************************************************************************************************************************************************

TASK [heat : include_tasks] *************************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/heat/tasks/precheck.yml for localhost

TASK [service-precheck : heat | Validate inventory groups] ******************************************************************************************************************************************************
skipping: [localhost] => (item=heat-api)
skipping: [localhost] => (item=heat-api-cfn)
skipping: [localhost] => (item=heat-engine)
skipping: [localhost]

TASK [heat : Get container facts] *******************************************************************************************************************************************************************************
ok: [localhost]

TASK [heat : Checking free port for Heat API] *******************************************************************************************************************************************************************
ok: [localhost]

TASK [heat : Checking free port for Heat API CFN] ***************************************************************************************************************************************************************
ok: [localhost]

PLAY [Apply role horizon] ***************************************************************************************************************************************************************************************

TASK [horizon : include_tasks] **********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/horizon/tasks/precheck.yml for localhost

TASK [service-precheck : horizon | Validate inventory groups] ***************************************************************************************************************************************************
skipping: [localhost] => (item=horizon)
skipping: [localhost]

TASK [horizon : Get container facts] ****************************************************************************************************************************************************************************
ok: [localhost]

TASK [horizon : Checking free port for Horizon] *****************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: enable_magnum_True

PLAY [Apply role magnum] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_mistral_True

PLAY [Apply role mistral] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_manila_True

PLAY [Apply role manila] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_gnocchi_True

PLAY [Apply role gnocchi] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_ceilometer_True

PLAY [Apply role ceilometer] ************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_aodh_True

PLAY [Apply role aodh] ******************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_barbican_True

PLAY [Apply role barbican] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_cyborg_True

PLAY [Apply role cyborg] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_designate_True

PLAY [Apply role designate] *************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_trove_True

PLAY [Apply role trove] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_watcher_True

PLAY [Apply role watcher] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_grafana_True

PLAY [Apply role grafana] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_cloudkitty_True

PLAY [Apply role cloudkitty] ************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_tacker_True

PLAY [Apply role tacker] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_octavia_True

PLAY [Apply role octavia] ***************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_zun_True

PLAY [Apply role zun] *******************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_blazar_True

PLAY [Apply role blazar] ****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_masakari_True

PLAY [Apply role masakari] **************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_venus_True

PLAY [Apply role venus] *****************************************************************************************************************************************************************************************
skipping: no hosts matched
[WARNING]: Could not match supplied host pattern, ignoring: enable_skyline_True

PLAY [Apply role skyline] ***************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY RECAP ******************************************************************************************************************************************************************************************************
localhost                  : ok=119  changed=0    unreachable=0    failed=0    skipped=142  rescued=0    ignored=0

(venv-kolla) administrador@lab-aio:/$ kolla-ansible -i ~/all-in-one pull
Pulling Docker images : ansible-playbook -e @/etc/kolla/globals.yml  -e @/etc/kolla/passwords.yml -e CONFIG_DIR=/etc/kolla --ask-become-pass -e kolla_action=pull /home/administrador/venv-kolla/share/kolla-ansible/ansible/site.yml  --inventory /home/administrador/all-in-one
BECOME password:
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details

PLAY [Gather facts for all hosts] *******************************************************************************************************************************************************************************

TASK [Group hosts to determine when using --limit] **************************************************************************************************************************************************************
ok: [localhost]

TASK [Gather facts] *********************************************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: all_using_limit_True

PLAY [Gather facts for all hosts (if using --limit)] ************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Group hosts based on configuration] ***********************************************************************************************************************************************************************

TASK [Group hosts based on Kolla action] ************************************************************************************************************************************************************************
ok: [localhost]

TASK [Group hosts based on enabled services] ********************************************************************************************************************************************************************
ok: [localhost] => (item=enable_aodh_False)
ok: [localhost] => (item=enable_barbican_False)
ok: [localhost] => (item=enable_blazar_False)
ok: [localhost] => (item=enable_ceilometer_False)
ok: [localhost] => (item=enable_ceph_rgw_False)
ok: [localhost] => (item=enable_cinder_True)
ok: [localhost] => (item=enable_cloudkitty_False)
ok: [localhost] => (item=enable_collectd_False)
ok: [localhost] => (item=enable_cyborg_False)
ok: [localhost] => (item=enable_designate_False)
ok: [localhost] => (item=enable_etcd_False)
ok: [localhost] => (item=enable_glance_True)
ok: [localhost] => (item=enable_gnocchi_False)
ok: [localhost] => (item=enable_grafana_False)
ok: [localhost] => (item=enable_hacluster_False)
ok: [localhost] => (item=enable_heat_True)
ok: [localhost] => (item=enable_horizon_True)
ok: [localhost] => (item=enable_influxdb_False)
ok: [localhost] => (item=enable_ironic_False)
ok: [localhost] => (item=enable_iscsid_True)
ok: [localhost] => (item=enable_keystone_True)
ok: [localhost] => (item=enable_kuryr_False)
ok: [localhost] => (item=enable_letsencrypt_False)
ok: [localhost] => (item=enable_loadbalancer_True)
ok: [localhost] => (item=enable_magnum_False)
ok: [localhost] => (item=enable_manila_False)
ok: [localhost] => (item=enable_mariadb_True)
ok: [localhost] => (item=enable_masakari_False)
ok: [localhost] => (item=enable_memcached_True)
ok: [localhost] => (item=enable_mistral_False)
ok: [localhost] => (item=enable_multipathd_False)
ok: [localhost] => (item=enable_neutron_True)
ok: [localhost] => (item=enable_nova_True)
ok: [localhost] => (item=enable_octavia_False)
ok: [localhost] => (item=enable_opensearch_False)
ok: [localhost] => (item=enable_opensearch_dashboards_False)
ok: [localhost] => (item=enable_openvswitch_True_enable_ovs_dpdk_False)
ok: [localhost] => (item=enable_ovn_False)
ok: [localhost] => (item=enable_placement_True)
ok: [localhost] => (item=enable_prometheus_False)
ok: [localhost] => (item=enable_rabbitmq_True)
ok: [localhost] => (item=enable_redis_False)
ok: [localhost] => (item=enable_skyline_False)
ok: [localhost] => (item=enable_swift_True)
ok: [localhost] => (item=enable_tacker_False)
ok: [localhost] => (item=enable_telegraf_False)
ok: [localhost] => (item=enable_trove_False)
ok: [localhost] => (item=enable_venus_False)
ok: [localhost] => (item=enable_watcher_False)
ok: [localhost] => (item=enable_zun_False)
[WARNING]: Could not match supplied host pattern, ignoring: kolla_action_precheck

PLAY [Apply role prechecks] *************************************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role common] ****************************************************************************************************************************************************************************************

TASK [common : include_tasks] ***********************************************************************************************************************************************************************************
included: /home/administrador/venv-kolla/share/kolla-ansible/ansible/roles/common/tasks/pull.yml for localhost

TASK [service-images-pull : common | Pull images] ***************************************************************************************************************************************************************
FAILED - RETRYING: [localhost]: common | Pull images (3 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (2 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (1 retries left).
failed: [localhost] (item=fluentd) => {"ansible_loop_var": "item", "attempts": 3, "changed": true, "item": {"key": "fluentd", "value": {"container_name": "fluentd", "dimensions": {}, "enabled": true, "environment": {"KOLLA_CONFIG_STRATEGY": "COPY_ALWAYS"}, "group": "fluentd", "image": "docker.io/kolla/fluentd:2024.1-ubuntu-jammy", "volumes": ["/etc/kolla/fluentd/:/var/lib/kolla/config_files/:ro", "/etc/localtime:/etc/localtime:ro", "/etc/timezone:/etc/timezone:ro", "kolla_logs:/var/log/kolla/", "fluentd_data:/var/lib/fluentd/data/", "/var/log/journal:/var/log/journal:ro"]}}, "msg": "'Traceback (most recent call last):\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 268, in _raise_for_status\\n    response.raise_for_status()\\n  File \"/usr/lib/python3/dist-packages/requests/models.py\", line 1021, in raise_for_status\\n    raise HTTPError(http_error_msg, response=self)\\nrequests.exceptions.HTTPError: 404 Client Error: Not Found for url: http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Ffluentd\\n\\nDuring handling of the above exception, another exception occurred:\\n\\nTraceback (most recent call last):\\n  File \"/tmp/ansible_kolla_container_payload_mgcn0wcz/ansible_kolla_container_payload.zip/ansible/modules/kolla_container.py\", line 425, in main\\n    result = bool(getattr(cw, module.params.get(\\'action\\'))())\\n                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/tmp/ansible_kolla_container_payload_mgcn0wcz/ansible_kolla_container_payload.zip/ansible/module_utils/kolla_docker_worker.py\", line 202, in pull_image\\n    json.loads(line.strip().decode(\\'utf-8\\')) for line in self.dc.pull(\\n                                                         ^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/api/image.py\", line 428, in pull\\n    self._raise_for_status(response)\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 270, in _raise_for_status\\n    raise create_api_error_from_http_exception(e)\\n          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/errors.py\", line 31, in create_api_error_from_http_exception\\n    raise cls(e, response=response, explanation=explanation)\\ndocker.errors.ImageNotFound: 404 Client Error for http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Ffluentd: Not Found (\"pull access denied for kolla/fluentd, repository does not exist or may require \\'docker login\\'\")\\n'"}
FAILED - RETRYING: [localhost]: common | Pull images (3 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (2 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (1 retries left).
failed: [localhost] (item=kolla-toolbox) => {"ansible_loop_var": "item", "attempts": 3, "changed": true, "item": {"key": "kolla-toolbox", "value": {"container_name": "kolla_toolbox", "dimensions": {}, "enabled": true, "environment": {"ANSIBLE_LIBRARY": "/usr/share/ansible", "ANSIBLE_NOCOLOR": "1", "REQUESTS_CA_BUNDLE": ""}, "group": "kolla-toolbox", "image": "docker.io/kolla/kolla-toolbox:2024.1-ubuntu-jammy", "privileged": true, "volumes": ["/etc/kolla/kolla-toolbox/:/var/lib/kolla/config_files/:ro", "/etc/localtime:/etc/localtime:ro", "/etc/timezone:/etc/timezone:ro", "/dev/:/dev/", "/run/:/run/:shared", "kolla_logs:/var/log/kolla/"]}}, "msg": "'Traceback (most recent call last):\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 268, in _raise_for_status\\n    response.raise_for_status()\\n  File \"/usr/lib/python3/dist-packages/requests/models.py\", line 1021, in raise_for_status\\n    raise HTTPError(http_error_msg, response=self)\\nrequests.exceptions.HTTPError: 404 Client Error: Not Found for url: http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Fkolla-toolbox\\n\\nDuring handling of the above exception, another exception occurred:\\n\\nTraceback (most recent call last):\\n  File \"/tmp/ansible_kolla_container_payload_66_yw4hy/ansible_kolla_container_payload.zip/ansible/modules/kolla_container.py\", line 425, in main\\n    result = bool(getattr(cw, module.params.get(\\'action\\'))())\\n                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/tmp/ansible_kolla_container_payload_66_yw4hy/ansible_kolla_container_payload.zip/ansible/module_utils/kolla_docker_worker.py\", line 202, in pull_image\\n    json.loads(line.strip().decode(\\'utf-8\\')) for line in self.dc.pull(\\n                                                         ^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/api/image.py\", line 428, in pull\\n    self._raise_for_status(response)\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 270, in _raise_for_status\\n    raise create_api_error_from_http_exception(e)\\n          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/errors.py\", line 31, in create_api_error_from_http_exception\\n    raise cls(e, response=response, explanation=explanation)\\ndocker.errors.ImageNotFound: 404 Client Error for http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Fkolla-toolbox: Not Found (\"pull access denied for kolla/kolla-toolbox, repository does not exist or may require \\'docker login\\'\")\\n'"}
FAILED - RETRYING: [localhost]: common | Pull images (3 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (2 retries left).
FAILED - RETRYING: [localhost]: common | Pull images (1 retries left).
failed: [localhost] (item=cron) => {"ansible_loop_var": "item", "attempts": 3, "changed": true, "item": {"key": "cron", "value": {"container_name": "cron", "dimensions": {}, "enabled": true, "environment": {"KOLLA_LOGROTATE_SCHEDULE": "daily"}, "group": "cron", "image": "docker.io/kolla/cron:2024.1-ubuntu-jammy", "volumes": ["/etc/kolla/cron/:/var/lib/kolla/config_files/:ro", "/etc/localtime:/etc/localtime:ro", "/etc/timezone:/etc/timezone:ro", "kolla_logs:/var/log/kolla/"]}}, "msg": "'Traceback (most recent call last):\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 268, in _raise_for_status\\n    response.raise_for_status()\\n  File \"/usr/lib/python3/dist-packages/requests/models.py\", line 1021, in raise_for_status\\n    raise HTTPError(http_error_msg, response=self)\\nrequests.exceptions.HTTPError: 404 Client Error: Not Found for url: http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Fcron\\n\\nDuring handling of the above exception, another exception occurred:\\n\\nTraceback (most recent call last):\\n  File \"/tmp/ansible_kolla_container_payload_3_od1d78/ansible_kolla_container_payload.zip/ansible/modules/kolla_container.py\", line 425, in main\\n    result = bool(getattr(cw, module.params.get(\\'action\\'))())\\n                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/tmp/ansible_kolla_container_payload_3_od1d78/ansible_kolla_container_payload.zip/ansible/module_utils/kolla_docker_worker.py\", line 202, in pull_image\\n    json.loads(line.strip().decode(\\'utf-8\\')) for line in self.dc.pull(\\n                                                         ^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/api/image.py\", line 428, in pull\\n    self._raise_for_status(response)\\n  File \"/usr/lib/python3/dist-packages/docker/api/client.py\", line 270, in _raise_for_status\\n    raise create_api_error_from_http_exception(e)\\n          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\\n  File \"/usr/lib/python3/dist-packages/docker/errors.py\", line 31, in create_api_error_from_http_exception\\n    raise cls(e, response=response, explanation=explanation)\\ndocker.errors.ImageNotFound: 404 Client Error for http+docker://localhost/v1.57/images/create?tag=2024.1-ubuntu-jammy&fromImage=docker.io%2Fkolla%2Fcron: Not Found (\"pull access denied for kolla/cron, repository does not exist or may require \\'docker login\\'\")\\n'"}

PLAY RECAP ******************************************************************************************************************************************************************************************************
localhost                  : ok=5    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0

Por este error se decicio cambiar las variables de globals:

docker_registry: "quay.io"
docker_namespace: "openstack.kolla"

(venv-kolla) administrador@lab-aio:~$ IMAGES=(
    fluentd
    kolla-toolbox
    cron
    swift-base
)

for IMAGE in "${IMAGES[@]}"; do
    echo
    echo "========== ${IMAGE} =========="

    sudo docker manifest inspect \
        "quay.io/openstack.kolla/${IMAGE}:2024.1-ubuntu-jammy" \
        >/dev/null \
        && echo "OK: imagen disponible" \
        || echo "ERROR: imagen no disponible"
done

========== fluentd ==========
[sudo] password for administrador:
no such manifest: quay.io/openstack.kolla/fluentd:2024.1-ubuntu-jammy
ERROR: imagen no disponible

========== kolla-toolbox ==========
no such manifest: quay.io/openstack.kolla/kolla-toolbox:2024.1-ubuntu-jammy
ERROR: imagen no disponible

========== cron ==========
no such manifest: quay.io/openstack.kolla/cron:2024.1-ubuntu-jammy
ERROR: imagen no disponible

========== swift-base ==========
no such manifest: quay.io/openstack.kolla/swift-base:2024.1-ubuntu-jammy
ERROR: imagen no disponible
(venv-kolla) administrador@lab-aio:~$ IMAGES=(fluentd cron kolla-toolbox swift-base)

for IMAGE in "${IMAGES[@]}"; do
    echo
    echo "========== ${IMAGE} =========="

    curl -sS \
      "https://quay.io/api/v1/repository/openstack.kolla/${IMAGE}/tag/?onlyActiveTags=true&limit=100" \
      -o "/tmp/quay-${IMAGE}.json" \
      -w "HTTP %{http_code}\n"

    python3 -c '
import json, sys
try:
    data = json.load(open(sys.argv[1]))
    tags = data.get("tags", [])
    matches = [t["name"] for t in tags if "2024.1" in t.get("name", "")]
    print("\n".join(matches) if matches else "No se encontraron etiquetas 2024.1 en esta página")
except Exception as e:
    print("No se pudo interpretar la respuesta:", e)
' "/tmp/quay-${IMAGE}.json"
done

========== fluentd ==========
HTTP 200
No se encontraron etiquetas 2024.1 en esta página

========== cron ==========
HTTP 200
No se encontraron etiquetas 2024.1 en esta página

========== kolla-toolbox ==========
HTTP 200
No se encontraron etiquetas 2024.1 en esta página

========== swift-base ==========
HTTP 200
No se encontraron etiquetas 2024.1 en esta página
(venv-kolla) administrador@lab-aio:~$ echo "========== CONFIGURACION DE IMAGENES =========="

grep -RnsE \
'openstack_tag:|openstack_tag_suffix:|kolla_base_distro_version:|kolla_install_type:' \
"$VIRTUAL_ENV/share/kolla-ansible/ansible" \
| head -80

echo
echo "========== GLOBALS =========="

grep -nE \
'^(docker_registry|docker_namespace|openstack_release|kolla_base_distro|kolla_base_distro_version|kolla_install_type):' \
/etc/kolla/globals.yml
========== CONFIGURACION DE IMAGENES ==========
/home/administrador/venv-kolla/share/kolla-ansible/ansible/group_vars/all.yml:681:openstack_tag: "{{ openstack_release }}-{{ kolla_base_distro }}-{{ kolla_base_distro_version }}{{ openstack_tag_suffix }}"
/home/administrador/venv-kolla/share/kolla-ansible/ansible/group_vars/all.yml:682:openstack_tag_suffix: ""
/home/administrador/venv-kolla/share/kolla-ansible/ansible/group_vars/all.yml:1276:kolla_base_distro_version: "{{ kolla_base_distro_version_default_map[kolla_base_distro] }}"

========== GLOBALS ==========
40:kolla_base_distro: "ubuntu"
43:openstack_release: "2024.1"
93:docker_registry: "quay.io"
100:docker_namespace: "openstack.kolla"
(venv-kolla) administrador@lab-aio:~$ IMAGES=(fluentd cron kolla-toolbox swift-base)

for IMAGE in "${IMAGES[@]}"; do
    echo
    echo "========== ${IMAGE} =========="

    curl -sS \
      "https://quay.io/api/v1/repository/openstack.kolla/${IMAGE}/tag/?onlyActiveTags=false&limit=100" \
      -o "/tmp/quay-${IMAGE}.json" \
      -w "HTTP %{http_code}\n"

    python3 - "$IMAGE" <<'PY'
import json
import sys

image = sys.argv[1]
path = f"/tmp/quay-{image}.json"

with open(path) as f:
    data = json.load(f)

print("Claves de respuesta:", list(data.keys()))
print("has_additional:", data.get("has_additional"))
print("next_page:", data.get("next_page"))

tags = data.get("tags", [])
print("Etiquetas devueltas:", len(tags))

print("\nEtiquetas que contienen 2024.1:")
matches = [t.get("name", "") for t in tags
           if "2024.1" in t.get("name", "")]
print("\n".join(matches) if matches else "(ninguna en esta página)")

print("\nPrimeras 20 etiquetas:")
for tag in tags[:20]:
    print(tag.get("name"))
PY
done

========== fluentd ==========
HTTP 200
Claves de respuesta: ['tags', 'page', 'has_additional']
has_additional: False
next_page: None
Etiquetas devueltas: 26

Etiquetas que contienen 2024.1:
(ninguna en esta página)

Primeras 20 etiquetas:
2026.1-debian-trixie
2026.2-ubuntu-noble
2026.1-rocky-10
2025.1-rocky-9
master-rocky-10
2026.1-ubuntu-noble
2025.1-rocky-10
2025.1-debian-bookworm
2025.2-debian-bookworm
2025.2-ubuntu-noble
2025.1-ubuntu-noble
master-debian-trixie
2025.2-rocky-10
master-ubuntu-noble
2026.2-debian-trixie
2026.2-rocky-10
2026.1-debian-trixie-aarch64
master-ubuntu-noble-aarch64
master-debian-trixie-aarch64
2026.2-rocky-10-aarch64

========== cron ==========
HTTP 200
Claves de respuesta: ['tags', 'page', 'has_additional']
has_additional: False
next_page: None
Etiquetas devueltas: 26

Etiquetas que contienen 2024.1:
(ninguna en esta página)

Primeras 20 etiquetas:
2026.1-debian-trixie
2026.2-ubuntu-noble
2026.1-rocky-10
2025.1-rocky-9
master-rocky-10
2026.1-ubuntu-noble
2025.1-rocky-10
2025.2-ubuntu-noble
2025.1-ubuntu-noble
2025.1-debian-bookworm
2025.2-debian-bookworm
master-debian-trixie
2025.2-rocky-10
master-ubuntu-noble
2026.2-debian-trixie
2026.2-rocky-10
2026.1-debian-trixie-aarch64
master-ubuntu-noble-aarch64
master-debian-trixie-aarch64
2026.2-rocky-10-aarch64

========== kolla-toolbox ==========
HTTP 200
Claves de respuesta: ['tags', 'page', 'has_additional']
has_additional: False
next_page: None
Etiquetas devueltas: 26

Etiquetas que contienen 2024.1:
(ninguna en esta página)

Primeras 20 etiquetas:
2026.1-debian-trixie
2026.2-ubuntu-noble
2026.1-rocky-10
master-rocky-10
2025.1-rocky-9
2026.1-ubuntu-noble
2025.1-rocky-10
master-debian-trixie
2025.1-debian-bookworm
2025.2-ubuntu-noble
2025.1-ubuntu-noble
2025.2-debian-bookworm
2025.2-rocky-10
master-ubuntu-noble
2026.2-debian-trixie
2026.2-rocky-10
2026.1-debian-trixie-aarch64
master-ubuntu-noble-aarch64
master-debian-trixie-aarch64
2026.2-rocky-10-aarch64

========== swift-base ==========
HTTP 200
Claves de respuesta: ['tags', 'page', 'has_additional']
has_additional: False
next_page: None
Etiquetas devueltas: 1

Etiquetas que contienen 2024.1:
(ninguna en esta página)

Primeras 20 etiquetas:
master-ubuntu-noble
